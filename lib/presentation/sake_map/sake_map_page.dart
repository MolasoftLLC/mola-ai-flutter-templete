import 'map_registration_age.dart';
import '../../common/localization/fixed_ui_localizations.dart';
import 'package:mola_gemini_flutter_template/common/analytics/app_analytics.dart';
import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_state_notifier/flutter_state_notifier.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../common/logger.dart';
import '../../common/utils/personal_map_camera.dart';
import '../../common/localization/localization_extensions.dart';
import '../../common/utils/sake_image_utils.dart';
import '../../domain/repository/place_map_repository.dart';
import '../../domain/repository/venue_favorites_repository.dart';
import '../../domain/repository/auth_repository.dart';
import '../../domain/eintities/menu_analysis_history.dart';
import '../../infrastructure/api_client/api_client.dart';
import '../../infrastructure/local_database/menu_analysis_history_repository.dart';
import '../common/widgets/primary_app_bar.dart';
import 'sake_map_marker_icon.dart';
import 'sake_map_page_notifier.dart';
import 'sake_master_detail_page.dart';
import 'venue_menu_carousel.dart';
import 'venue_favorites_controller.dart';
import 'venue_favorites_sheet.dart';
import 'venue_favorites_action.dart';
import 'place_registration_page.dart';
import '../menu_search/menu_search_page_notifier.dart';
import '../../domain/notifier/auth/auth_notifier.dart';

class SakeMapPage extends StatefulWidget {
  const SakeMapPage._({
    this.initialSake,
    this.showBackButton = false,
    this.myMapRequests,
    this.communityMapRequests,
  });

  final ValueNotifier<int>? myMapRequests;
  final ValueNotifier<int>? communityMapRequests;

  final SakeMapSearchResult? initialSake;
  final bool showBackButton;

  static Widget wrapped({
    SakeMapSearchResult? initialSake,
    bool showBackButton = false,
    ValueNotifier<int>? myMapRequests,
    ValueNotifier<int>? communityMapRequests,
  }) => Builder(
    builder: (context) {
      final map = StateNotifierProvider<SakeMapPageNotifier, SakeMapState>(
        create: (context) => SakeMapPageNotifier(
          context.read<PlaceMapRepository>(),
          ownVenuesLoader: (sake) =>
              context.read<PlaceMapRepository>().fetchMyVenues(sake: sake),
        ),
        child: ChangeNotifierProvider<VenueFavoritesController>(
          create: (context) {
            final auth = context.read<AuthRepository>();
            return VenueFavoritesController(
              store: VenueFavoritesRepository(),
              accountId: auth.currentUser?.uid,
              accountChanges: auth.authStateChanges().map((user) => user?.uid),
            );
          },
          child: SakeMapPage._(
            initialSake: initialSake,
            showBackButton: showBackButton,
            myMapRequests: myMapRequests,
            communityMapRequests: communityMapRequests,
          ),
        ),
      );
      if (Provider.of<MenuSearchPageNotifier?>(context, listen: false) != null)
        return map;
      final owner = Provider.of<AuthState?>(context)?.user?.uid ?? 'guest';
      return StateNotifierProvider<MenuSearchPageNotifier, MenuSearchPageState>(
        key: ValueKey('map-menu-history-$owner'),
        create: (context) => MenuSearchPageNotifier(context: context),
        child: map,
      );
    },
  );

  @override
  State<SakeMapPage> createState() => _SakeMapPageState();
}

enum _LocationIssue { serviceDisabled, denied, deniedForever, unavailable }

class _SakeMapPageState extends State<SakeMapPage> with WidgetsBindingObserver {
  static const _initialCamera = CameraPosition(
    target: LatLng(34.6811499, 135.5097380),
    zoom: 15,
  );

  final _searchController = TextEditingController();
  final _markerIcons = <String, BitmapDescriptor>{};
  final _fallbackMarkerIcons = <int, Future<BitmapDescriptor>>{};
  final _requestedMarkerKeys = <String>{};
  final _pendingMarkerRequests = Queue<_MarkerIconRequest>();
  int _activeMarkerLoads = 0;
  bool _isLocating = false;
  bool _showMyLocation = false;
  _LocationIssue? _locationIssue;
  bool _locationNoticeDismissed = false;
  GoogleMapController? _mapController;
  LatLng? _lastKnownLocation;
  double _zoom = _initialCamera.zoom;
  bool _didApplyInitialSake = false;
  MapVenue? _pendingFavoriteVenue;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.myMapRequests?.addListener(_handleMyMapRequest);
    widget.communityMapRequests?.addListener(_openCommunityMap);
    unawaited(_refreshLocationAccess());
  }

  void _handleMyMapRequest() {
    if ((widget.myMapRequests?.value ?? 0) > 0) unawaited(_openMyMap());
  }

  Future<void> _openCommunityMap() async {
    if (!mounted || (widget.communityMapRequests?.value ?? 0) == 0) return;
    _searchController.clear();
    await context.read<SakeMapPageNotifier>().setOwnOnly(
      false,
      clearSake: true,
    );
  }

  Future<void> _openMyMap() async {
    if (!mounted || _mapController == null) return;
    _searchController.clear();
    final notifier = context.read<SakeMapPageNotifier>();
    await notifier.setOwnOnly(true, clearSake: true);
    if (mounted && _mapController != null) {
      await fitPersonalMapVenues(
        _mapController!,
        context.read<SakeMapState>().venues,
        padding: 64,
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.myMapRequests?.removeListener(_handleMyMapRequest);
    widget.communityMapRequests?.removeListener(_openCommunityMap);
    _searchController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_isLocating) {
      unawaited(_restoreLocationAccess());
    }
  }

  Future<void> _restoreLocationAccess() async {
    final wasAllowed = _showMyLocation;
    if (await _refreshLocationAccess() && !wasAllowed && mounted) {
      await _moveToCurrentLocationIfAvailable();
    }
  }

  void _setLocationIssue(_LocationIssue? issue) {
    if (!mounted) return;
    setState(() {
      if (_locationIssue != issue) _locationNoticeDismissed = false;
      _locationIssue = issue;
      if (issue == _LocationIssue.denied ||
          issue == _LocationIssue.deniedForever ||
          issue == _LocationIssue.serviceDisabled) {
        _showMyLocation = false;
        _lastKnownLocation = null;
      }
    });
  }

  Future<bool> _refreshLocationAccess() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _setLocationIssue(_LocationIssue.serviceDisabled);
        return false;
      }
      final permission = await Geolocator.checkPermission();
      if (!mounted) return false;
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        _setLocationIssue(
          permission == LocationPermission.deniedForever
              ? _LocationIssue.deniedForever
              : _LocationIssue.denied,
        );
        return false;
      }
      _setLocationIssue(null);
      setState(() => _showMyLocation = true);
      return true;
    } catch (error) {
      logger.info('マップの位置情報設定を確認できませんでした: $error');
      _setLocationIssue(_LocationIssue.unavailable);
      return false;
    }
  }

  Widget _buildLocationNotice() {
    final issue = _locationIssue!;
    final message = switch (issue) {
      _LocationIssue.serviceDisabled =>
        '端末の位置情報がオフになっています。設定からオンにすると、近くのお店を探せます。',
      _LocationIssue.denied ||
      _LocationIssue.deniedForever => '位置情報を許可すると、現在地の近くのお店を探せます。',
      _LocationIssue.unavailable => '現在地を取得できませんでした。通信状況や位置情報の設定をご確認ください。',
    };
    return Material(
      color: Colors.white,
      elevation: 6,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_off_outlined,
              color: Color(0xFF143861),
              size: 30,
            ),
            const SizedBox(height: 12),
            Text(context.uiText(message), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _isLocating
                  ? null
                  : () async {
                      if (issue == _LocationIssue.serviceDisabled) {
                        await Geolocator.openLocationSettings();
                      } else if (issue == _LocationIssue.deniedForever) {
                        await Geolocator.openAppSettings();
                      } else {
                        await _moveToCurrentLocation();
                      }
                    },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF143861),
              ),
              child: Text(switch (issue) {
                _LocationIssue.denied => context.uiText('位置情報を許可する'),
                _LocationIssue.unavailable => context.uiText('もう一度試す'),
                _ => context.uiText('設定を開く'),
              }),
            ),
            TextButton(
              onPressed: () => setState(() => _locationNoticeDismissed = true),
              child: Text(context.uiText('現在地を使わずに地図を見る')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SakeMapState>();
    final notifier = context.read<SakeMapPageNotifier>();
    final favorites = context.watch<VenueFavoritesController>();
    _requestMarkerIcons(state.venues);
    final markerLayout = _layoutNearbyMarkers(state.venues, _zoom);
    final markers = state.venues
        .map(
          (venue) => Marker(
            markerId: MarkerId(venue.venueId),
            position:
                markerLayout.positions[venue.venueId] ??
                LatLng(venue.latitude, venue.longitude),
            icon:
                _markerIcons[_markerKey(venue)] ??
                BitmapDescriptor.defaultMarker,
            anchor: _markerIcons.containsKey(_markerKey(venue))
                ? const Offset(0.5, 0.96)
                : const Offset(0.5, 1),
            infoWindow: InfoWindow(
              title: venue.displayName,
              snippet:
                  '${favorites.isFavorite(venue.venueId) ? '★ ' : ''}${venue.sakeCount}種類・${venue.recordCount}件の登録',
            ),
            onTap: () => _showVenueSakes(context, notifier, venue),
          ),
        )
        .toSet();

    return Scaffold(
      appBar: PrimaryAppBar(
        title: context.uiText('日本酒マップ'),
        titleFontSize: 21,
        leading: widget.showBackButton
            ? const BackButton()
            : PlaceRegistrationAction(
                onClosed: () async {
                  await context.read<MenuSearchPageNotifier>().syncHistoryNow();
                  if (mounted) await notifier.refresh();
                },
              ),
        actions: [VenueFavoritesAction(onPressed: _openFavorites)],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _initialCamera,
            markers: markers,
            polylines: markerLayout.connectorLines,
            myLocationEnabled: _showMyLocation,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            onMapCreated: (controller) async {
              _mapController = controller;
              final favorite = _pendingFavoriteVenue;
              if (favorite != null) {
                _pendingFavoriteVenue = null;
                notifier.focusVenue(favorite);
                await controller.animateCamera(
                  CameraUpdate.newLatLngZoom(
                    LatLng(favorite.latitude, favorite.longitude),
                    16,
                  ),
                );
                return;
              }
              if ((widget.communityMapRequests?.value ?? 0) > 0) {
                await _openCommunityMap();
              } else if ((widget.myMapRequests?.value ?? 0) > 0) {
                await _openMyMap();
                return;
              }
              await _moveToCurrentLocationIfAvailable();
              final initialSake = widget.initialSake;
              if (initialSake != null && !_didApplyInitialSake) {
                _didApplyInitialSake = true;
                await _selectSakeAndMoveToNearest(notifier, initialSake);
              } else {
                await _loadVisibleBounds(notifier);
              }
            },
            onCameraMove: (position) => _zoom = position.zoom,
            onCameraIdle: () => _loadVisibleBounds(notifier),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Material(
                    elevation: 5,
                    borderRadius: BorderRadius.circular(14),
                    child: TextField(
                      controller: _searchController,
                      onChanged: notifier.searchSakes,
                      decoration: InputDecoration(
                        hintText: context.uiText('日本酒名で店舗を絞り込む'),
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: state.isSearching
                            ? const Padding(
                                padding: EdgeInsets.all(14),
                                child: SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : state.selectedSake == null
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  notifier.clearSakeFilter();
                                },
                                icon: const Icon(Icons.clear),
                              ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(
                          value: false,
                          icon: const Icon(Icons.public),
                          label: Text(context.uiText('すべての店舗')),
                        ),
                        ButtonSegment(
                          value: true,
                          icon: const Icon(Icons.account_circle_outlined),
                          label: Text(context.uiText('自分の登録')),
                        ),
                      ],
                      selected: {state.ownOnly},
                      showSelectedIcon: true,
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.resolveWith(
                          (states) => states.contains(WidgetState.selected)
                              ? const Color(0xFF143861)
                              : Colors.white,
                        ),
                        foregroundColor: WidgetStateProperty.resolveWith(
                          (states) => states.contains(WidgetState.selected)
                              ? Colors.white
                              : const Color(0xFF143861),
                        ),
                        textStyle: const WidgetStatePropertyAll(
                          TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      onSelectionChanged: (selection) async {
                        if (selection.single) {
                          await _openMyMap();
                        } else {
                          await notifier.setOwnOnly(false);
                        }
                      },
                    ),
                  ),
                  if (state.searchResults.isNotEmpty)
                    Material(
                      elevation: 5,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(14),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 240),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: state.searchResults.length,
                          itemBuilder: (context, index) {
                            final result = state.searchResults[index];
                            return ListTile(
                              leading: Icon(
                                result.isMaster
                                    ? Icons.verified_outlined
                                    : Icons.history,
                              ),
                              title: Text(result.name),
                              subtitle: Text(
                                [
                                  if (result.brewery != null) result.brewery!,
                                  context.l10n.registeredVenueCount(
                                    result.venueCount,
                                  ),
                                ].join('・'),
                              ),
                              onTap: () {
                                _selectSakeAndMoveToNearest(notifier, result);
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  if (state.selectedSake != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Chip(
                          label: Text(
                            Localizations.localeOf(context).languageCode == 'en'
                                ? 'Places serving ${state.selectedSake!.name}'
                                : '${state.selectedSake!.name}が登録されている店舗',
                          ),
                          onDeleted: () {
                            _searchController.clear();
                            notifier.clearSakeFilter();
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (_locationIssue != null && !_locationNoticeDismissed)
            Positioned.fill(
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 144, 24, 90),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: _buildLocationNotice(),
                    ),
                  ),
                ),
              ),
            ),
          if (state.isLoading &&
              (_locationIssue == null || _locationNoticeDismissed))
            const Positioned.fill(
              child: IgnorePointer(
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          if (!state.isLoading &&
              state.venues.isEmpty &&
              (_locationIssue == null || _locationNoticeDismissed))
            Positioned(
              left: 24,
              right: 24,
              bottom: 92,
              child: _MapMessage(
                message:
                    state.errorMessage ??
                    (state.selectedSake == null
                        ? (state.ownOnly
                              ? '登録した場所はまだありません。'
                              : 'この範囲には店舗と日本酒の登録がありません。')
                        : (Localizations.localeOf(context).languageCode == 'en'
                              ? 'No places serving ${state.selectedSake!.name} have been added.'
                              : '「${state.selectedSake!.name}」が登録されている店舗はありません。')),
                onRetry: state.errorMessage == null ? null : notifier.refresh,
              ),
            ),
          Positioned(
            right: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              left: false,
              child: Material(
                color: Colors.white,
                elevation: 5,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: context.uiText('現在地へ移動'),
                  onPressed: _isLocating ? null : _moveToCurrentLocation,
                  icon: _isLocating
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Color(0xFF143861),
                          ),
                        )
                      : const Icon(Icons.my_location, color: Color(0xFF143861)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadVisibleBounds(SakeMapPageNotifier notifier) async {
    final controller = _mapController;
    if (controller == null) return;
    final bounds = await controller.getVisibleRegion();
    await notifier.loadBounds(bounds, _zoom);
  }

  Future<void> _selectSakeAndMoveToNearest(
    SakeMapPageNotifier notifier,
    SakeMapSearchResult sake,
  ) async {
    _searchController.text = sake.name;
    FocusScope.of(context).unfocus();
    final origin = await _resolveNearestSearchOrigin();
    if (!mounted) return;
    final nearest = await notifier.selectSake(sake, origin: origin);
    if (!mounted || nearest == null) return;
    await _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(nearest.latitude, nearest.longitude),
          zoom: 15.5,
        ),
      ),
    );
  }

  Future<LatLng> _resolveNearestSearchOrigin() async {
    final lastKnownLocation = _lastKnownLocation;
    if (lastKnownLocation != null) return lastKnownLocation;
    try {
      if (await Geolocator.isLocationServiceEnabled()) {
        final permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always) {
          final position = await Geolocator.getLastKnownPosition();
          if (position != null) {
            return _lastKnownLocation = LatLng(
              position.latitude,
              position.longitude,
            );
          }
        }
      }
    } catch (error) {
      logger.info('最寄り店舗検索用の現在地を取得できませんでした: $error');
    }

    final controller = _mapController;
    if (controller == null) return _initialCamera.target;
    final bounds = await controller.getVisibleRegion();
    return LatLng(
      (bounds.southwest.latitude + bounds.northeast.latitude) / 2,
      (bounds.southwest.longitude + bounds.northeast.longitude) / 2,
    );
  }

  Future<void> _moveToCurrentLocationIfAvailable() async {
    final controller = _mapController;
    if (controller == null || _isLocating) return;
    try {
      if (!await _refreshLocationAccess()) return;
      if (!mounted) return;
      setState(() => _isLocating = true);
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 12),
      );
      if (!mounted) return;
      _lastKnownLocation = LatLng(position.latitude, position.longitude);
      await _moveCameraToPosition(controller, position);
    } catch (error) {
      logger.info('初期表示用の現在地を取得できませんでした: $error');
      _setLocationIssue(_LocationIssue.unavailable);
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _moveToCurrentLocation() async {
    final controller = _mapController;
    if (controller == null || _isLocating) return;
    setState(() {
      _isLocating = true;
      _locationNoticeDismissed = false;
    });

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (!mounted) return;
        _setLocationIssue(_LocationIssue.serviceDisabled);
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (!mounted) return;
      if (permission == LocationPermission.deniedForever) {
        _setLocationIssue(_LocationIssue.deniedForever);
        return;
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        _setLocationIssue(_LocationIssue.denied);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 12),
      );
      if (!mounted) return;
      _lastKnownLocation = LatLng(position.latitude, position.longitude);
      await _moveCameraToPosition(controller, position);
    } on TimeoutException {
      _setLocationIssue(_LocationIssue.unavailable);
    } catch (error) {
      logger.warning('マップで現在地を取得できませんでした: $error');
      _setLocationIssue(_LocationIssue.unavailable);
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _moveCameraToPosition(
    GoogleMapController controller,
    Position position,
  ) async {
    _setLocationIssue(null);
    if (!_showMyLocation) setState(() => _showMyLocation = true);
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(position.latitude, position.longitude),
          zoom: 15.5,
        ),
      ),
    );
  }

  Future<void> _openVenueInMaps(MapVenue venue) async {
    AppAnalytics.instance.event('map', 'map');
    final placeId = venue.providerPlaceId?.trim();
    final name = venue.displayName.trim();
    final coordinates = '${venue.latitude},${venue.longitude}';
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': name.isEmpty ? coordinates : '$name $coordinates',
      if (placeId != null && placeId.isNotEmpty) 'query_place_id': placeId,
    });
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (error) {
      logger.warning('店舗の地図を開けませんでした: $error');
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.uiText('地図を開けませんでした。もう一度お試しください。'))),
    );
  }

  Future<void> _openFavorites() async {
    final favorites = context.read<VenueFavoritesController>();
    final venue = await showModalBottomSheet<MapVenue>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => VenueFavoritesSheet(
        controller: favorites,
        onShowVenue: (venue) => Navigator.of(sheetContext).pop(venue),
        onOpenMaps: _openVenueInMaps,
      ),
    );
    if (venue == null || !mounted) return;
    final notifier = context.read<SakeMapPageNotifier>();
    _searchController.clear();
    notifier.focusVenue(venue);
    final controller = _mapController;
    if (controller != null) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(venue.latitude, venue.longitude), 16),
      );
    } else {
      _pendingFavoriteVenue = venue;
    }
    if (mounted) await _showVenueSakes(context, notifier, venue);
  }

  void _requestMarkerIcons(List<MapVenue> venues) {
    for (final venue in venues) {
      final key = _markerKey(venue);
      if (_markerIcons.containsKey(key) || !_requestedMarkerKeys.add(key)) {
        continue;
      }
      final request = _MarkerIconRequest(
        key: key,
        imageUrl: venue.latestImageUrl,
        recordCount: venue.recordCount,
      );
      unawaited(_loadFallbackMarker(request));
      if (request.imageUrl != null) _pendingMarkerRequests.add(request);
    }
    _drainMarkerQueue();
  }

  void _drainMarkerQueue() {
    if (!mounted) {
      _pendingMarkerRequests.clear();
      return;
    }
    while (_activeMarkerLoads < 4 && _pendingMarkerRequests.isNotEmpty) {
      final request = _pendingMarkerRequests.removeFirst();
      _activeMarkerLoads += 1;
      unawaited(
        _loadMarkerIcon(request).whenComplete(() {
          _activeMarkerLoads -= 1;
          _drainMarkerQueue();
        }),
      );
    }
  }

  Future<void> _loadMarkerIcon(_MarkerIconRequest request) async {
    try {
      final imageUrl = request.imageUrl;
      if (imageUrl == null) return;
      final uri = Uri.tryParse(imageUrl);
      if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
        return;
      }
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode < 200 || response.statusCode >= 300) return;
      final icon = await createCircularSakeMarker(
        response.bodyBytes,
        recordCount: request.recordCount,
      );
      if (!mounted) return;
      setState(() => _markerIcons[request.key] = icon);
    } catch (error) {
      logger.info('地図ピン画像を読み込めませんでした: $error');
    }
  }

  Future<void> _loadFallbackMarker(_MarkerIconRequest request) async {
    try {
      final icon = await (_fallbackMarkerIcons[request.recordCount] ??=
          createCircularSakeMarker(null, recordCount: request.recordCount));
      if (!mounted || _markerIcons.containsKey(request.key)) return;
      setState(() => _markerIcons[request.key] = icon);
    } catch (error) {
      logger.info('地図の代替ピンを生成できませんでした: $error');
    }
  }

  String _markerKey(MapVenue venue) =>
      '${venue.latestImageUrl ?? 'fallback'}#${venue.recordCount}';

  Stream<List<MenuAnalysisHistoryItem>> _watchVenueMenus(
    MapVenue venue,
    AuthRepository auth,
    ApiClient api,
  ) async* {
    final ownerId = auth.currentUser?.uid;
    final repository = MenuAnalysisHistoryRepository(ownerId: ownerId);
    bool isOwner() => auth.currentUser?.uid == ownerId;
    Future<List<MenuAnalysisHistoryItem>> load() async {
      final histories = await repository.load();
      if (!isOwner()) return [];
      return histories.where((item) {
        final place = item.drinkingPlace;
        final sameVenue =
            place?.venueId == venue.venueId ||
            (venue.providerPlaceId != null &&
                place?.providerPlaceId == venue.providerPlaceId);
        return sameVenue &&
            (item.imagePath?.isNotEmpty == true ||
                item.base64Image?.isNotEmpty == true);
      }).toList()..sort((a, b) => b.date.compareTo(a.date));
    }

    yield await load();
    if (ownerId == null || !isOwner()) return;
    try {
      await repository.synchronize(api, isOwner);
      yield await load();
    } catch (error) {
      logger.warning('店舗のメニュー画像を同期できませんでした: $error');
    }
  }

  Future<void> _showVenueSakes(
    BuildContext context,
    SakeMapPageNotifier notifier,
    MapVenue venue,
  ) async {
    AppAnalytics.instance.event('map', 'place');
    final favorites = context.read<VenueFavoritesController>();
    // Keep one request while the sheet is resized or rebuilt.
    final sakesFuture = notifier.loadVenueSakes(venue.venueId);
    final menusStream = _watchVenueMenus(
      venue,
      context.read<AuthRepository>(),
      context.read<ApiClient>(),
    );
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF5F7FA),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .58,
        minChildSize: .35,
        maxChildSize: .9,
        builder: (_, scrollController) => SafeArea(
          top: false,
          child: FutureBuilder<List<VenueSake>>(
            future: sakesFuture,
            builder: (sheetContentContext, snapshot) {
              final sakes = snapshot.data ?? const <VenueSake>[];
              final loading = snapshot.connectionState != ConnectionState.done;
              return CustomScrollView(
                controller: scrollController,
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 12, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              margin: const EdgeInsets.only(bottom: 18),
                              decoration: BoxDecoration(
                                color: const Color(0xFFCBD2DC),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE7EEF6),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.storefront_outlined,
                                  color: Color(0xFF143861),
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      venue.displayName,
                                      style: const TextStyle(
                                        color: Color(0xFF143861),
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: context.uiText('閉じる'),
                                onPressed: () =>
                                    Navigator.of(sheetContext).pop(),
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: Color(0xFF647184),
                                  size: 22,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          VenueHeaderActions(
                            controller: favorites,
                            venue: venue,
                            onOpenMaps: () => _openVenueInMaps(venue),
                          ),
                          const SizedBox(height: 10),
                          const MapStockDisclaimer(),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: StreamBuilder<List<MenuAnalysisHistoryItem>>(
                      stream: menusStream,
                      builder: (_, menus) =>
                          VenueMenuCarousel(menus: menus.data ?? const []),
                    ),
                  ),
                  if (!loading && !snapshot.hasError && sakes.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                        child: Text(
                          '${sakes.length}種類の日本酒',
                          style: const TextStyle(
                            color: Color(0xFF143861),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  if (loading)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(48),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF143861),
                          ),
                        ),
                      ),
                    )
                  else if (snapshot.hasError || sakes.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          snapshot.hasError
                              ? '日本酒の一覧を読み込めませんでした。もう一度店舗を開いてください。'
                              : '公開された日本酒記録はありません。',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF647184),
                            height: 1.5,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                      sliver: SliverList.separated(
                        itemCount: sakes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          final sake = sakes[index];
                          final subtitle = [
                            if (sake.brewery?.trim().isNotEmpty == true)
                              sake.brewery!,
                            if (sake.type?.trim().isNotEmpty == true)
                              sake.type!,
                          ].join('・');
                          return Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () {
                                AppAnalytics.instance.event('map', 'detail');
                                Navigator.of(sheetContext).pop();
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        SakeMasterDetailPage(venueSake: sake),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    _SakeThumbnail(
                                      imageUrl: preferredSakeImagePath(
                                        thumbnailImageUrl:
                                            sake.thumbnailImageUrl,
                                        primaryImageUrl: sake.primaryImageUrl,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            sake.name,
                                            style: const TextStyle(
                                              color: Color(0xFF143861),
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              height: 1.4,
                                            ),
                                          ),
                                          if (subtitle.isNotEmpty) ...[
                                            const SizedBox(height: 5),
                                            Text(
                                              subtitle,
                                              style: const TextStyle(
                                                color: Color(0xFF647184),
                                                fontSize: 12,
                                                height: 1.4,
                                              ),
                                            ),
                                          ],
                                          const SizedBox(height: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFEFF4FA),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '${sake.recordCount}件の登録',
                                              style: const TextStyle(
                                                color: Color(0xFF143861),
                                                fontSize: 11,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: Color(0xFF9CA6B4),
                                      size: 22,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

const _nearbyMarkerDistancePixels = 74.0;
const _minimumNearbyMarkerZoom = 14.0;

_NearbyMarkerLayout _layoutNearbyMarkers(List<MapVenue> venues, double zoom) {
  if (venues.length < 2 || zoom < _minimumNearbyMarkerZoom) {
    return const _NearbyMarkerLayout();
  }

  final worldSize = 256 * math.pow(2.0, zoom).toDouble();
  final remaining = venues.toList(growable: true)
    ..sort((left, right) => left.venueId.compareTo(right.venueId));
  final worldPositions = <String, Offset>{
    for (final venue in venues)
      venue.venueId: _toWorldPixel(
        LatLng(venue.latitude, venue.longitude),
        worldSize,
      ),
  };
  final positions = <String, LatLng>{};
  final connectorLines = <Polyline>{};

  while (remaining.isNotEmpty) {
    final seed = remaining.removeAt(0);
    final seedPosition = worldPositions[seed.venueId]!;
    final group = <MapVenue>[seed];
    for (var index = remaining.length - 1; index >= 0; index -= 1) {
      final candidate = remaining[index];
      if ((worldPositions[candidate.venueId]! - seedPosition).distance <=
          _nearbyMarkerDistancePixels) {
        group.add(candidate);
        remaining.removeAt(index);
      }
    }
    if (group.length == 1) continue;

    group.sort((left, right) => left.venueId.compareTo(right.venueId));
    final center =
        group
            .map((venue) => worldPositions[venue.venueId]!)
            .reduce((left, right) => left + right) /
        group.length.toDouble();
    final radius = _nearbyMarkerRadius(group.length);

    for (var index = 0; index < group.length; index += 1) {
      final venue = group[index];
      final angle = group.length == 2
          ? math.pi * index
          : -math.pi / 2 + (2 * math.pi * index / group.length);
      final displayPixel =
          center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      final displayPosition = _fromWorldPixel(displayPixel, worldSize);
      final actualPosition = LatLng(venue.latitude, venue.longitude);
      positions[venue.venueId] = displayPosition;
      connectorLines.add(
        Polyline(
          polylineId: PolylineId('nearby-marker-${venue.venueId}'),
          points: [actualPosition, displayPosition],
          color: const Color(0xFF143861).withValues(alpha: 0.42),
          width: 2,
        ),
      );
    }
  }

  return _NearbyMarkerLayout(
    positions: positions,
    connectorLines: connectorLines,
  );
}

double _nearbyMarkerRadius(int count) {
  if (count == 2) return 42;
  final radius = 38 / math.sin(math.pi / count);
  return radius.clamp(48, 110).toDouble();
}

Offset _toWorldPixel(LatLng position, double worldSize) {
  final sinLatitude = math
      .sin(position.latitude * math.pi / 180)
      .clamp(-0.9999, 0.9999)
      .toDouble();
  return Offset(
    (position.longitude + 180) / 360 * worldSize,
    (0.5 - math.log((1 + sinLatitude) / (1 - sinLatitude)) / (4 * math.pi)) *
        worldSize,
  );
}

LatLng _fromWorldPixel(Offset pixel, double worldSize) {
  final longitude = pixel.dx / worldSize * 360 - 180;
  final mercator = math.pi - 2 * math.pi * pixel.dy / worldSize;
  final hyperbolicSine = (math.exp(mercator) - math.exp(-mercator)) / 2;
  final latitude = 180 / math.pi * math.atan(hyperbolicSine);
  return LatLng(latitude, longitude);
}

class _NearbyMarkerLayout {
  const _NearbyMarkerLayout({
    this.positions = const {},
    this.connectorLines = const {},
  });

  final Map<String, LatLng> positions;
  final Set<Polyline> connectorLines;
}

class _MarkerIconRequest {
  const _MarkerIconRequest({
    required this.key,
    required this.imageUrl,
    required this.recordCount,
  });

  final String key;
  final String? imageUrl;
  final int recordCount;
}

class _SakeThumbnail extends StatelessWidget {
  const _SakeThumbnail({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset(
      'assets/images/sake_placeholder.png',
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const Icon(Icons.wine_bar_outlined),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 64,
        height: 84,
        child: ColoredBox(
          color: const Color(0xFFE7EBEF),
          child: imageUrl == null || isSakePlaceholderImagePath(imageUrl)
              ? fallback
              : Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => fallback,
                ),
        ),
      ),
    );
  }
}

class _MapMessage extends StatelessWidget {
  const _MapMessage({required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Material(
    elevation: 4,
    borderRadius: BorderRadius.circular(14),
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(child: Text(context.uiText(message))),
          if (onRetry != null)
            IconButton(onPressed: onRetry, icon: const Icon(Icons.refresh)),
        ],
      ),
    ),
  );
}
