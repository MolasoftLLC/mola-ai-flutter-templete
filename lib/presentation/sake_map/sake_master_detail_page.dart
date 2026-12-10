import '../../common/localization/sake_detail_localizations.dart';
import '../../common/review/review_request_coordinator.dart';
import 'package:mola_gemini_flutter_template/common/analytics/app_analytics.dart';
import 'dart:async';
import 'dart:io';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../common/localization/localization_extensions.dart';
import '../../common/access_url.dart';
import '../../common/logger.dart';
import '../../common/sake/master.dart' as sake_master;
import '../../common/sake/taste_match.dart';
import '../../common/sake/menu_taste_summary.dart';
import '../common/widgets/sake_taste_widgets.dart';
import '../common/dialogs/ai_data_consent_dialog.dart';
import '../../common/utils/custom_image_picker.dart';
import '../../common/utils/image_cropper_service.dart';
import '../../common/utils/sake_image_utils.dart';
import '../../common/utils/snack_bar_utils.dart';
import '../../domain/eintities/sake_label_scan.dart';
import '../../domain/eintities/preferences/taste_preference_profile.dart';
import '../../domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import '../../domain/notifier/auth/auth_notifier.dart';
import '../../domain/notifier/recent_sake_history.dart';
import '../../domain/notifier/favorite/favorite_notifier.dart';
import '../../domain/notifier/my_page/my_page_notifier.dart';
import '../../domain/notifier/saved_sake/saved_sake_notifier.dart';
import '../../domain/repository/place_map_repository.dart';
import '../../domain/repository/auth_repository.dart';
import '../../domain/repository/sake_menu_recognition_repository.dart';
import '../../domain/repository/sake_scan_repository.dart';
import '../../domain/repository/sake_community_repository.dart';
import '../common/widgets/guest_limit_dialog.dart';
import '../my_page/widgets/place_picker_sheet.dart';
import '../sake_scan/sake_scan_page.dart';
import '../timeline/timeline_page_notifier.dart';
import 'sake_map_page.dart';
import 'same_brand_sake_section.dart';
import 'prefecture_stamp_link.dart';
import '../sake_scan/widgets/scan_record_questions.dart';
import '../new_home/widgets/sake_stamp_awards.dart';

const _navy = Color(0xFF143861);
const _orange = Color(0xFFFF7A1A);

class SakeMasterDetailPage extends StatefulWidget {
  const SakeMasterDetailPage({
    super.key,
    required this.venueSake,
    this.recordRecentView = false,
    this.offerScanQuestions = false,
    this.stampScanSakeId,
  });
  final bool recordRecentView;
  final bool offerScanQuestions;

  /// Only the product confirmed in this label scan can earn a detail stamp.
  /// Ordinary detail routes (timeline, search, history, catalog) leave it null.
  final int? stampScanSakeId;
  final VenueSake venueSake;

  @override
  State<SakeMasterDetailPage> createState() => _SakeMasterDetailPageState();
}

class _SakeMasterDetailPageState extends State<SakeMasterDetailPage> {
  final _detailAnswers = ScanRecordAnswers();
  DrinkingPlace? _questionPlace;
  bool _detailQuestionsDone = false;
  bool _detailQuestionsDismissed = false;
  bool _openingQuestionRecord = false;

  Future<void> _confirmQuestionRecord(Sake sake) async {
    final notifier = _savedSakeNotifier;
    if (notifier == null || _openingQuestionRecord) return;
    final saved = _findSavedSake(notifier, sake);
    if (saved == null) return;
    setState(() => _openingQuestionRecord = true);
    try {
      final didSave = await showSakeRecordEditorSheet(
        context,
        notifier: notifier,
        sake: saved,
        draftMemo: _detailAnswers.memo,
        draftPlace: _questionPlace,
      );
      if (mounted && didSave) setState(() => _detailQuestionsDismissed = true);
    } finally {
      if (mounted) setState(() => _openingQuestionRecord = false);
    }
  }

  Future<SakeOverview>? _future;
  final ScrollController _scrollController = ScrollController();
  bool _initialized = false;
  String? _requestedLocale;
  bool _recentViewRecorded = false;
  bool _showCompactHeader = false;
  bool _showFloatingReview = false;
  SakeOverview? _headerOverview;
  SavedSakeNotifier? _savedSakeNotifier;
  FavoriteNotifier? _favoriteNotifier;
  void Function()? _removeSavedSakeListener;
  void Function()? _removeFavoriteListener;
  Timer? _masterEnrichmentPollTimer;
  var _masterEnrichmentPollCount = 0;
  bool _isLensAnalyzing = false;
  int? _lensScheduledSakeId;
  int _lensAnalysisGeneration = 0;
  int _overviewRequestGeneration = 0;

  bool _acceptLensResult(int sakeId, int generation) =>
      mounted &&
      ModalRoute.of(context)?.isActive != false &&
      generation == _lensAnalysisGeneration &&
      (_selectedSakeId ??
              _headerOverview?.sake.sakeId ??
              widget.venueSake.sakeId) ==
          sakeId;

  void _scheduleStampAward(SakeOverview overview) {
    if (widget.stampScanSakeId == null ||
        widget.stampScanSakeId != overview.sake.sakeId) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !identical(_headerOverview, overview) ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      unawaited(
        SakeStampAwardSession.detail(
          context,
          overview,
          scannedSakeId: widget.stampScanSakeId,
        ),
      );
    });
  }

  void _scheduleLensAnalysis(SakeOverview overview) {
    final status = overview.lensDetailAnalysisStatus;
    final id = overview.sake.sakeId;
    if (id == null || _lensScheduledSakeId == id) return;
    if (_lensScheduledSakeId != null && _lensScheduledSakeId != id) {
      _lensAnalysisGeneration++;
      _isLensAnalyzing = false;
    }
    _lensScheduledSakeId = id;
    if (status == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          ModalRoute.of(context)?.isActive == false ||
          _headerOverview?.sake.sakeId != id) {
        return;
      }
      if (status == 'idle' || status == 'running') {
        unawaited(_analyzeLensDetails(id));
      }
    });
  }

  Future<void> _analyzeLensDetails(int sakeId, {bool retry = false}) async {
    if (_isLensAnalyzing) return;
    final repository = context.read<SakeScanRepository>();
    if (repository is! LensDetailAnalysisRepository) return;
    final analysisRepository = repository as LensDetailAnalysisRepository;
    final generation = ++_lensAnalysisGeneration;
    setState(() {
      _isLensAnalyzing = true;
    });
    try {
      var status = await analysisRepository.startLensDetailAnalysis(
        sakeId,
        retry: retry,
      );
      final deadline = DateTime.now().add(const Duration(minutes: 16));
      while (status == 'running' && DateTime.now().isBefore(deadline)) {
        if (!_acceptLensResult(sakeId, generation)) return;
        await Future<void>.delayed(const Duration(seconds: 3));
        if (!_acceptLensResult(sakeId, generation)) return;
        status = await analysisRepository.fetchLensDetailAnalysisStatus(sakeId);
      }
      if (!_acceptLensResult(sakeId, generation)) return;
      if (status != 'completed' && status != 'partial') {
        throw StateError('Lens detail analysis: $status');
      }
      final updated = (await repository.fetchOverview(
        sakeId,
      )).retainEnglishDisplayFrom(_headerOverview, _requestedLocale ?? 'ja');
      if (!mounted || !_acceptLensResult(sakeId, generation)) return;
      setState(() {
        _overviewRequestGeneration++;
        _isFetchingDetails = false;
        _headerOverview = updated;
        _future = Future.value(updated);
        _isLensAnalyzing = false;
      });
      _scheduleStampAward(updated);
      _scheduleMasterEnrichmentPolling(updated);
      // Merge only product information into the current record, preserving edits
      // made to photos, ratings and notes while the analysis was running.
      final notifier = _savedSakeNotifier;
      final savedId = _findSavedSake(notifier, updated.sake)?.savedId;
      if (notifier != null && savedId != null) {
        unawaited(
          notifier.updateSavedSakeWithInfo(savedId, updated.sake).catchError((
            Object error,
          ) {
            logger.warning('解析後の商品情報を保存記録へ反映できませんでした: $error');
          }),
        );
      }
      SnackBarUtils.showInfoSnackBar(
        context,
        message: context.sakeText('解析完了'),
      );
    } catch (_) {
      if (!mounted || !_acceptLensResult(sakeId, generation)) return;
      setState(() {
        _isLensAnalyzing = false;
      });
      SnackBarUtils.showSnackBar(
        context,
        message: context.sakeText('詳細情報を取得できませんでした'),
        duration: const Duration(seconds: 5),
        persist: false,
        action: SnackBarAction(
          label: context.sakeText('再試行'),
          onPressed: () {
            if (_acceptLensResult(sakeId, generation)) {
              unawaited(_analyzeLensDetails(sakeId, retry: true));
            }
          },
        ),
      );
    } finally {
      if (_acceptLensResult(sakeId, generation)) {
        setState(() => _isLensAnalyzing = false);
      }
    }
  }

  var _isFetchingDetails = false;
  var _isSharingTimeline = false;
  var _isCorrectingProduct = false;
  int? _selectedSakeId;

  bool get _isAiSearchCandidate =>
      widget.venueSake.sakeId == null &&
      (widget.venueSake.searchToken?.startsWith('candidate:') ?? false);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bindNotifiers();
    final locale = Localizations.localeOf(context).languageCode;
    if (_initialized && _requestedLocale == locale) return;
    if (_initialized) {
      _lensAnalysisGeneration++;
      _lensScheduledSakeId = null;
      _isLensAnalyzing = false;
    }
    _requestedLocale = locale;
    _masterEnrichmentPollTimer?.cancel();
    _headerOverview = null;
    _initialized = true;
    _isFetchingDetails = true;
    _future = _fetch();
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateCompactHeaderVisibility);
  }

  void _updateCompactHeaderVisibility() {
    final offset = _scrollController.hasClients
        ? _scrollController.offset
        : 0.0;
    final shouldShow = offset >= 180;
    final shouldShowReview = offset >= 320;
    if (mounted &&
        (shouldShow != _showCompactHeader ||
            shouldShowReview != _showFloatingReview)) {
      setState(() {
        _showCompactHeader = shouldShow;
        _showFloatingReview = shouldShowReview;
      });
    }
  }

  void _bindNotifiers() {
    final saved = Provider.of<SavedSakeNotifier?>(context, listen: false);
    final favorite = Provider.of<FavoriteNotifier?>(context, listen: false);
    if (!identical(_savedSakeNotifier, saved)) {
      _removeSavedSakeListener?.call();
      _savedSakeNotifier = saved;
      _removeSavedSakeListener = _savedSakeNotifier?.addListener(
        (_) => _refreshFromNotifier(),
      );
    }
    if (!identical(_favoriteNotifier, favorite)) {
      _removeFavoriteListener?.call();
      _favoriteNotifier = favorite;
      _removeFavoriteListener = _favoriteNotifier?.addListener(
        (_) => _refreshFromNotifier(),
      );
    }
  }

  void _refreshFromNotifier() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _masterEnrichmentPollTimer?.cancel();
    _scrollController
      ..removeListener(_updateCompactHeaderVisibility)
      ..dispose();
    _removeSavedSakeListener?.call();
    _removeFavoriteListener?.call();
    super.dispose();
  }

  Future<SakeOverview> _fetch() async {
    final requestGeneration = ++_overviewRequestGeneration;
    final id =
        _selectedSakeId ??
        _headerOverview?.sake.sakeId ??
        widget.venueSake.sakeId;
    try {
      SakeOverview overview;
      if (id != null && id > 0) {
        overview = await context.read<SakeScanRepository>().fetchOverview(
          id,
          trackView: true,
        );
      } else if (_isAiSearchCandidate) {
        final analyzed = await context
            .read<SakeMenuRecognitionRepository>()
            .resolveSakeCandidateOverview(widget.venueSake.searchToken!);
        if (analyzed == null) {
          throw StateError('AI候補の詳細情報を取得できませんでした');
        }
        overview = analyzed;
      } else {
        throw StateError('詳細取得に必要な日本酒IDがありません');
      }

      overview = overview.retainEnglishDisplayFrom(
        _headerOverview,
        _requestedLocale ?? 'ja',
      );
      if (mounted && requestGeneration == _overviewRequestGeneration) {
        setState(() => _headerOverview = overview);
        if (widget.recordRecentView && !_recentViewRecorded) {
          _recentViewRecorded = true;
          context.read<RecentSakeHistory>().record(overview.sake);
        }
        unawaited(_syncOverviewToSavedRecord(overview));
        _scheduleMasterEnrichmentPolling(overview);
        _scheduleLensAnalysis(overview);
        _scheduleStampAward(overview);
      }
      AppAnalytics.instance.event('detail', 'detail', kind: 'success');
      return overview;
    } catch (_) {
      AppAnalytics.instance.event('detail', 'detail', kind: 'failure');
      rethrow;
    } finally {
      if (mounted && requestGeneration == _overviewRequestGeneration) {
        setState(() => _isFetchingDetails = false);
      }
    }
  }

  void _scheduleMasterEnrichmentPolling(SakeOverview overview) {
    _masterEnrichmentPollTimer?.cancel();
    if (!mounted) return;
    if (!overview.translationPending &&
        (!overview.masterEnrichmentPending ||
            overview.master.tasteProfile != null)) {
      return;
    }
    _masterEnrichmentPollCount = 0;
    var fetching = false;
    _masterEnrichmentPollTimer = Timer.periodic(const Duration(seconds: 2), (
      timer,
    ) async {
      final requestGeneration = _overviewRequestGeneration;
      final sakeId = _headerOverview?.sake.sakeId ?? widget.venueSake.sakeId;
      if (!mounted ||
          sakeId == null ||
          sakeId <= 0 ||
          _masterEnrichmentPollCount >= 30) {
        timer.cancel();
        return;
      }
      if (fetching) return;
      fetching = true;
      _masterEnrichmentPollCount += 1;
      try {
        final response = await context.read<SakeScanRepository>().fetchOverview(
          sakeId,
        );
        final refreshed = response.retainEnglishDisplayFrom(
          _headerOverview,
          _requestedLocale ?? 'ja',
        );
        if (!mounted || requestGeneration != _overviewRequestGeneration) return;
        setState(() => _headerOverview = refreshed);
        unawaited(_syncOverviewToSavedRecord(refreshed));
        if (!refreshed.translationPending &&
            (!refreshed.masterEnrichmentPending ||
                refreshed.master.tasteProfile != null)) {
          timer.cancel();
        }
      } catch (_) {
        // 初回の詳細は表示済みなので、次回アクセス時に再試行する。
      } finally {
        fetching = false;
      }
    });
  }

  Future<void> _syncOverviewToSavedRecord(SakeOverview overview) async {
    if ((overview.sake.sakeId ?? 0) <= 0) return;
    final notifier = _savedSakeNotifier;
    final record = _findSavedSake(notifier, overview.sake);
    if (notifier == null || record == null) return;
    final savedId = record.savedId;
    if (savedId == null || savedId.isEmpty) return;
    final primary = overview.sake.primaryImageUrl?.trim();
    final thumbnail = overview.sake.thumbnailImageUrl?.trim();
    final description = overview.sake.description?.trim();
    if ((primary == null || primary.isEmpty) &&
        (thumbnail == null || thumbnail.isEmpty) &&
        (description == null || description.isEmpty)) {
      return;
    }
    final nextPrimary = primary?.isNotEmpty == true
        ? primary
        : record.primaryImageUrl;
    final nextThumbnail = thumbnail?.isNotEmpty == true
        ? thumbnail
        : record.thumbnailImageUrl;
    if (record.primaryImageUrl == nextPrimary &&
        record.thumbnailImageUrl == nextThumbnail &&
        (description == null ||
            description.isEmpty ||
            record.description?.trim() == description)) {
      return;
    }
    await notifier.updateSavedSakeWithInfo(savedId, overview.sake);
  }

  Future<void> _reload() async {
    setState(() {
      _isFetchingDetails = true;
      _future = _fetch();
    });
    try {
      await _future;
    } catch (_) {
      // FutureBuilder presents the failure and retry action.
    }
  }

  Future<void> _openSakeActionsMenu(
    SakeOverview overview,
    Sake? personalRecord,
  ) async {
    if (_isCorrectingProduct || _isSharingTimeline) return;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                context.sakeText('この日本酒の操作'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.open_in_browser),
              title: Text(context.sakeText('この名前でブラウザで検索')),
              onTap: () => Navigator.pop(sheetContext, 'browser'),
            ),
            ListTile(
              leading: const Icon(Icons.ios_share_outlined),
              title: Text(
                context.sakeText(
                  personalRecord?.isPublic == true
                      ? 'タイムライン投稿を編集'
                      : 'タイムラインで共有',
                ),
              ),
              onTap: () => Navigator.pop(sheetContext, 'timeline'),
            ),
            if (personalRecord != null) ...[
              ListTile(
                leading: const Icon(Icons.format_list_bulleted),
                title: Text(context.sakeText('同じ銘柄から選び直す')),
                subtitle: Text(context.sakeText('自分の保存記録の商品を選び直します')),
                onTap: () => Navigator.pop(sheetContext, 'select'),
              ),
              ListTile(
                leading: const Icon(Icons.image_search_outlined),
                title: Text(context.sakeText('全く違うので再解析')),
                subtitle: Text(context.sakeText('登録済みのラベル画像でもう一度解析します')),
                onTap: () => Navigator.pop(sheetContext, 'reanalyze'),
              ),
            ],
            ListTile(
              leading: const Icon(Icons.close),
              title: Text(context.sakeText('キャンセル')),
              onTap: () => Navigator.pop(sheetContext),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'browser') {
      final name = overview.sake.name?.trim();
      final query = name == null || name.isEmpty
          ? widget.venueSake.name.trim()
          : name;
      try {
        if (!await launchUrl(
          // Open our unassociated domain first, then navigate to search inside
          // the user's browser instead of launching Google's app directly.
          Uri.parse(sakeMenuUrl)
              .resolve('/web/sake-search')
              .replace(
                queryParameters: {
                  'q': query,
                  'lang': Localizations.localeOf(context).languageCode,
                },
              ),
          mode: LaunchMode.externalApplication,
        )) {
          throw StateError('Cannot open browser');
        }
      } catch (_) {
        if (mounted) {
          SnackBarUtils.showWarningSnackBar(
            context,
            message: context.sakeText('ブラウザを開けませんでした'),
          );
        }
      }
    } else if (action == 'timeline') {
      await _openTimelineShare(overview.sake);
    } else if (action == 'select' && personalRecord != null) {
      await _showRelatedProductSelection(overview, personalRecord);
    } else if (action == 'reanalyze' && personalRecord != null) {
      await _reanalyzeSavedImages(personalRecord);
    }
  }

  Future<void> _showRelatedProductSelection(
    SakeOverview overview,
    Sake personalRecord,
  ) async {
    setState(() => _isCorrectingProduct = true);
    final List<Sake> products;
    try {
      products = await _loadRelatedProducts(overview);
    } catch (_) {
      if (mounted) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('同じ銘柄の商品を取得できませんでした。もう一度お試しください。'),
        );
      }
      return;
    } finally {
      if (mounted) setState(() => _isCorrectingProduct = false);
    }
    if (!mounted || ModalRoute.of(context)?.isActive == false) return;
    if (products.isEmpty) {
      SnackBarUtils.showInfoSnackBar(
        context,
        message: context.sakeText('同じ銘柄に選び直せる登録商品がありません。'),
      );
      return;
    }
    final selected = await showModalBottomSheet<Sake>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: FractionallySizedBox(
          heightFactor: .72,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.sakeText('同じ銘柄の商品から再選択'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(context.sakeText('選択後、写真・場所・評価・メモはその商品へ移管されます。')),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, index) {
                    final product = products[index];
                    return ListTile(
                      leading: SizedBox(
                        width: 42,
                        height: 54,
                        child: _BottleImage(
                          url:
                              product.primaryImageUrl ??
                              product.thumbnailImageUrl,
                        ),
                      ),
                      title: Text(product.name ?? ''),
                      subtitle: product.type == null
                          ? null
                          : Text(product.type!),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pop(sheetContext, product),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected?.sakeId == null) return;
    await _reassignToSakeId(personalRecord, selected!.sakeId!);
  }

  Future<List<Sake>> _loadRelatedProducts(SakeOverview overview) async {
    final repository = context.read<SakeScanRepository>();
    final currentId = overview.sake.sakeId;
    final products = <int, Sake>{};
    void addProducts(Iterable<Sake> candidates) {
      for (final product in candidates) {
        final id = product.sakeId;
        if (id != null && id > 0 && id != currentId) products[id] = product;
      }
    }

    if (repository is RelatedSakeProductsRepository && currentId != null) {
      final catalog = repository as RelatedSakeProductsRepository;
      final cursors = <int>{};
      int? cursor;
      do {
        final page = await catalog.fetchRelatedProducts(
          currentId,
          beforeId: cursor,
        );
        addProducts(page.sakes);
        cursor = page.nextCursor;
        if (cursor != null && !cursors.add(cursor)) {
          throw StateError('同じ銘柄の商品の続きが取得できませんでした');
        }
      } while (cursor != null);
    } else {
      addProducts(
        overview.relatedProducts.map(
          (product) => Sake(
            sakeId: product.sakeId,
            name: product.name,
            type: product.type,
            brewery: overview.brewery.name,
            primaryImageUrl: product.imageUrl,
          ),
        ),
      );
    }
    return products.values.toList(growable: false);
  }

  Future<void> _reassignToSakeId(Sake personalRecord, int targetSakeId) async {
    final savedId = personalRecord.savedId;
    final notifier = _savedSakeNotifier;
    if (savedId == null || savedId.isEmpty || notifier == null) return;
    setState(() => _isCorrectingProduct = true);
    try {
      final targetOverview = await context
          .read<SakeScanRepository>()
          .fetchOverview(targetSakeId);
      final reassigned = await notifier.reassignSavedSake(
        savedId: savedId,
        target: targetOverview.sake,
      );
      if (!mounted) return;
      if (reassigned == null) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('保存記録を選択した商品へ移管できませんでした。'),
        );
        return;
      }
      setState(() {
        _selectedSakeId = targetSakeId;
        _headerOverview = targetOverview;
        _isFetchingDetails = true;
        _future = _fetch();
      });
      await _future;
      if (mounted) {
        SnackBarUtils.showInfoSnackBar(
          context,
          message: context.sakeText('写真・場所・評価・メモを選択した商品へ移管しました。'),
        );
      }
    } catch (_) {
      if (mounted) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('商品の再選択を完了できませんでした。'),
        );
      }
    } finally {
      if (mounted) setState(() => _isCorrectingProduct = false);
    }
  }

  Future<void> _reanalyzeSavedImages(Sake personalRecord) async {
    if (!await ensureAiDataConsent(context) || !mounted) return;
    final imagePaths = personalRecord.imagePaths
        ?.where((path) => path.trim().isNotEmpty)
        .toList(growable: false);
    if (imagePaths == null || imagePaths.isEmpty) {
      SnackBarUtils.showWarningSnackBar(
        context,
        message: context.sakeText('再解析に使える登録画像がありません。'),
      );
      return;
    }
    setState(() => _isCorrectingProduct = true);
    try {
      final frontImage = await _fileForReanalysis(imagePaths.first, 0);
      final backImage = imagePaths.length > 1
          ? await _fileForReanalysis(imagePaths[1], 1)
          : null;
      if (!mounted) return;
      final reassigned = await Navigator.of(context).push<Sake>(
        MaterialPageRoute<Sake>(
          builder: (_) => SakeScanPage.wrapped(
            initialFrontImage: frontImage,
            initialBackImage: backImage,
            reassignTarget: personalRecord,
          ),
        ),
      );
      final targetSakeId = reassigned?.sakeId;
      if (!mounted || targetSakeId == null || targetSakeId <= 0) return;
      setState(() {
        _selectedSakeId = targetSakeId;
        _headerOverview = null;
        _isFetchingDetails = true;
        _future = _fetch();
      });
      await _future;
      if (mounted) {
        SnackBarUtils.showInfoSnackBar(
          context,
          message: context.sakeText('再解析結果へ写真・場所・評価・メモを移管しました。'),
        );
      }
    } catch (_) {
      if (mounted) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('登録画像を使った再解析を開始できませんでした。'),
        );
      }
    } finally {
      if (mounted) setState(() => _isCorrectingProduct = false);
    }
  }

  Future<File> _fileForReanalysis(String path, int index) async {
    final trimmed = path.trim();
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      final file = File(trimmed);
      if (await file.exists()) return file;
      throw StateError('登録画像が見つかりません');
    }
    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse(trimmed));
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('画像の取得に失敗しました', uri: Uri.parse(trimmed));
      }
      final bytes = await response.fold<List<int>>(
        <int>[],
        (buffer, chunk) => buffer..addAll(chunk),
      );
      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}/sake-reanalysis-${DateTime.now().microsecondsSinceEpoch}-$index.jpg',
      );
      await file.writeAsBytes(bytes, flush: true);
      return file;
    } finally {
      client.close(force: true);
    }
  }

  String _detailErrorMessage(Object? error) {
    if (error is SakeCandidateResolutionException &&
        Localizations.localeOf(context).languageCode == 'ja') {
      return error.message;
    }
    return context.sakeText('詳細情報を取得できませんでした。');
  }

  Future<void> _handleCommunityImage(SakeCommunityImage image) async {
    if (!image.isOwner && context.read<AuthRepository>().currentUser == null) {
      await GuestLimitDialog.show(
        context,
        title: context.sakeText('報告にはログインが必要です'),
        message: context.sakeText('同じ画像への重複報告を防ぐため、ログインしてください。'),
      );
      return;
    }
    final repository = context.read<SakeCommunityRepository>();
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                image.isOwner ? Icons.delete_outline : Icons.flag_outlined,
              ),
              title: Text(
                context.sakeText(image.isOwner ? 'この画像を削除' : 'この画像を報告'),
              ),
              onTap: () => Navigator.pop(
                sheetContext,
                image.isOwner ? 'delete' : 'report',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: Text(context.sakeText('キャンセル')),
              onTap: () => Navigator.pop(sheetContext),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          context.sakeText(action == 'delete' ? '画像を削除しますか？' : '画像を報告しますか？'),
        ),
        content: Text(
          action == 'delete'
              ? context.sakeText('詳細画面とラベル照合用の参照画像から削除されます。')
              : context.sakeText('不適切な画像として運営に報告します。'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.sakeText('キャンセル')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.sakeText(action == 'delete' ? '削除' : '報告')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      if (action == 'delete') {
        await repository.deleteImage(image.imageId);
      } else {
        await repository.reportImage(image.imageId, reason: '不適切な画像');
      }
      await _reload();
      if (mounted) {
        SnackBarUtils.showInfoSnackBar(
          context,
          message: context.sakeText(
            action == 'delete' ? '画像を削除しました。' : '画像を報告しました。',
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('操作を完了できませんでした。'),
        );
      }
    }
  }

  Future<void> _openReviewEditor(
    Sake sake,
    SakeCommunityReview? current,
  ) async {
    if (context.read<AuthRepository>().currentUser == null) {
      await GuestLimitDialog.show(
        context,
        title: context.sakeText('評価にはログインが必要です'),
        message: context.sakeText('表示名とアイコン付きで、みんなの評価に投稿されます。'),
      );
      return;
    }
    final draft = await showModalBottomSheet<_CommunityReviewDraft>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CommunityReviewEditor(initial: current),
    );
    final sakeId = sake.sakeId;
    if (draft == null || sakeId == null || !mounted) return;
    try {
      if (draft.delete) {
        await context.read<SakeCommunityRepository>().deleteReview(sakeId);
      } else {
        await context.read<SakeCommunityRepository>().saveReview(
          sakeId: sakeId,
          overallRating: draft.overallRating,
          tasteRatings: draft.tasteRatings,
          comment: draft.comment,
          savedId: _findSavedSake(_savedSakeNotifier, sake)?.savedId,
        );
      }
      await _reload();
      if (mounted) {
        SnackBarUtils.showInfoSnackBar(
          context,
          message: context.sakeText(
            draft.delete ? '公開評価を削除しました。' : 'みんなの評価に投稿しました。',
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('評価を保存できませんでした。'),
        );
      }
    }
  }

  Future<void> _reportCommunityReview(int reviewId) async {
    if (context.read<AuthRepository>().currentUser == null) {
      await GuestLimitDialog.show(
        context,
        title: context.sakeText('報告にはログインが必要です'),
        message: context.sakeText('同じ評価への重複報告を防ぐため、ログインしてください。'),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.sakeText('この評価を報告しますか？')),
        content: Text(context.sakeText('不適切な投稿として運営に報告します。')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.sakeText('キャンセル')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.sakeText('報告')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await context.read<SakeCommunityRepository>().reportReview(
        reviewId,
        reason: '不適切な投稿',
      );
      await _reload();
      if (mounted) {
        SnackBarUtils.showInfoSnackBar(
          context,
          message: context.sakeText('評価を報告しました。'),
        );
      }
    } catch (_) {
      if (mounted) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('評価を報告できませんでした。'),
        );
      }
    }
  }

  Future<void> _selectHeaderPlace() async {
    AppAnalytics.instance.event('detail', 'place');
    final notifier = _savedSakeNotifier;
    final overviewSake = _headerOverview?.sake;
    final detailSake = overviewSake ?? _asSake(widget.venueSake);
    final record = _findSavedSake(notifier, detailSake);
    if (notifier == null || record == null) {
      SnackBarUtils.showInfoSnackBar(
        context,
        message: context.sakeText('このお酒を保存すると、飲んだ場所・買った場所を登録できます。'),
      );
      return;
    }
    final stampSession = await SakeStampAwardSession.prepare(context);
    if (!mounted) return;
    final place = await PlacePickerSheet.show(
      context,
      initialPlace: record.drinkingPlace?.displayName ?? record.place,
    );
    if (!mounted || place == null || place.displayName.trim().isEmpty) return;
    final updated = record.copyWith(
      place: place.displayName.trim(),
      drinkingPlace: place,
    );
    await notifier.updateSavedSake(updated);
    if (updated.savedId != null &&
        updated.savedId!.isNotEmpty &&
        updated.syncStatus == SavedSakeSyncStatus.serverSynced) {
      final synced = await notifier.syncSavedSakeToServer(
        updated.savedId!,
        force: true,
      );
      if (synced == null || !mounted) return;
      final result = await context.read<PlaceMapRepository>().savePlace(
        savedId: updated.savedId!,
        place: place,
      );
      if (!mounted) return;
      if (result == null) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('場所を地図へ登録できませんでした。'),
        );
        return;
      }
      await notifier.updateSavedSake(
        updated.copyWith(
          place: result.drinkingPlace.displayName,
          drinkingPlace: result.drinkingPlace,
        ),
      );
      if (mounted) {
        SnackBarUtils.showInfoSnackBar(
          context,
          message: context.sakeText('場所を地図へ登録しました。'),
        );
      }
    }
    if (mounted) await stampSession?.record(context, updated);
  }

  Future<void> _openTimelineShare(Sake sake) async {
    AppAnalytics.instance.event('detail', 'timeline_post');
    if (_isSharingTimeline) return;
    final currentUser = context.read<AuthRepository>().currentUser;
    if (currentUser == null) {
      await GuestLimitDialog.show(
        context,
        title: context.sakeText('共有にはログインが必要です'),
        message: context.sakeText('ログインすると、公開内容を確認してタイムラインへ投稿できます。'),
      );
      return;
    }
    final notifier = _savedSakeNotifier;
    if (notifier == null) return;
    setState(() => _isSharingTimeline = true);
    try {
      var record = _findSavedSake(notifier, sake);
      if (record == null) {
        final savedId = await notifier.addSavedSake(
          sake.copyWith(isPublic: false),
        );
        record = await notifier.syncSavedSakeToServer(savedId, force: true);
      } else if (record.syncStatus != SavedSakeSyncStatus.serverSynced) {
        record = await notifier.syncSavedSakeToServer(
          record.savedId!,
          force: true,
        );
      }
      if (!mounted) return;
      final savedId = record?.savedId;
      if (record == null || savedId == null || savedId.isEmpty) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('共有に必要な保存データを同期できませんでした。'),
        );
        return;
      }
      final draft = await showModalBottomSheet<_TimelineShareDraft>(
        context: context,
        isScrollControlled: true,
        builder: (_) => _TimelineShareSheet(
          sake: record!,
          displayName: record.displayName?.trim().isNotEmpty == true
              ? record.displayName!.trim()
              : record.username?.trim().isNotEmpty == true
              ? record.username!.trim()
              : currentUser.displayName?.trim().isNotEmpty == true
              ? currentUser.displayName!.trim()
              : context.sakeText('ユーザー'),
        ),
      );
      if (draft == null || !mounted) return;
      final success = await notifier.updateTimelineVisibility(
        savedId: savedId,
        isPublic: draft.action != _TimelineShareAction.stop,
        timelineComment: draft.comment,
      );
      if (!mounted) return;
      if (!success) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('タイムラインの公開設定を更新できませんでした。'),
        );
        return;
      }
      unawaited(
        Provider.of<TimelinePageNotifier?>(context, listen: false)?.refresh(),
      );
      SnackBarUtils.showInfoSnackBar(
        context,
        message: draft.action == _TimelineShareAction.stop
            ? context.sakeText('タイムラインでの公開を停止しました。')
            : record.isPublic
            ? context.sakeText('タイムライン投稿を更新しました。')
            : context.sakeText('タイムラインへ投稿しました。'),
      );
    } on SavedSakeMemberLimitReachedException {
      if (mounted) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.l10n.savedSakeLimit(
            SavedSakeNotifier.memberSavedLimit,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSharingTimeline = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPendingAiCandidate =
        _isAiSearchCandidate && (_headerOverview?.sake.sakeId ?? 0) <= 0;
    final overviewSake = _headerOverview?.sake;
    final detailSake = overviewSake ?? _asSake(widget.venueSake);
    final masterName = _headerOverview?.displaySake.name?.trim();
    final displayName = masterName == null || masterName.isEmpty
        ? widget.venueSake.name.trim()
        : masterName;
    final record = _findSavedSake(_savedSakeNotifier, detailSake);
    final profile = _headerOverview?.master.tasteProfile;
    final isProfileEnrichmentPending =
        _headerOverview?.masterEnrichmentPending == true && profile == null;
    final myPage = Provider.of<MyPageState?>(context);
    final preference = menuTastePreference(
      profile: myPage?.tasteProfile,
      preferences: myPage?.preferences,
    );
    final matchPercent = profile == null || preference == null
        ? null
        : calculateSakeTastePreferenceMatchPercent(
            profile: profile,
            preference: preference,
          );
    final community =
        _headerOverview?.community ?? const SakeCommunitySummary();
    final hasScoreSummary =
        !_isFetchingDetails &&
        (matchPercent != null || community.averageRating != null);
    final heroExpandedHeight = hasScoreSummary ? 440.0 : 370.0;
    final headerImagePaths = detailImagePaths(
      personalRecord: record,
      overviewSake: overviewSake,
      fallback: widget.venueSake,
      communityImagePaths: community.images.map((image) => image.imageUrl),
    );
    return AnalyticsScreen(
      name: 'detail',
      child: PrimaryScrollController(
        automaticallyInheritForPlatforms: const <TargetPlatform>{},
        controller: _scrollController,
        child: Scaffold(
          backgroundColor: Colors.white,
          bottomNavigationBar: isPendingAiCandidate
              ? null
              : _MasterRecordCta(
                  sake: detailSake,
                  notifier: _savedSakeNotifier,
                ),
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: FocusManager.instance.primaryFocus?.unfocus,
            child: FutureBuilder<SakeOverview>(
              future: _future,
              builder: (context, snapshot) => Stack(
                children: [
                  RefreshIndicator(
                    onRefresh: _reload,
                    child: CustomScrollView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        SliverAppBar(
                          pinned: true,
                          stretch: true,
                          collapsedHeight: 98,
                          expandedHeight: heroExpandedHeight,
                          backgroundColor: _navy,
                          elevation: 0,
                          iconTheme: const IconThemeData(color: Colors.white),
                          actions: [
                            if (!isPendingAiCandidate) ...[
                              _MasterSaveButton(
                                sake: detailSake,
                                notifier: _savedSakeNotifier,
                              ),
                              _MasterFavoriteButton(
                                sake: detailSake,
                                notifier: _favoriteNotifier,
                              ),
                            ],
                            if (_showCompactHeader)
                              IconButton(
                                tooltip: context.sakeText('飲んだ場所・買った場所を選ぶ'),
                                icon: const Icon(Icons.location_on_outlined),
                                onPressed: _selectHeaderPlace,
                              ),
                          ],
                          flexibleSpace: _CollapsingSakeHero(
                            name: displayName,
                            imagePaths: headerImagePaths,
                            matchPercent: matchPercent,
                            community: community,
                            onImageAction: _handleCommunityImage,
                            isProfileEnrichmentPending:
                                isProfileEnrichmentPending,
                            isFetchingDetails:
                                _isFetchingDetails || _isLensAnalyzing,
                            expandedHeight: heroExpandedHeight,
                          ),
                        ),
                        if (snapshot.hasError)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                              child: Text(_detailErrorMessage(snapshot.error)),
                            ),
                          ),
                        if (widget.offerScanQuestions &&
                            !_detailQuestionsDismissed &&
                            (_isLensAnalyzing ||
                                isProfileEnrichmentPending ||
                                _detailAnswers.drank != null ||
                                _detailQuestionsDone))
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child:
                                  !_detailQuestionsDone &&
                                      (_isLensAnalyzing ||
                                          isProfileEnrichmentPending)
                                  ? ScanRecordQuestions(
                                      placeName: _questionPlace?.displayName,
                                      answers: _detailAnswers,
                                      onChanged: () => setState(() {}),
                                      onChoosePlace: () async {
                                        final place =
                                            await PlacePickerSheet.show(
                                              context,
                                            );
                                        if (mounted && place != null) {
                                          setState(
                                            () => _questionPlace = place,
                                          );
                                        }
                                      },
                                      onDone: () => setState(
                                        () => _detailQuestionsDone = true,
                                      ),
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        if (_detailAnswers.memo.isNotEmpty)
                                          Text(_detailAnswers.memo),
                                        if (_questionPlace != null)
                                          Text(_questionPlace!.displayName),
                                        FilledButton(
                                          onPressed: _openingQuestionRecord
                                              ? null
                                              : () => _confirmQuestionRecord(
                                                  detailSake,
                                                ),
                                          child: Text(
                                            context.sakeText('回答を確認して記録する'),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () => setState(
                                            () => _detailQuestionsDismissed =
                                                true,
                                          ),
                                          child: Text(context.sakeText('あとで')),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        const SliverToBoxAdapter(child: _ShopPriceTitle()),
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: _ShopPriceHeaderDelegate(
                            yahooPrice: (_headerOverview ?? snapshot.data)
                                ?.master
                                .imagePrice,
                            yahooCurrency: (_headerOverview ?? snapshot.data)
                                ?.master
                                .imageCurrency,
                            yahooProductUrl: (_headerOverview ?? snapshot.data)
                                ?.master
                                .imageProductUrl,
                            rakutenOffer: (_headerOverview ?? snapshot.data)
                                ?.master
                                .rakutenOffer,
                            amazonOffer: (_headerOverview ?? snapshot.data)
                                ?.master
                                .amazonOffer,
                            amazonSearchUrl: (_headerOverview ?? snapshot.data)
                                ?.master
                                .amazonSearchUrl,
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 112),
                          sliver: SliverToBoxAdapter(
                            child: _Details(
                              overview: _headerOverview ?? snapshot.data,
                              fallback: widget.venueSake,
                              savedSakeNotifier: _savedSakeNotifier,
                              preferredName: displayName,
                              isCorrectingProduct:
                                  _isCorrectingProduct || _isSharingTimeline,
                              onCorrection: (overview, record) =>
                                  _openSakeActionsMenu(overview, record),
                              onReview: (current) =>
                                  _openReviewEditor(detailSake, current),
                              onReportReview: _reportCommunityReview,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if ((detailSake.sakeId ?? 0) > 0 && !snapshot.hasError)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: _FloatingReviewCta(
                        visible:
                            _showFloatingReview &&
                            MediaQuery.viewInsetsOf(context).bottom == 0,
                        onPressed: () =>
                            _openReviewEditor(detailSake, community.myReview),
                      ),
                    ),
                  if (snapshot.hasError)
                    Positioned(
                      right: 20,
                      bottom: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (snapshot.error
                              is SakeCandidateResolutionException)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: FilledButton.tonalIcon(
                                onPressed: () => Navigator.maybePop(context),
                                icon: const Icon(Icons.arrow_back),
                                label: Text(context.sakeText('候補を選び直す')),
                              ),
                            ),
                          FilledButton.icon(
                            onPressed: _reload,
                            icon: const Icon(Icons.refresh),
                            label: Text(context.sakeText('再試行')),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingReviewCta extends StatelessWidget {
  const _FloatingReviewCta({required this.visible, required this.onPressed});

  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 280);
    return IgnorePointer(
      ignoring: !visible,
      child: ExcludeSemantics(
        excluding: !visible,
        child: AnimatedSlide(
          offset: visible ? Offset.zero : const Offset(0, 0.2),
          duration: duration,
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: duration,
            curve: Curves.easeOut,
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: FilledButton.icon(
                    key: const Key('sake-floating-review-button'),
                    onPressed: visible ? onPressed : null,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      backgroundColor: _navy,
                      foregroundColor: Colors.white,
                      elevation: 6,
                      shadowColor: _navy.withValues(alpha: 0.25),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    icon: const Icon(Icons.star_outline_rounded),
                    label: Text(context.sakeText('このお酒を評価しよう！')),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CollapsingSakeHero extends StatefulWidget {
  const _CollapsingSakeHero({
    required this.name,
    required this.imagePaths,
    required this.matchPercent,
    required this.community,
    required this.onImageAction,
    required this.isProfileEnrichmentPending,
    required this.isFetchingDetails,
    required this.expandedHeight,
  });

  final String? name;
  final List<String> imagePaths;
  final int? matchPercent;
  final SakeCommunitySummary community;
  final ValueChanged<SakeCommunityImage> onImageAction;
  final bool isProfileEnrichmentPending;
  final bool isFetchingDetails;
  final double expandedHeight;

  @override
  State<_CollapsingSakeHero> createState() => _CollapsingSakeHeroState();
}

class _CollapsingSakeHeroState extends State<_CollapsingSakeHero> {
  late final PageController _pageController;
  var _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final topInset = MediaQuery.paddingOf(context).top;
      final collapsedHeight = topInset + 98;
      final expandedHeight = topInset + widget.expandedHeight;
      final expandedProgress =
          ((constraints.maxHeight - collapsedHeight) /
                  (expandedHeight - collapsedHeight))
              .clamp(0.0, 1.0);
      final collapsedProgress = 1 - expandedProgress;
      final imageWidth = lerpDouble(
        MediaQuery.sizeOf(context).width - 44,
        40,
        collapsedProgress,
      )!;
      final imageHeight = lerpDouble(240, 40, collapsedProgress)!;
      final imageLeft = lerpDouble(20, 64, collapsedProgress)!;
      final hasScoreSummary =
          !widget.isFetchingDetails &&
          (widget.matchPercent != null ||
              widget.community.averageRating != null);
      // Leave room for both three-line scores above the photo, even at 320dp.
      final imageTop = lerpDouble(
        topInset +
            kToolbarHeight +
            (hasScoreSummary
                ? 114
                : widget.isProfileEnrichmentPending || widget.isFetchingDetails
                ? 58
                : 18),
        topInset + 8,
        collapsedProgress,
      )!;
      return Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: _navy),
          Positioned(
            left: imageLeft,
            top: imageTop,
            width: imageWidth,
            height: imageHeight,
            child: ClipRRect(
              key: const Key('sake-hero-image'),
              borderRadius: BorderRadius.circular(
                lerpDouble(16, 9, collapsedProgress)!,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (widget.imagePaths.isEmpty)
                    const _DetailSakeImage()
                  else
                    PageView.builder(
                      controller: _pageController,
                      itemCount: widget.imagePaths.length,
                      onPageChanged: (index) =>
                          setState(() => _currentPage = index),
                      itemBuilder: (context, index) =>
                          _DetailSakeImage(path: widget.imagePaths[index]),
                    ),
                  if (widget.imagePaths.length > 1)
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: Opacity(
                        opacity: expandedProgress,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '${_currentPage + 1}/${widget.imagePaths.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (expandedProgress > .5 && widget.imagePaths.isNotEmpty)
                    Builder(
                      builder: (context) {
                        final currentPath =
                            widget.imagePaths[_currentPage.clamp(
                              0,
                              widget.imagePaths.length - 1,
                            )];
                        SakeCommunityImage? image;
                        for (final candidate in widget.community.images) {
                          if (candidate.imageUrl == currentPath) {
                            image = candidate;
                            break;
                          }
                        }
                        if (image == null) return const SizedBox.shrink();
                        final selectedImage = image;
                        return Positioned(
                          right: 8,
                          top: 8,
                          child: Material(
                            color: Colors.black54,
                            shape: const CircleBorder(),
                            child: IconButton(
                              tooltip: selectedImage.isOwner
                                  ? context.sakeText('画像を削除')
                                  : context.sakeText('画像を報告'),
                              onPressed: () =>
                                  widget.onImageAction(selectedImage),
                              icon: Icon(
                                selectedImage.isOwner
                                    ? Icons.delete_outline
                                    : Icons.flag_outlined,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 56,
            right: 56,
            top: topInset + 18,
            child: Opacity(
              opacity: expandedProgress,
              child: Text(
                context.sakeText('日本酒詳細'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          if (widget.isFetchingDetails)
            Positioned(
              left: 20,
              right: 20,
              top: topInset + 50,
              child: Opacity(
                opacity: expandedProgress,
                child: _ProfileAnalysisProgress(
                  label: context.sakeText('詳細情報を取得中'),
                ),
              ),
            ),
          if (!widget.isFetchingDetails &&
              (widget.matchPercent != null ||
                  widget.community.averageRating != null))
            Positioned(
              left: 20,
              right: 20,
              top: topInset + 50,
              child: Opacity(
                opacity: expandedProgress,
                child: _SakeScoreSummary(
                  key: const Key('sake-score-summary'),
                  matchPercent: widget.matchPercent,
                  averageRating: widget.community.averageRating,
                  reviewCount: widget.community.reviewCount,
                ),
              ),
            ),
          if (!widget.isFetchingDetails && widget.isProfileEnrichmentPending)
            Positioned(
              left: 20,
              right: 20,
              top: topInset + 50,
              child: Opacity(
                opacity: expandedProgress,
                child: _ProfileAnalysisProgress(
                  label: context.sakeText('味わいプロフィールを解析中'),
                ),
              ),
            ),
          Positioned(
            left: 120,
            right: 156,
            top: topInset + 15,
            child: collapsedProgress > .5
                ? widget.matchPercent == null || widget.isFetchingDetails
                      ? const SizedBox.shrink()
                      : Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFA13C), Color(0xFFE95C9A)],
                            ),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '${widget.matchPercent}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        )
                : const SizedBox.shrink(),
          ),
          Positioned(
            left: 20,
            right: 20,
            top: topInset + 62,
            child: collapsedProgress > .5
                ? KeyedSubtree(
                    key: const Key('compact-sake-header'),
                    child: _CopyableSakeName(
                      widget.name?.trim().isNotEmpty == true
                          ? widget.name!
                          : context.sakeText('日本酒詳細'),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      );
    },
  );
}

class _Details extends StatelessWidget {
  const _Details({
    required this.overview,
    required this.fallback,
    required this.savedSakeNotifier,
    this.preferredName,
    required this.isCorrectingProduct,
    required this.onCorrection,
    required this.onReview,
    required this.onReportReview,
  });
  final SakeOverview? overview;
  final VenueSake fallback;
  final SavedSakeNotifier? savedSakeNotifier;
  final String? preferredName;
  final bool isCorrectingProduct;
  final void Function(SakeOverview overview, Sake? personalRecord) onCorrection;
  final ValueChanged<SakeCommunityReview?> onReview;
  final ValueChanged<int> onReportReview;

  @override
  Widget build(BuildContext context) {
    final sake = overview?.displaySake;
    final detailSake = sake ?? _asSake(fallback);
    final personalRecord = _findSavedSake(savedSakeNotifier, detailSake);
    final master = overview?.displayMaster ?? const SakeMasterDetails();
    final profile = master.tasteProfile;
    final myPage = Provider.of<MyPageState?>(context);
    final preference = menuTastePreference(
      profile: myPage?.tasteProfile,
      preferences: myPage?.preferences,
    );
    final isLoggedIn = Provider.of<AuthState?>(context)?.user != null;
    final category =
        master.category ??
        master.specialDesignation ??
        sake?.type ??
        fallback.type;
    final sakeMeterValue =
        master.sakeMeterValue ??
        sake?.sakeMeterValue ??
        personalRecord?.sakeMeterValue;
    final specs = <String, String>{
      if (master.riceVariety != null)
        '原料米': [
          master.riceVariety!,
          if (master.riceOrigin != null) master.riceOrigin!,
        ].join(' / '),
      if (master.polishingRatio != null)
        '精米歩合': '${_number(master.polishingRatio!)}%',
      if (master.alcoholPercentage != null)
        'アルコール度数': '${_number(master.alcoholPercentage!)}%',
      if (sakeMeterValue != null)
        '日本酒度':
            '${sakeMeterValue > 0 ? '+' : ''}${_number(sakeMeterValue.toDouble())}',
      if (master.acidity != null) '酸度': _number(master.acidity!),
      if (master.aminoAcid != null) 'アミノ酸度': _number(master.aminoAcid!),
      if (master.pasteurizationType != null) '火入れ': master.pasteurizationType!,
      if (master.availabilityType != null) '流通区分': master.availabilityType!,
      if (master.releaseSeason != null) '販売時期': master.releaseSeason!,
    };
    final tasteAxes = profile == null
        ? const <SakeTasteAxis>[]
        : <SakeTasteAxis>[
            SakeTasteAxis(context.sakeText('フルーティ'), profile.fruity),
            SakeTasteAxis(context.sakeText('甘み'), profile.sweetness),
            SakeTasteAxis(context.sakeText('酸味'), profile.acidity),
            SakeTasteAxis(
              context.sakeText('コク'),
              profile.body ?? profile.umami,
            ),
            SakeTasteAxis(context.sakeText('キレ'), profile.kire),
            SakeTasteAxis(context.sakeText('辛さ'), profile.dryness),
          ];
    final preferenceAxes = profile == null || preference == null
        ? null
        : <SakeTasteAxis>[
            SakeTasteAxis(context.sakeText('フルーティ'), preference.fruity),
            SakeTasteAxis(context.sakeText('甘み'), preference.sweetness),
            SakeTasteAxis(context.sakeText('酸味'), preference.acidity),
            SakeTasteAxis(context.sakeText('コク'), preference.umami),
            SakeTasteAxis(context.sakeText('キレ'), preference.kire),
            SakeTasteAxis(context.sakeText('辛さ'), preference.spiciness),
          ];
    final pairings = _pairingsFor(
      profile: profile,
      styles: master.styles.map((style) => style.name),
    );
    final breweryName =
        overview?.localizedSake?.brewery ??
        overview?.brewery.name ??
        sake?.brewery ??
        fallback.brewery;
    final description = sake?.description;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Section(
              topPadding: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (category != null) ...[
                    _Tags(values: [category], accent: true),
                  ],
                  if (category != null) const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _CopyableSakeName(
                          preferredName ?? sake?.name ?? fallback.name,
                          style: const TextStyle(
                            color: _navy,
                            fontSize: 26,
                            height: 1.3,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (overview != null && (detailSake.sakeId ?? 0) > 0) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          key: const Key('sake-product-correction-menu'),
                          tooltip: context.sakeText('お酒の情報を修正'),
                          onPressed: isCorrectingProduct
                              ? null
                              : () => onCorrection(overview!, personalRecord),
                          icon: isCorrectingProduct
                              ? const SizedBox.square(
                                  dimension: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.more_horiz, color: _navy),
                        ),
                      ],
                    ],
                  ),
                  if (breweryName != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      breweryName,
                      style: const TextStyle(color: Color(0xFF647184)),
                    ),
                  ],
                  if (master.styles.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _Tags(
                      values: master.styles.map((style) => style.name).toList(),
                    ),
                  ],
                ],
              ),
            ),
            if (personalRecord != null)
              _Section(
                showObi: true,
                child: _PersonalRecordSection(
                  sake: detailSake,
                  notifier: savedSakeNotifier,
                ),
              ),
            if (!(overview?.isProvisional ?? false) &&
                preferenceAxes == null &&
                !isLoggedIn)
              _Section(
                title: context.sakeText('あなたの好みマッチ度'),
                child: const _LoginRecommendationPrompt(),
              ),
            if (overview != null && detailSake.sakeId != null)
              _Section(
                child: _NearbyVenueButton(
                  sake: detailSake,
                  displayName: preferredName ?? sake?.name ?? fallback.name,
                ),
              ),
            if (tasteAxes.isNotEmpty ||
                master.tasteTags.isNotEmpty ||
                master.aromaTags.isNotEmpty)
              _Section(
                title: context.sakeText('味わいプロフィール'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (profile != null) ...[
                      _Tags(
                        values: [
                          switch (profile.sourceType) {
                            'ai' || 'ai_estimated' => 'AI推定',
                            'official' => '公式情報',
                            _ => '参考情報',
                          },
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (tasteAxes.isNotEmpty)
                      Center(
                        child: SakeTasteRadarChart(
                          axes: tasteAxes,
                          preferenceAxes: preferenceAxes,
                        ),
                      ),
                    if (preferenceAxes != null) ...[
                      const SizedBox(height: 14),
                      const SakeTasteChartLegend(),
                    ],
                    _Tags(
                      values: {
                        ...master.tasteTags,
                        ...master.aromaTags,
                      }.toList(),
                    ),
                  ],
                ),
              ),
            if (overview?.translationPending == true)
              _Section(
                child: _ProfileAnalysisProgress(
                  label: context.sakeText('商品情報を英語に翻訳中'),
                ),
              ),
            if (overview?.translationStatus == 'unavailable')
              _Section(
                child: Text(
                  context.sakeText('英語の翻訳を取得できませんでした。再読み込みしてお試しください。'),
                ),
              ),
            if ((overview?.translationPending != true ||
                    (Localizations.localeOf(context).languageCode == 'en' &&
                        overview?.localizedSake?.description == description &&
                        RegExp(r'[A-Za-z]').hasMatch(description ?? '') &&
                        !RegExp(
                          r'[\u3040-\u30ff\u3400-\u9fff]',
                        ).hasMatch(description ?? ''))) &&
                description != null &&
                description.trim().isNotEmpty)
              _Section(
                title: context.sakeText('このお酒について'),
                child: Text(
                  description,
                  style: const TextStyle(
                    height: 1.75,
                    color: Color(0xFF404A56),
                  ),
                ),
              ),
            if (overview != null &&
                ((overview!.brand.id ?? 0) > 0 ||
                    overview!.relatedProducts.isNotEmpty))
              SameBrandSakeSection(
                key: ValueKey('same-brand:${detailSake.sakeId}'),
                overview: overview!,
                onOpen: (product) => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SakeMasterDetailPage(
                      recordRecentView: true,
                      venueSake: VenueSake(
                        sakeId: product.sakeId,
                        name: product.name ?? '',
                        brewery: product.brewery,
                        type: product.type,
                        primaryImageUrl: product.primaryImageUrl,
                        thumbnailImageUrl: product.thumbnailImageUrl,
                        recordCount: 0,
                      ),
                    ),
                  ),
                ),
              ),
            PrefectureStampLink(
              prefectureCode: int.tryParse(
                overview?.brewery.prefectureCode ??
                    overview?.sake.prefectureCode ??
                    '',
              ),
            ),
            if ((detailSake.sakeId ?? 0) > 0)
              _Section(
                title: context.sakeText('みんなの評価'),
                child: _CommunityReviewsSection(
                  community:
                      overview?.community ?? const SakeCommunitySummary(),
                  onReview: onReview,
                  onReportReview: onReportReview,
                ),
              ),
            if (pairings.isNotEmpty)
              _Section(
                title: context.sakeText('この食事に合うかも！'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.sakeText('味わいプロフィールから選んだ、今日のひと皿です。'),
                      style: const TextStyle(
                        color: Color(0xFF647184),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final pairing in pairings)
                      _PairingRow(pairing: pairing),
                  ],
                ),
              ),
            if (specs.isNotEmpty)
              _Section(
                title: context.sakeText('基本スペック'),
                child: Column(
                  children: [
                    for (final item in specs.entries)
                      _DetailRow(label: item.key, value: item.value),
                  ],
                ),
              ),
            if (master.recommendedTemperatures.isNotEmpty)
              _Section(
                title: context.sakeText('おすすめの温度'),
                child: _Tags(
                  values: master.recommendedTemperatures,
                  accent: true,
                ),
              ),
            if (master.variants.isNotEmpty)
              _Section(
                title: context.sakeText('容量と参考価格'),
                child: Column(
                  children: [
                    for (final variant in master.variants)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.local_drink_outlined,
                              color: _orange,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                variant.volumeMl == null
                                    ? context.sakeText('容量未登録')
                                    : '${variant.volumeMl} ml',
                              ),
                            ),
                            Flexible(
                              child: Text(
                                _price(variant, context),
                                style: const TextStyle(
                                  color: _navy,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Text(
                      context.sakeText('価格は登録時点の参考情報です。'),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF647184),
                      ),
                    ),
                  ],
                ),
              ),
            if (breweryName != null || overview?.brand.name != null)
              _Section(
                title: context.sakeText('銘柄・蔵元'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (overview?.brand.name != null)
                      Text(
                        overview!.brand.name!,
                        style: const TextStyle(
                          color: _navy,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    if (breweryName != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(breweryName),
                      ),
                    if (overview?.brewery.officialUrl != null)
                      _WebLink(
                        url: overview!.brewery.officialUrl!,
                        label: context.sakeText('蔵元の公式サイト'),
                      ),
                  ],
                ),
              ),
            if (master.officialUrl != null || master.sourceUrl != null)
              _WebLink(
                url: master.officialUrl ?? master.sourceUrl!,
                label: context.sakeText('商品情報の出典を見る'),
                compact: true,
              ),
            if (master.verifiedAt != null)
              Text(
                context.l10n.sakeDetailVerifiedDate(
                  DateFormat.yMMMd(
                    Localizations.localeOf(context).toLanguageTag(),
                  ).format(master.verifiedAt!),
                ),
                style: const TextStyle(color: Color(0xFF616161), fontSize: 12),
              ),
            if (master.imageSource == 'yahoo_shopping') ...[
              if (master.imageProductUrl != null)
                _WebLink(
                  url: master.imageProductUrl!,
                  label: context.sakeText('画像の商品をYahoo!ショッピングで見る'),
                  compact: true,
                ),
              _WebLink(
                url: 'https://developer.yahoo.co.jp/sitemap/',
                label: context.sakeText('Webサービス by Yahoo! JAPAN'),
                compact: true,
              ),
            ],
            if (master.rakutenOffer != null)
              const _WebLink(
                url: 'https://developers.rakuten.com/',
                label: 'Supported by Rakuten Developers',
                compact: true,
              ),
            if (master.amazonOffer != null || master.amazonSearchUrl != null)
              Text(
                context.sakeText(
                  'Amazonのアソシエイトとして、SAKE MIKKEは適格販売により収入を得ています。',
                ),
                style: const TextStyle(color: Color(0xFF616161), fontSize: 11),
              ),
          ],
        ),
      ),
    );
  }
}

class _NearbyVenueButton extends StatelessWidget {
  const _NearbyVenueButton({required this.sake, required this.displayName});

  final Sake sake;
  final String displayName;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: _navy,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(56),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    icon: const Icon(Icons.location_on, size: 22),
    label: Text(
      context.sakeText('近くで飲める場所を探す'),
      style: const TextStyle(fontWeight: FontWeight.w800),
    ),
    onPressed: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SakeMapPage.wrapped(
          showBackButton: true,
          initialSake: SakeMapSearchResult(
            sakeId: sake.sakeId,
            name: displayName,
            brewery: sake.brewery,
            type: sake.type,
            primaryImageUrl: sake.primaryImageUrl,
            thumbnailImageUrl: sake.thumbnailImageUrl,
            isMaster: true,
          ),
        ),
      ),
    ),
  );
}

class _MasterSaveButton extends StatelessWidget {
  const _MasterSaveButton({required this.sake, required this.notifier});
  final Sake sake;
  final SavedSakeNotifier? notifier;

  @override
  Widget build(BuildContext context) {
    final savedNotifier = notifier;
    if (savedNotifier == null) return const SizedBox.shrink();
    final isSaved = _isSaved(savedNotifier, sake);
    return IconButton(
      tooltip: isSaved ? context.l10n.removeSavedSake : context.l10n.saveSake,
      icon: Icon(
        isSaved ? Icons.bookmark : Icons.bookmark_outline,
        color: isSaved ? Colors.amberAccent : Colors.white,
      ),
      onPressed: () async {
        if (!isSaved && savedNotifier.hasReachedGuestLimit) {
          await GuestLimitDialog.showSavedSakeLimit(
            context,
            maxCount: SavedSakeNotifier.guestSavedLimit,
          );
          return;
        }
        if (!isSaved && savedNotifier.hasReachedMemberLimit) {
          SnackBarUtils.showWarningSnackBar(
            context,
            message: context.l10n.savedSakeLimit(
              SavedSakeNotifier.memberSavedLimit,
            ),
          );
          return;
        }
        try {
          final changed = await savedNotifier.toggleSavedSake(sake);
          if (!context.mounted) {
            return;
          }
          if (!changed) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.sakeText('保存状態を変更できませんでした。もう一度お試しください。')),
              ),
            );
            return;
          }
          if (!isSaved && context.mounted) {
            SnackBarUtils.showInfoSnackBar(
              context,
              message: context.l10n.savedToMyPage,
            );
          }
        } on SavedSakeGuestLimitReachedException {
          if (!context.mounted) return;
          await GuestLimitDialog.showSavedSakeLimit(
            context,
            maxCount: SavedSakeNotifier.guestSavedLimit,
          );
        } on SavedSakeMemberLimitReachedException {
          if (!context.mounted) return;
          SnackBarUtils.showWarningSnackBar(
            context,
            message: context.l10n.savedSakeLimit(
              SavedSakeNotifier.memberSavedLimit,
            ),
          );
        }
      },
    );
  }
}

class _MasterFavoriteButton extends StatelessWidget {
  const _MasterFavoriteButton({required this.sake, required this.notifier});
  final Sake sake;
  final FavoriteNotifier? notifier;

  @override
  Widget build(BuildContext context) {
    final favoriteNotifier = notifier;
    if (favoriteNotifier == null) return const SizedBox.shrink();
    final isFavorite = favoriteNotifier.isFavorite(
      sake.name ?? '名称不明',
      sake.type,
    );
    return IconButton(
      tooltip: context.l10n.favoriteSake,
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? Colors.redAccent : Colors.white,
      ),
      onPressed: () async {
        if (!isFavorite && favoriteNotifier.hasReachedGuestLimit) {
          await GuestLimitDialog.showFavoriteLimit(
            context,
            maxCount: FavoriteNotifier.guestFavoriteLimit,
          );
          return;
        }
        try {
          await favoriteNotifier.addOrRemoveFavorite(
            FavoriteSake(
              name: sake.name ?? '',
              type: sake.type,
              sakeId: sake.sakeId,
            ),
          );
        } on FavoriteGuestLimitReachedException {
          if (!context.mounted) return;
          await GuestLimitDialog.showFavoriteLimit(
            context,
            maxCount: FavoriteNotifier.guestFavoriteLimit,
          );
        }
      },
    );
  }
}

Sake _asSake(VenueSake venueSake) => Sake(
  sakeId: venueSake.sakeId,
  name: venueSake.name,
  brewery: venueSake.brewery,
  type: venueSake.type,
  primaryImageUrl: venueSake.primaryImageUrl,
  thumbnailImageUrl: venueSake.thumbnailImageUrl,
);

enum _TimelineShareAction { publish, stop }

class _TimelineShareDraft {
  const _TimelineShareDraft({required this.action, required this.comment});

  final _TimelineShareAction action;
  final String comment;
}

class _TimelineShareSheet extends StatefulWidget {
  const _TimelineShareSheet({required this.sake, required this.displayName});

  final Sake sake;
  final String displayName;

  @override
  State<_TimelineShareSheet> createState() => _TimelineShareSheetState();
}

class _TimelineShareSheetState extends State<_TimelineShareSheet> {
  late final TextEditingController _commentController;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController(
      text: widget.sake.timelineComment ?? '',
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = (widget.sake.imagePaths ?? const <String>[])
        .where((path) => path.trim().isNotEmpty)
        .firstOrNull;
    final previewPath = imagePath ?? widget.sake.primaryImageUrl;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.9,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.sake.isPublic ? 'タイムライン投稿を編集' : '公開内容を確認',
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F8FA),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TimelineSharePreview(path: previewPath),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.sake.name ?? '名前未設定',
                              style: const TextStyle(
                                color: _navy,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (widget.sake.type?.trim().isNotEmpty == true)
                              Text(
                                widget.sake.type!,
                                style: const TextStyle(
                                  color: Color(0xFF647184),
                                  fontSize: 12,
                                ),
                              ),
                            const SizedBox(height: 6),
                            Text(
                              context.l10n.sakeDetailPublicName(
                                widget.displayName,
                              ),
                              style: const TextStyle(
                                color: Color(0xFF647184),
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              context.sakeText('正面画像を公開します'),
                              style: const TextStyle(
                                color: Color(0xFF647184),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const Key('timeline-share-comment'),
                  controller: _commentController,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  maxLength: 500,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: context.sakeText('公開コメント（任意）'),
                    hintText: context.sakeText('みんなに伝えたいことを書く'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                Text(
                  context.sakeText(
                    '感想メモ、個人タグ、飲んだ／買った場所、裏ラベル画像は公開されません。\n「このお酒を評価」は別の公開機能です。',
                  ),
                  style: const TextStyle(
                    color: Color(0xFF647184),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: const Key('timeline-share-confirm'),
                  onPressed: () => Navigator.pop(
                    context,
                    _TimelineShareDraft(
                      action: _TimelineShareAction.publish,
                      comment: _commentController.text.trim(),
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: _orange,
                  ),
                  icon: const Icon(Icons.ios_share),
                  label: Text(
                    context.sakeText(
                      widget.sake.isPublic ? '投稿を更新' : 'タイムラインへ投稿',
                    ),
                  ),
                ),
                if (widget.sake.isPublic) ...[
                  const SizedBox(height: 8),
                  OutlinedButton(
                    key: const Key('timeline-share-stop'),
                    onPressed: () => Navigator.pop(
                      context,
                      _TimelineShareDraft(
                        action: _TimelineShareAction.stop,
                        comment: _commentController.text.trim(),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      foregroundColor: const Color(0xFFB42318),
                    ),
                    child: Text(context.sakeText('公開を停止')),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimelineSharePreview extends StatelessWidget {
  const _TimelineSharePreview({required this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final value = path?.trim();
    if (value == null || value.isEmpty) {
      return const SizedBox.square(
        dimension: 72,
        child: DecoratedBox(
          decoration: BoxDecoration(color: Color(0xFFE7EBEF)),
          child: Icon(Icons.local_bar_outlined, color: Color(0xFF647184)),
        ),
      );
    }
    final image = value.startsWith('http://') || value.startsWith('https://')
        ? Image.network(value, fit: BoxFit.cover)
        : Image.file(File(value), fit: BoxFit.cover);
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox.square(dimension: 72, child: image),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}

class _MasterRecordCta extends StatelessWidget {
  const _MasterRecordCta({required this.sake, required this.notifier});
  final Sake sake;
  final SavedSakeNotifier? notifier;

  @override
  Widget build(BuildContext context) {
    final savedNotifier = notifier;
    if (savedNotifier == null || _isSaved(savedNotifier, sake)) {
      return const SizedBox.shrink();
    }
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: FilledButton.icon(
        onPressed: () => _addSakeRecord(context, savedNotifier, sake),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: const Color(0xFFFFC107),
          foregroundColor: _navy,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
        icon: const Icon(Icons.bookmark_add_outlined),
        label: Text(context.sakeText('このお酒を保存する')),
      ),
    );
  }
}

bool _isSaved(SavedSakeNotifier notifier, Sake sake) => notifier.savedSakes.any(
  (candidate) => candidate.isBookmarked && _isSameSakeIdentity(candidate, sake),
);

bool _isSameSakeIdentity(Sake candidate, Sake sake) {
  if (sake.sakeId != null && candidate.sakeId == sake.sakeId) return true;
  final candidateName = _normalizedSakeName(candidate.name);
  final sakeName = _normalizedSakeName(sake.name);
  if (candidateName.isEmpty || candidateName != sakeName) return false;
  final candidateType = candidate.type?.trim();
  final sakeType = sake.type?.trim();
  return candidateType == null ||
      candidateType.isEmpty ||
      sakeType == null ||
      sakeType.isEmpty ||
      candidateType == sakeType;
}

String _normalizedSakeName(String? name) =>
    (name ?? '').replaceAll(RegExp(r'\s+'), '');

Future<void> _addSakeRecord(
  BuildContext context,
  SavedSakeNotifier notifier,
  Sake sake,
) async {
  if (notifier.hasReachedGuestLimit) {
    await GuestLimitDialog.showSavedSakeLimit(
      context,
      maxCount: SavedSakeNotifier.guestSavedLimit,
    );
    return;
  }
  if (notifier.hasReachedMemberLimit) {
    SnackBarUtils.showWarningSnackBar(
      context,
      message: context.l10n.savedSakeLimit(SavedSakeNotifier.memberSavedLimit),
    );
    return;
  }
  try {
    final changed = await notifier.toggleSavedSake(sake);
    if (!changed) {
      if (context.mounted) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('保存状態を変更できませんでした。もう一度お試しください。'),
        );
      }
      return;
    }
    if (!context.mounted) return;
    SnackBarUtils.showInfoSnackBar(
      context,
      message: context.l10n.savedToMyPage,
    );
  } on SavedSakeGuestLimitReachedException {
    if (!context.mounted) return;
    await GuestLimitDialog.showSavedSakeLimit(
      context,
      maxCount: SavedSakeNotifier.guestSavedLimit,
    );
  } on SavedSakeMemberLimitReachedException {
    if (!context.mounted) return;
    SnackBarUtils.showWarningSnackBar(
      context,
      message: context.l10n.savedSakeLimit(SavedSakeNotifier.memberSavedLimit),
    );
  }
}

class _PersonalRecordSection extends StatelessWidget {
  const _PersonalRecordSection({required this.sake, required this.notifier});
  final Sake sake;
  final SavedSakeNotifier? notifier;

  @override
  Widget build(BuildContext context) {
    final savedNotifier = notifier;
    if (savedNotifier == null) return const SizedBox.shrink();
    final saved = _findSavedSake(savedNotifier, sake);
    if (saved == null) return const SizedBox.shrink();
    final Sake record = saved;

    final location = record.drinkingPlace?.displayName ?? record.place;
    final photoCount = (record.imagePaths ?? const <String>[]).length;
    final hasImpression = record.impression?.trim().isNotEmpty == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _SectionHeading(title: context.sakeText('あなたの記録'))),
            TextButton.icon(
              onPressed: () => showSakeRecordEditorSheet(
                context,
                notifier: savedNotifier,
                sake: record,
              ),
              icon: const Icon(Icons.edit_outlined, size: 17),
              label: Text(context.sakeText('編集')),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Material(
          color: const Color(0xFFF8FAFD),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => showSakeRecordEditorSheet(
              context,
              notifier: savedNotifier,
              sake: record,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.auto_stories_outlined, color: _navy),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          location?.trim().isNotEmpty == true
                              ? location!
                              : context.sakeText('飲んだ場所・買った場所は未記録'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.l10n.sakeDetailPhotoSummary(
                            photoCount,
                            hasImpression
                                ? context.l10n.sakeDetailNotesAdded
                                : context.l10n.sakeDetailNoNotes,
                          ),
                          style: const TextStyle(
                            color: Color(0xFF647184),
                            fontSize: 12,
                          ),
                        ),
                        if (hasImpression) ...[
                          const SizedBox(height: 5),
                          Text(
                            record.impression!.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF46566A),
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Color(0xFF647184)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Future<bool> showSakeRecordEditorSheet(
  BuildContext context, {
  required SavedSakeNotifier notifier,
  required Sake sake,
  String? draftMemo,
  DrinkingPlace? draftPlace,
}) async {
  final reviewOwner = ReviewRequestCoordinator.instance.owner;
  final stampSession = await SakeStampAwardSession.prepare(context);
  if (!context.mounted) return false;
  if (sake.syncStatus == SavedSakeSyncStatus.serverSynced &&
      (sake.imagePaths ?? const <String>[]).any(
        (path) => !path.startsWith('https://') && !path.startsWith('http://'),
      )) {
    await notifier.refreshFromServer();
  }
  if (!context.mounted) return false;
  final current =
      notifier.savedSakes
          .where((record) => record.savedId == sake.savedId)
          .firstOrNull ??
      sake;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (sheetContext) => AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(sheetContext).unfocus(),
        child: DraggableScrollableSheet(
          initialChildSize: .86,
          minChildSize: .55,
          maxChildSize: .96,
          expand: false,
          builder: (context, scrollController) => SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD3DAE4),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.sakeText('あなたの記録を編集'),
                          style: const TextStyle(
                            color: _navy,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: context.sakeText('閉じる'),
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                    child: _InlineRecordEditor(
                      notifier: notifier,
                      sake: current,
                      draftMemo: draftMemo,
                      draftPlace: draftPlace,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  if (saved == true && context.mounted) {
    SnackBarUtils.showInfoSnackBar(
      context,
      message: context.sakeText('記録を保存しました。'),
    );
    final updated = notifier.savedSakes
        .where((record) => record.savedId == sake.savedId)
        .firstOrNull;
    if (updated != null) await stampSession?.record(context, updated);
    if (context.mounted && sake.savedId?.isNotEmpty == true) {
      unawaited(
        ReviewRequestCoordinator.instance.afterSuccessfulRecord(
          context,
          recordKey: 'record:${sake.savedId}',
          owner: reviewOwner,
        ),
      );
    }
  }
  return saved == true;
}

Sake? _findSavedSake(SavedSakeNotifier? notifier, Sake sake) {
  if (notifier == null) return null;
  for (final candidate in notifier.savedSakes) {
    if (_isSameSakeIdentity(candidate, sake)) return candidate;
  }
  return null;
}

/// 保存したボトル・思い出写真を優先し、1枚もない場合だけ商品画像を使う。
List<String> detailImagePaths({
  required Sake? personalRecord,
  required Sake? overviewSake,
  required VenueSake fallback,
  Iterable<String> communityImagePaths = const <String>[],
}) {
  final paths = <String>[];
  void add(String? value) {
    final path = value?.trim();
    if (path == null || path.isEmpty || paths.contains(path)) return;
    paths.add(path);
  }

  for (final path in personalRecord?.imagePaths ?? const <String>[]) {
    add(path);
  }
  if (paths.isEmpty) {
    final overviewImage = overviewSake?.primaryImageUrl;
    final fallbackImage = fallback.primaryImageUrl;
    if (!isSakePlaceholderImagePath(overviewImage)) add(overviewImage);
    if (paths.isEmpty && !isSakePlaceholderImagePath(fallbackImage)) {
      add(fallbackImage);
    }
  }
  for (final path in communityImagePaths) {
    add(path);
  }
  if (paths.isEmpty) {
    add(overviewSake?.primaryImageUrl);
    if (paths.isEmpty) add(fallback.primaryImageUrl);
  }
  return paths;
}

/// 味わいプロフィールの近さを、表示用の30〜100%に換算する。
int calculateSakeTastePreferenceMatchPercent({
  required SakeTasteProfileDetails profile,
  required TastePreferenceProfile preference,
}) => calculateSharedSakeTasteMatchPercent(
  profile: profile,
  preference: preference,
);

/// 味わいプロフィールの近さを、表示用の30〜100%に換算する。
///
/// 線形換算では各軸が少し近いだけで90%台に集中するため、
/// わずかな差もマッチ度に反映するカーブを適用する。
int calculateTastePreferenceMatchPercent({
  required List<double> sakeValues,
  required List<double> preferenceValues,
}) => calculateSharedTasteMatchPercent(
  sakeValues: sakeValues,
  preferenceValues: preferenceValues,
);

class _SakeScoreSummary extends StatelessWidget {
  const _SakeScoreSummary({
    super.key,
    required this.matchPercent,
    required this.averageRating,
    required this.reviewCount,
  });

  final int? matchPercent;
  final double? averageRating;
  final int reviewCount;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (matchPercent != null)
        Expanded(
          child: SakePreferenceMatchSection(
            percent: matchPercent!,
            fullWidth: averageRating == null,
          ),
        ),
      if (matchPercent != null && averageRating != null)
        const SizedBox(width: 8),
      if (averageRating != null)
        Expanded(
          child: Semantics(
            label: context.l10n.sakeDetailRatingSummary(
              averageRating!.toStringAsFixed(1),
              reviewCount,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    context.sakeText('みんなの評価'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    key: const Key('sake-community-rating-line'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFC247),
                        size: 22,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        averageRating!.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    context.l10n.sakeDetailReviewCount(reviewCount),
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

class _ProfileAnalysisProgress extends StatelessWidget {
  const _ProfileAnalysisProgress({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const LinearProgressIndicator(
            minHeight: 5,
            color: Color(0xFFFFB347),
            backgroundColor: Color(0x336D8CB0),
            borderRadius: BorderRadius.all(Radius.circular(99)),
          ),
        ],
      ),
    ),
  );
}

class _LoginRecommendationPrompt extends StatelessWidget {
  const _LoginRecommendationPrompt();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF7ED),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFFFD8B0)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.auto_awesome_outlined, color: _orange),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.sakeText('ログインすると、あなたにおすすめかどうかが分かります！'),
                style: const TextStyle(
                  color: _navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.sakeText('好みの傾向とこのお酒を比べて、ぴったり度を表示します。'),
                style: const TextStyle(
                  color: Color(0xFF647184),
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(width: 3, height: 18, color: _orange),
      const SizedBox(width: 10),
      Text(
        title,
        style: const TextStyle(
          color: _navy,
          fontWeight: FontWeight.w800,
          fontSize: 18,
        ),
      ),
    ],
  );
}

class _InlineRecordEditor extends StatefulWidget {
  const _InlineRecordEditor({
    required this.notifier,
    required this.sake,
    this.draftMemo,
    this.draftPlace,
  });
  final String? draftMemo;
  final DrinkingPlace? draftPlace;
  final SavedSakeNotifier notifier;
  final Sake sake;

  @override
  State<_InlineRecordEditor> createState() => _InlineRecordEditorState();
}

class _InlineRecordEditorState extends State<_InlineRecordEditor> {
  late final TextEditingController _impressionController;
  late final TextEditingController _placeController;
  late Set<String> _tags;
  DrinkingPlace? _selectedPlace;
  bool _isSaving = false;
  String? _saveError;
  bool _isAddingImage = false;
  bool _isChoosingImageSource = false;
  void Function()? _removeRecordListener;

  Sake get _currentRecord =>
      widget.notifier.savedSakes
          .where((record) => record.savedId == widget.sake.savedId)
          .firstOrNull ??
      widget.sake;

  @override
  void initState() {
    super.initState();
    _removeRecordListener = widget.notifier.addListener((_) {
      if (mounted) setState(() {});
    }, fireImmediately: false);
    _impressionController = TextEditingController(
      text: [
        if (widget.sake.impression?.trim().isNotEmpty == true)
          widget.sake.impression!,
        if (widget.draftMemo?.isNotEmpty == true) widget.draftMemo!,
      ].join('\n'),
    );
    _placeController = TextEditingController(
      text:
          widget.draftPlace?.displayName ??
          widget.sake.drinkingPlace?.displayName ??
          widget.sake.place ??
          '',
    );
    _selectedPlace = widget.draftPlace ?? widget.sake.drinkingPlace;
    _tags = {...(widget.sake.userTags ?? const <String>[])};
  }

  @override
  void dispose() {
    _removeRecordListener?.call();
    _impressionController.dispose();
    _placeController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    AppAnalytics.instance.event('detail', 'impression');
    if (_isSaving || _isAddingImage) return;
    setState(() {
      _isSaving = true;
      _saveError = null;
    });
    final isLoggedIn = context.read<AuthState>().user != null;
    try {
      final place = _placeController.text.trim();
      final current = widget.notifier.savedSakes
          .where((record) => record.savedId == widget.sake.savedId)
          .firstOrNull;
      if (current == null) throw StateError('記録が見つかりません。');
      var updated = current.copyWith(
        impression: _impressionController.text.trim(),
        place: place.isEmpty ? null : place,
        drinkingPlace: _selectedPlace,
        userTags: _tags.toList(growable: false),
      );
      await widget.notifier.updateSavedSake(updated);
      final savedId = updated.savedId;
      if (isLoggedIn && savedId != null && savedId.isNotEmpty) {
        final synced = await widget.notifier.syncSavedSakeToServer(
          savedId,
          force: true,
        );
        if (synced == null) throw StateError('保存酒をサーバーへ同期できませんでした。');
        updated = synced;
        final selectedPlace = _selectedPlace;
        if (selectedPlace != null && selectedPlace.providerPlaceId != null) {
          if (!mounted) return;
          final result = await context.read<PlaceMapRepository>().savePlace(
            savedId: savedId,
            place: selectedPlace,
          );
          if (result == null) throw StateError('場所を地図へ登録できませんでした。');
          updated = updated.copyWith(
            place: result.drinkingPlace.displayName,
            drinkingPlace: result.drinkingPlace,
          );
          await widget.notifier.updateSavedSake(updated);
        }
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saveError = error is PlaceMapException
              ? error.message
              : context.sakeText('保存に失敗しました。通信状態を確認してもう一度お試しください。');
        });
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _selectPlace() async {
    AppAnalytics.instance.event('detail', 'place');
    FocusScope.of(context).unfocus();
    final place = await PlacePickerSheet.show(
      context,
      initialPlace: _placeController.text.trim(),
    );
    if (!mounted || place == null || place.displayName.trim().isEmpty) return;
    setState(() {
      _selectedPlace = place;
      _placeController.text = place.displayName.trim();
    });
  }

  Future<void> _showImageSourceSheet() async {
    if (_isAddingImage || _isSaving || _isChoosingImageSource) return;
    if ((_currentRecord.imagePaths ?? const <String>[]).length >= 3) {
      SnackBarUtils.showWarningSnackBar(
        context,
        message: context.sakeText('写真は3枚まで追加できます。'),
      );
      return;
    }
    _isChoosingImageSource = true;
    final ImageSource? source;
    try {
      source = await showModalBottomSheet<ImageSource>(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (sheetContext) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera, color: _navy),
                title: Text(context.sakeText('カメラで撮る')),
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: _navy),
                title: Text(context.sakeText('写真ライブラリから選ぶ')),
                onTap: () =>
                    Navigator.of(sheetContext).pop(ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
    } finally {
      _isChoosingImageSource = false;
    }
    if (!mounted || source == null) return;
    await _pickMemoryImage(source);
  }

  Future<void> _deleteMemoryImage(String path) async {
    final savedId = widget.sake.savedId;
    if (savedId == null || _isAddingImage || _isSaving) return;
    setState(() => _isAddingImage = true);
    try {
      final updated = await widget.notifier.removeImageFromSavedSake(
        savedId: savedId,
        imagePath: path,
      );
      if (!mounted) return;
      if (updated == null) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('写真を削除できませんでした。'),
        );
      } else {
        SnackBarUtils.showInfoSnackBar(
          context,
          message: context.sakeText('写真を削除しました。'),
        );
      }
    } catch (_) {
      if (mounted) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('写真を削除できませんでした。もう一度お試しください。'),
        );
      }
    } finally {
      if (mounted) setState(() => _isAddingImage = false);
    }
  }

  Future<void> _pickMemoryImage(ImageSource source) async {
    if (_isAddingImage || _isSaving) return;
    final savedId = widget.sake.savedId;
    if (savedId == null || savedId.isEmpty) {
      SnackBarUtils.showWarningSnackBar(
        context,
        message: context.sakeText('先にこのお酒を記録してください。'),
      );
      return;
    }
    setState(() => _isAddingImage = true);
    try {
      final picked = await CustomImagePicker.pickImage(source: source);
      if (!mounted || picked == null) return;
      final cropped = await ImageCropperService.cropAndRotateImage(picked.path);
      final path = await ImageCropperService.saveImagePermanently(
        cropped ?? picked,
        'saved_sake',
      );
      if (!mounted || path == null) return;
      final updated = await widget.notifier.addImageToSavedSake(
        savedId: savedId,
        localPath: path,
      );
      if (!mounted) return;
      if (updated == null) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('写真を追加できませんでした。'),
        );
      } else {
        SnackBarUtils.showInfoSnackBar(
          context,
          message: context.sakeText('写真を追加しました。'),
        );
      }
    } catch (error) {
      logger.warning('思い出写真の追加に失敗しました: $error');
      if (mounted) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.sakeText('写真を追加できませんでした。もう一度お試しください。'),
        );
      }
    } finally {
      if (mounted) setState(() => _isAddingImage = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (_saveError != null) ...[
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1F0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _saveError!,
            style: const TextStyle(color: Color(0xFFB42318), fontSize: 13),
          ),
        ),
      ],
      Text(
        context.sakeText('飲んだ場所・買った場所'),
        style: const TextStyle(color: _navy, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 8),
      Material(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: _selectPlace,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                const Icon(Icons.near_me_outlined, color: _orange),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _placeController.text.trim().isEmpty
                        ? context.sakeText('現在地・店舗名から選ぶ')
                        : _placeController.text.trim(),
                    style: TextStyle(
                      color: _placeController.text.trim().isEmpty
                          ? const Color(0xFF647184)
                          : _navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, color: Color(0xFF647184)),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 18),
      Text(
        context.sakeText('タグ'),
        style: const TextStyle(color: _navy, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: sake_master.Sake.userMemoTags
            .map(
              (tag) => FilterChip(
                label: Text(tag),
                selected: _tags.contains(tag),
                onSelected: (selected) => setState(() {
                  selected ? _tags.add(tag) : _tags.remove(tag);
                }),
              ),
            )
            .toList(growable: false),
      ),
      Text(
        context.sakeText('思い出をのこそう'),
        style: const TextStyle(
          color: _navy,
          fontWeight: FontWeight.w700,
          fontSize: 17,
        ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          for (var index = 0; index < 3; index++) ...[
            Expanded(
              child: _MemoryPhotoTile(
                path:
                    index <
                        (_currentRecord.imagePaths ?? const <String>[]).length
                    ? _currentRecord.imagePaths![index]
                    : null,
                isPrimary:
                    index ==
                    (_currentRecord.imagePaths ?? const <String>[]).length,
                isAdding: _isAddingImage || _isSaving,
                onAdd: _showImageSourceSheet,
                onDelete: _deleteMemoryImage,
              ),
            ),
            if (index < 2) const SizedBox(width: 8),
          ],
        ],
      ),
      const SizedBox(height: 20),
      Text(
        context.sakeText('感想メモ'),
        style: const TextStyle(color: _navy, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _impressionController,
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        scrollPadding: const EdgeInsets.all(32),
        maxLength: 200,
        maxLines: 4,
        textAlign: TextAlign.start,
        style: const TextStyle(color: _navy, height: 1.5),
        decoration: InputDecoration(
          hintText: context.sakeText('香りや味、食事との相性を残す'),
          hintStyle: const TextStyle(color: Color(0xFF8B96A6)),
          filled: true,
          fillColor: const Color(0xFFF7F8FA),
          contentPadding: const EdgeInsets.all(14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: _isSaving || _isAddingImage ? null : _save,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          backgroundColor: _orange,
        ),
        child: Text(context.sakeText(_isSaving ? '保存中…' : '記録を保存')),
      ),
    ],
  );
}

class _MemoryPhotoTile extends StatelessWidget {
  const _MemoryPhotoTile({
    required this.path,
    required this.isPrimary,
    required this.isAdding,
    required this.onAdd,
    required this.onDelete,
  });

  final String? path;
  final bool isPrimary;
  final bool isAdding;
  final VoidCallback onAdd;
  final Future<void> Function(String) onDelete;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(12);
    if (path == null) {
      final accent = isPrimary ? _orange : const Color(0xFF9AA5B5);
      return InkWell(
        onTap: isAdding ? null : onAdd,
        borderRadius: borderRadius,
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              color: const Color(0xFFF7F8FA),
              border: Border.all(
                color: isPrimary
                    ? const Color(0xFFFFC58F)
                    : const Color(0xFFDDE3EA),
                width: 1.5,
              ),
            ),
            child: Center(
              child: isAdding && isPrimary
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_a_photo_outlined,
                          color: accent,
                          size: 28,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.sakeText('追加'),
                          style: TextStyle(color: accent, fontSize: 13),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      );
    }

    final image = path!.startsWith('http://') || path!.startsWith('https://')
        ? Image.network(
            path!,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const _MemoryImageError(),
          )
        : Image.file(
            File(path!),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const _MemoryImageError(),
          );
    return InkWell(
      onTap: isAdding
          ? null
          : () async {
              final delete = await _showMemoryImagePreview(context, path!);
              if (delete == true) await onDelete(path!);
            },
      borderRadius: borderRadius,
      child: AspectRatio(
        aspectRatio: 1,
        child: ClipRRect(
          borderRadius: borderRadius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              image,
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: const Icon(
                    Icons.zoom_in,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool?> _showMemoryImagePreview(BuildContext context, String path) {
  final isRemote = path.startsWith('http://') || path.startsWith('https://');
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: Center(
                child: isRemote
                    ? Image.network(
                        path,
                        fit: BoxFit.contain,
                        loadingBuilder: (_, child, progress) => progress == null
                            ? child
                            : const CircularProgressIndicator(
                                color: Colors.white,
                              ),
                        errorBuilder: (_, _, _) => const _MemoryImageError(),
                      )
                    : Image.file(
                        File(path),
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const _MemoryImageError(),
                      ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                tooltip: context.sakeText('閉じる'),
                onPressed: () => Navigator.of(dialogContext).pop(),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: dialogContext,
                    builder: (confirmationContext) => AlertDialog(
                      title: Text(context.sakeText('この写真を削除しますか？')),
                      content: Text(context.sakeText('この操作は取り消せません。')),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(confirmationContext, false),
                          child: Text(context.sakeText('キャンセル')),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(confirmationContext, true),
                          child: Text(
                            context.sakeText('削除'),
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true && dialogContext.mounted) {
                    Navigator.of(dialogContext).pop(true);
                  }
                },
                child: Text(
                  context.sakeText('削除'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _MemoryImageError extends StatelessWidget {
  const _MemoryImageError();

  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFFF0F2F5),
    alignment: Alignment.center,
    child: const Icon(Icons.broken_image_outlined, color: Color(0xFF8B96A6)),
  );
}

class _CommunityReviewsSection extends StatelessWidget {
  const _CommunityReviewsSection({
    required this.community,
    required this.onReview,
    required this.onReportReview,
  });

  final SakeCommunitySummary community;
  final ValueChanged<SakeCommunityReview?> onReview;
  final ValueChanged<int> onReportReview;

  static const _tasteLabels = <String, String>{
    'fruity': 'フルーティ',
    'sweetness': '甘み',
    'acidity': '酸味',
    'umami': 'コク',
    'kire': 'キレ',
    'spiciness': '辛さ',
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFFFFB02E)),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              community.averageRating == null
                  ? context.sakeText('まだ評価はありません')
                  : '${community.averageRating!.toStringAsFixed(1)} (${context.l10n.sakeDetailReviewCount(community.reviewCount)})',
              style: TextStyle(
                color: community.averageRating == null
                    ? const Color(0xFF647184)
                    : _navy,
                fontSize: community.averageRating == null ? 12 : 14,
                fontWeight: community.averageRating == null
                    ? FontWeight.w600
                    : FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 16),
          FilledButton.icon(
            key: const Key('sake-community-review-button'),
            onPressed: () => onReview(community.myReview),
            icon: Icon(
              community.myReview == null ? Icons.add : Icons.edit_outlined,
              size: 18,
            ),
            label: Text(
              context.sakeText(
                community.myReview == null ? 'このお酒を評価' : '自分の評価を編集',
              ),
            ),
            style: FilledButton.styleFrom(backgroundColor: _orange),
          ),
        ],
      ),
      if (community.reviews.isNotEmpty) ...[
        const SizedBox(height: 14),
        SizedBox(
          height: 390,
          child: ListView.separated(
            key: const Key('community-review-carousel'),
            scrollDirection: Axis.horizontal,
            itemCount: community.reviews.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final review = community.reviews[index];
              final hasCompleteTaste = _tasteLabels.keys.every(
                review.tasteRatings.containsKey,
              );
              final hasPhoto = review.imageUrl != null;
              final hasMedia = hasPhoto || hasCompleteTaste;
              return Align(
                alignment: Alignment.topLeft,
                child: Container(
                  width: 300,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: _navy,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF2D4968)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 8, 7),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 13,
                              backgroundColor: const Color(0xFF47627D),
                              backgroundImage: review.iconUrl == null
                                  ? null
                                  : NetworkImage(review.iconUrl!),
                              child: review.iconUrl == null
                                  ? const Icon(
                                      Icons.person,
                                      size: 15,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                review.username,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.star_rounded,
                              size: 17,
                              color: Color(0xFFFFB02E),
                            ),
                            Text(
                              review.overallRating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (!review.isOwner)
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: context.sakeText('この評価を報告'),
                                onPressed: () =>
                                    onReportReview(review.reviewId),
                                icon: const Icon(
                                  Icons.flag_outlined,
                                  size: 18,
                                  color: Colors.white70,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (hasMedia)
                        SizedBox(
                          height: 196,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              children: [
                                if (hasPhoto)
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: SizedBox(
                                        key: Key(
                                          'review-photo-${review.reviewId}',
                                        ),
                                        height: double.infinity,
                                        child: ColoredBox(
                                          color: const Color(0xFFF3F5F8),
                                          child: _DetailSakeImage(
                                            path: review.imageUrl,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                if (hasPhoto && hasCompleteTaste)
                                  const SizedBox(width: 8),
                                if (hasCompleteTaste)
                                  Expanded(
                                    child: ClipRRect(
                                      key: Key(
                                        'review-chart-panel-${review.reviewId}',
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      child: ColoredBox(
                                        color: const Color(0xFFF8FAFD),
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            top: 12,
                                          ),
                                          child: Center(
                                            child: SakeTasteRadarChart(
                                              key: Key(
                                                'review-taste-radar-${review.reviewId}',
                                              ),
                                              maxSize: hasPhoto ? 138 : 180,
                                              axes: [
                                                for (final entry
                                                    in _tasteLabels.entries)
                                                  SakeTasteAxis(
                                                    entry.value,
                                                    (review.tasteRatings[entry
                                                                .key]! /
                                                            5)
                                                        .clamp(0.0, 1.0),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!hasCompleteTaste &&
                                review.tasteRatings.isNotEmpty) ...[
                              Wrap(
                                spacing: 5,
                                runSpacing: 5,
                                children: review.tasteRatings.entries
                                    .map((entry) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF34516D),
                                          borderRadius: BorderRadius.circular(
                                            99,
                                          ),
                                        ),
                                        child: Text(
                                          '${_tasteLabels[entry.key] ?? entry.key} ${entry.value.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      );
                                    })
                                    .toList(growable: false),
                              ),
                            ],
                            if (review.comment?.trim().isNotEmpty == true) ...[
                              if (review.tasteRatings.isNotEmpty &&
                                  !hasCompleteTaste)
                                const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(11),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF294562),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxHeight: 59,
                                  ),
                                  child: SingleChildScrollView(
                                    key: Key(
                                      'review-comment-scroll-${review.reviewId}',
                                    ),
                                    child: Text(
                                      review.comment!,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ],
  );
}

class _CommunityReviewDraft {
  const _CommunityReviewDraft({
    required this.overallRating,
    required this.tasteRatings,
    this.comment,
    this.delete = false,
  });
  final int overallRating;
  final Map<String, int> tasteRatings;
  final String? comment;
  final bool delete;
}

class _CommunityReviewEditor extends StatefulWidget {
  const _CommunityReviewEditor({this.initial});
  final SakeCommunityReview? initial;

  @override
  State<_CommunityReviewEditor> createState() => _CommunityReviewEditorState();
}

class _CommunityReviewEditorState extends State<_CommunityReviewEditor> {
  static const axes = <(String, String)>[
    ('fruity', 'フルーティ'),
    ('sweetness', '甘み'),
    ('acidity', '酸味'),
    ('umami', 'コク'),
    ('kire', 'キレ'),
    ('spiciness', '辛さ'),
  ];
  late int overall;
  late Map<String, int> tastes;
  late final TextEditingController comment;

  @override
  void initState() {
    super.initState();
    overall = widget.initial?.overallRating.round() ?? 3;
    tastes = {
      for (final axis in axes)
        axis.$1: widget.initial?.tasteRatings[axis.$1]?.round() ?? 3,
    };
    comment = TextEditingController(text: widget.initial?.comment ?? '');
  }

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      20,
      20,
      MediaQuery.viewInsetsOf(context).bottom + 20,
    ),
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.sakeText('このお酒を評価'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              context.sakeText('評価・味わい・コメントは表示名とアイコン付きで公開されます。'),
              style: const TextStyle(color: Color(0xFF697386), fontSize: 12),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (index) => IconButton(
                  onPressed: () => setState(() => overall = index + 1),
                  icon: Icon(
                    index < overall
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: const Color(0xFFFFB02E),
                    size: 34,
                  ),
                ),
              ),
            ),
            for (final axis in axes)
              Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: Text(
                      axis.$2,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      value: tastes[axis.$1]!.toDouble(),
                      min: 1,
                      max: 5,
                      divisions: 4,
                      label: '${tastes[axis.$1]}',
                      activeColor: _orange,
                      onChanged: (value) =>
                          setState(() => tastes[axis.$1] = value.round()),
                    ),
                  ),
                  SizedBox(width: 16, child: Text('${tastes[axis.$1]}')),
                ],
              ),
            TextField(
              controller: comment,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              maxLength: 200,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: context.sakeText('みんなに公開する感想（任意）'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _orange,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => Navigator.pop(
                context,
                _CommunityReviewDraft(
                  overallRating: overall,
                  tasteRatings: Map<String, int>.from(tastes),
                  comment: comment.text.trim().isEmpty
                      ? null
                      : comment.text.trim(),
                ),
              ),
              child: Text(context.sakeText('公開して保存')),
            ),
            if (widget.initial != null) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(
                  context,
                  const _CommunityReviewDraft(
                    overallRating: 1,
                    tasteRatings: <String, int>{},
                    delete: true,
                  ),
                ),
                child: Text(
                  context.sakeText('公開評価を削除'),
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _DetailObiDivider extends StatelessWidget {
  const _DetailObiDivider();

  @override
  Widget build(BuildContext context) => SizedBox(
    key: const Key('detail-obi-divider'),
    height: 42,
    width: double.infinity,
    child: Image.asset(
      'assets/images/obi.png',
      fit: BoxFit.cover,
      alignment: Alignment.center,
      excludeFromSemantics: true,
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.child,
    this.title,
    this.showObi = false,
    this.topPadding = 24,
  });
  final Widget child;
  final String? title;
  final bool showObi;
  final double topPadding;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: topPadding),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null || showObi) ...[
          const _DetailObiDivider(),
          const SizedBox(height: 10),
        ],
        if (title != null) ...[
          Row(
            children: [
              Container(width: 3, height: 18, color: _orange),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.sakeText(title!),
                  style: const TextStyle(
                    color: _navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
        ],
        child,
      ],
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          child: Text(
            context.sakeText(label),
            style: const TextStyle(fontSize: 13, color: Color(0xFF647184)),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            context.sakeText(value),
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: _navy,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _ShopPriceTitle extends StatelessWidget {
  const _ShopPriceTitle();

  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFF111315),
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
    child: Row(
      children: [
        const Icon(
          Icons.shopping_bag_outlined,
          color: Color(0xFFFFB347),
          size: 18,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            context.sakeText('このお酒を買う'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            context.sakeText('広告・参考価格'),
            textAlign: TextAlign.right,
            style: const TextStyle(color: Color(0xFF9AA4B2), fontSize: 11),
          ),
        ),
      ],
    ),
  );
}

class _ShopPriceHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _ShopPriceHeaderDelegate({
    this.yahooPrice,
    this.yahooCurrency,
    this.yahooProductUrl,
    this.rakutenOffer,
    this.amazonOffer,
    this.amazonSearchUrl,
  });

  final double? yahooPrice;
  final String? yahooCurrency;
  final String? yahooProductUrl;
  final SakeShopOffer? rakutenOffer;
  final AmazonShopOffer? amazonOffer;
  final String? amazonSearchUrl;

  @override
  double get minExtent => 62;

  @override
  double get maxExtent => 62;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => _ShopPriceBar(
    yahooPrice: yahooPrice,
    yahooCurrency: yahooCurrency,
    yahooProductUrl: yahooProductUrl,
    rakutenOffer: rakutenOffer,
    amazonOffer: amazonOffer,
    amazonSearchUrl: amazonSearchUrl,
  );

  @override
  bool shouldRebuild(covariant _ShopPriceHeaderDelegate oldDelegate) =>
      yahooPrice != oldDelegate.yahooPrice ||
      yahooCurrency != oldDelegate.yahooCurrency ||
      yahooProductUrl != oldDelegate.yahooProductUrl ||
      rakutenOffer != oldDelegate.rakutenOffer ||
      amazonOffer != oldDelegate.amazonOffer ||
      amazonSearchUrl != oldDelegate.amazonSearchUrl;
}

class _ShopPriceBar extends StatelessWidget {
  const _ShopPriceBar({
    this.yahooPrice,
    this.yahooCurrency,
    this.yahooProductUrl,
    this.rakutenOffer,
    this.amazonOffer,
    this.amazonSearchUrl,
  });

  final double? yahooPrice;
  final String? yahooCurrency;
  final String? yahooProductUrl;
  final SakeShopOffer? rakutenOffer;
  final AmazonShopOffer? amazonOffer;
  final String? amazonSearchUrl;

  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFF111315),
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
    child: Row(
      children: [
        Expanded(
          child: _ShopPrice(
            name: 'Amazon',
            price: amazonOffer == null
                ? (amazonSearchUrl == null ? '—' : '検索')
                : _formatShopPrice(amazonOffer?.price, amazonOffer?.currency),
            url: amazonOffer?.affiliateUrl ?? amazonSearchUrl,
          ),
        ),
        Expanded(
          child: _ShopPrice(
            name: '楽天市場',
            price: _formatShopPrice(
              rakutenOffer?.price,
              rakutenOffer?.currency,
            ),
            url: rakutenOffer?.affiliateUrl,
          ),
        ),
        Expanded(
          child: _ShopPrice(
            name: 'Yahoo!',
            price: _formatShopPrice(yahooPrice, yahooCurrency),
            url: yahooProductUrl,
          ),
        ),
      ],
    ),
  );
}

String _formatShopPrice(double? price, String? currency) {
  if (price == null) return '—';
  final prefix = currency == null || currency == 'JPY' ? '¥' : '$currency ';
  return '$prefix${NumberFormat('#,##0').format(price)}';
}

class _ShopPrice extends StatelessWidget {
  const _ShopPrice({required this.name, required this.price, this.url});

  final String name;
  final String price;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url ?? '');
    final canOpen = uri != null && ['https', 'http'].contains(uri.scheme);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          context.sakeText(name),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFFC2CAD4),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                context.sakeText(price),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  height: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (canOpen && price != '—') ...[
              const SizedBox(width: 4),
              const Icon(Icons.open_in_new, size: 14, color: _navy),
            ],
          ],
        ),
      ],
    );
    if (uri == null || !['https', 'http'].contains(uri.scheme)) return content;
    return InkWell(
      key: Key('shop-price-link-$name'),
      borderRadius: BorderRadius.circular(8),
      onTap: () async {
        AppAnalytics.instance.event('detail', 'purchase');
        try {
          final opened = await launchUrl(
            uri,
            mode: LaunchMode.externalApplication,
          );
          if (opened || !context.mounted) return;
        } catch (_) {
          if (!context.mounted) return;
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.sakeText('リンクを開けませんでした。'))),
          );
        }
      },
      child: content,
    );
  }
}

class _Tags extends StatelessWidget {
  const _Tags({required this.values, this.accent = false});
  final List<String> values;
  final bool accent;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: values
        .where((v) => v.trim().isNotEmpty)
        .map(
          (value) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: accent ? const Color(0xFFFFEEE1) : const Color(0xFFF0F3F7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              context.sakeText(value),
              style: TextStyle(
                color: accent ? _orange : _navy,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        )
        .toList(),
  );
}

class _BottleImage extends StatelessWidget {
  const _BottleImage({this.url});
  final String? url;
  @override
  Widget build(BuildContext context) {
    Widget placeholder() => Image.asset(
      'assets/images/sake_placeholder.png',
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) =>
          const Icon(Icons.wine_bar_outlined, color: _navy),
    );
    return url == null || url!.trim().isEmpty || isSakePlaceholderImagePath(url)
        ? placeholder()
        : Image.network(
            url!,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => placeholder(),
          );
  }
}

class _DetailSakeImage extends StatelessWidget {
  const _DetailSakeImage({this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    Widget placeholder() => Image.asset(
      'assets/images/sake_placeholder.png',
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) =>
          const Icon(Icons.wine_bar_outlined, color: _navy),
    );
    final value = path?.trim();
    if (value == null || value.isEmpty || isSakePlaceholderImagePath(value)) {
      return placeholder();
    }
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return Image.network(
        value,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => placeholder(),
      );
    }
    return Image.file(
      File(value),
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => placeholder(),
    );
  }
}

class _WebLink extends StatelessWidget {
  const _WebLink({
    required this.url,
    required this.label,
    this.compact = false,
  });
  final String url;
  final String label;
  final bool compact;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      style: compact
          ? TextButton.styleFrom(
              foregroundColor: const Color(0xFF616161),
              textStyle: const TextStyle(fontSize: 12),
              padding: const EdgeInsets.symmetric(vertical: 6),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              alignment: Alignment.centerLeft,
            )
          : null,
      icon: Icon(Icons.open_in_new, size: compact ? 13 : 16),
      label: Text(context.sakeText(label)),
      onPressed: () async {
        final uri = Uri.tryParse(url);
        if (uri == null || !['https', 'http'].contains(uri.scheme)) return;
        try {
          final opened = await launchUrl(
            uri,
            mode: LaunchMode.externalApplication,
          );
          if (opened || !context.mounted) return;
        } catch (_) {
          if (!context.mounted) return;
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.sakeText('リンクを開けませんでした。'))),
          );
        }
      },
    ),
  );
}

class _Pairing {
  const _Pairing({
    required this.imagePath,
    required this.title,
    required this.reason,
  });

  final String imagePath;
  final String title;
  final String reason;
}

class _PairingRow extends StatelessWidget {
  const _PairingRow({required this.pairing});

  final _Pairing pairing;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 12),
    decoration: BoxDecoration(
      color: const Color(0xFFF8FAFD),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE8EDF3)),
    ),
    clipBehavior: Clip.antiAlias,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          pairing.imagePath,
          key: Key('pairing-${pairing.imagePath}'),
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          cacheWidth: 288,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.sakeText(pairing.title),
                  style: const TextStyle(
                    color: _navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  context.sakeText(pairing.reason),
                  style: const TextStyle(
                    color: Color(0xFF647184),
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

List<_Pairing> _pairingsFor({
  required SakeTasteProfileDetails? profile,
  required Iterable<String> styles,
}) {
  if (profile == null) return const <_Pairing>[];

  final styleText = styles.join(' ');
  final pairings = <_Pairing>[];
  void add(_Pairing pairing) {
    if (pairings.every((item) => item.title != pairing.title)) {
      pairings.add(pairing);
    }
  }

  if (profile.kire >= .62 || profile.dryness >= .62) {
    add(
      const _Pairing(
        imagePath: 'assets/images/pairings/sashimi.jpg',
        title: 'お刺身・白身魚の塩焼き',
        reason: 'すっきりしたキレが、魚の繊細な旨みを引き立てます。',
      ),
    );
    add(
      const _Pairing(
        imagePath: 'assets/images/pairings/yakitori.jpg',
        title: '焼き鳥（塩）',
        reason: '香ばしさを受け止めながら、後味を軽やかに整えます。',
      ),
    );
  }
  if (profile.umami >= .62 || (profile.body ?? 0) >= .62) {
    add(
      const _Pairing(
        imagePath: 'assets/images/pairings/simmered_fish.jpg',
        title: 'ぶり大根・魚の煮付け',
        reason: 'ふくらみのある旨みが、だしの効いた味付けによく合います。',
      ),
    );
    add(
      const _Pairing(
        imagePath: 'assets/images/pairings/mushroom_rice.jpg',
        title: 'きのこの炊き込みご飯',
        reason: '米由来のコクを、きのこの香りと一緒に楽しめます。',
      ),
    );
  }
  if (profile.fruity >= .62 || (profile.aroma ?? 0) >= .62) {
    add(
      const _Pairing(
        imagePath: 'assets/images/pairings/prosciutto_cheese.jpg',
        title: '生ハムとクリームチーズ',
        reason: '華やかな香りに、ほどよい塩味とミルキーなコクが寄り添います。',
      ),
    );
  }
  if (profile.sweetness >= .62) {
    add(
      const _Pairing(
        imagePath: 'assets/images/pairings/teriyaki_chicken.jpg',
        title: '鶏の照り焼き',
        reason: '甘辛いタレと重なり、やわらかな余韻を楽しめます。',
      ),
    );
  }
  if (profile.acidity >= .62 || styleText.contains('生')) {
    add(
      const _Pairing(
        imagePath: 'assets/images/pairings/tempura.jpg',
        title: '天ぷら',
        reason: '爽やかな酸味が、揚げ物の香ばしさを軽快にまとめます。',
      ),
    );
  }
  if (pairings.isEmpty) {
    add(
      const _Pairing(
        imagePath: 'assets/images/pairings/washoku.jpg',
        title: '焼き魚と季節の小鉢',
        reason: '穏やかな味わいなので、だしを生かした小鉢や焼き魚と合わせやすいです。',
      ),
    );
  }
  return pairings.take(3).toList(growable: false);
}

String _number(double value) => value == value.truncateToDouble()
    ? value.toStringAsFixed(0)
    : value.toString();

String _price(SakeProductVariant variant, BuildContext context) {
  if (variant.suggestedPrice == null) return context.sakeText('価格未登録');
  final currency = variant.currency ?? 'JPY';
  final amount = NumberFormat.currency(
    locale: Localizations.localeOf(context).toLanguageTag(),
    name: currency,
    symbol: currency == 'JPY' ? '¥' : currency,
  ).format(variant.suggestedPrice);
  return '$amount${variant.taxIncluded == true
      ? context.sakeText('（税込）')
      : variant.taxIncluded == false
      ? context.sakeText('（税別）')
      : ''}';
}

class _CopyableSakeName extends StatelessWidget {
  const _CopyableSakeName(
    this.name, {
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });
  final String name;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onLongPress: () async {
      await Clipboard.setData(ClipboardData(text: name));
      if (context.mounted && ModalRoute.of(context)?.isActive != false) {
        SnackBarUtils.showInfoSnackBar(
          context,
          message: context.sakeText('日本酒名をコピーしました'),
        );
      }
    },
    child: Text(
      name,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
    ),
  );
}
