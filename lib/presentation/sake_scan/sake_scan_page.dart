import '../../common/localization/fixed_ui_localizations.dart';
import 'package:mola_gemini_flutter_template/common/analytics/app_analytics.dart';
import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_state_notifier/flutter_state_notifier.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/logger.dart';
import '../../common/localization/localization_extensions.dart';
import '../../common/sake/master.dart' as sake_master;
import '../../common/utils/custom_image_picker.dart';
import '../../common/utils/sake_image_utils.dart';
import '../../domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import '../../domain/eintities/sake_label_scan.dart';
import '../../domain/notifier/my_page/my_page_notifier.dart';
import '../../domain/notifier/saved_sake/saved_sake_notifier.dart';
import '../../domain/repository/auth_repository.dart';
import '../../domain/repository/place_map_repository.dart';
import '../../domain/repository/sake_menu_recognition_repository.dart';
import '../../domain/repository/sake_scan_repository.dart';
import '../../domain/repository/sake_user_repository.dart';
import '../../domain/repository/saved_sake_sync_repository.dart';
import '../../domain/services/sake_scan_services.dart';
import '../menu_search/menu_search_page.dart';
import '../my_page/saved_sake_detail_page.dart';
import '../my_page/widgets/place_picker_sheet.dart';
import '../sake_map/sake_master_detail_page.dart';
import 'sake_scan_notifier.dart';
import '../common/dialogs/share_opt_out_dialog.dart';
import 'widgets/lens_progress_toasts.dart';
import 'widgets/label_capture_guide.dart';
import 'widgets/sake_scan_candidate_origin.dart';
import 'widgets/scan_record_questions.dart';
import 'widgets/scan_location_panel.dart';
import '../new_home/widgets/sake_stamp_awards.dart';

class SakeScanPage extends StatefulWidget {
  const SakeScanPage._({
    this.startWithGallery = false,
    this.initialFrontImage,
    this.initialBackImage,
    this.reassignTarget,
  });

  final bool startWithGallery;
  final File? initialFrontImage;
  final File? initialBackImage;
  final Sake? reassignTarget;

  static Widget wrapped({
    bool startWithGallery = false,
    File? initialFrontImage,
    File? initialBackImage,
    Sake? reassignTarget,
  }) {
    return Builder(
      builder: (context) {
        return StateNotifierProvider<SakeScanNotifier, SakeScanState>(
          create: (_) => SakeScanNotifier(
            scanRepository: context.read<SakeScanRepository>(),
            analysisService: DefaultSakeScanAnalysisService(
              context.read<SakeMenuRecognitionRepository>(),
              preferencesProvider: () =>
                  context.read<MyPageNotifier>().currentPreferences,
            ),
            persistenceService: DefaultSakeScanPersistenceService(
              savedSakeNotifier: context.read<SavedSakeNotifier>(),
              reassignTarget: reassignTarget,
            ),
          ),
          child: SakeScanPage._(
            startWithGallery: startWithGallery,
            initialFrontImage: initialFrontImage,
            initialBackImage: initialBackImage,
            reassignTarget: reassignTarget,
          ),
        );
      },
    );
  }

  @override
  State<SakeScanPage> createState() => _SakeScanPageState();
}

class _SakeScanPageState extends State<SakeScanPage>
    with WidgetsBindingObserver {
  static const _timelineSharePreferenceKey =
      'timeline_share_checkbox_preference';
  static const _captureGuidePreferenceKey =
      'sake_scan_capture_guide_visible_v1';
  bool _showCaptureGuide = true;
  bool _captureGuideSettingsReady = false;
  bool _savingCaptureGuideSetting = false;
  CameraController? _cameraController;
  List<CameraDescription> _availableCameras = const [];
  Timer? _focusRingTimer;
  bool _initializingCamera = false;
  bool _capturing = false;
  bool _isMenuCapture = false;
  bool _isCloseUpMode = false;
  Offset? _focusRingPosition;
  double _minZoomLevel = 1;
  double _maxZoomLevel = 1;
  double _currentZoomLevel = 1;
  double _zoomLevelAtScaleStart = 1;
  String? _promptedBackLabelSessionId;
  late final TextEditingController _recordImpressionController;
  DrinkingPlace? _recordPlace;
  Set<String> _recordTags = <String>{};
  ScanRecordAnswers _scanAnswers = ScanRecordAnswers();
  bool _questionsDone = false;
  bool _locationInteracted = false;
  bool _nonSakeDialogOpen = false;
  bool _limitDialogOpen = false;
  bool _faceDialogOpen = false;
  String? _stampAttemptKey;
  String _recordBaseMemo = '';
  bool _recordMemoEdited = false;
  bool _recordTagsEdited = false;
  bool _recordDirty = false;
  bool _recordSaved = false;
  bool _recordSaving = false;
  String? _recordSaveError;
  bool _shareToTimeline = true;
  bool _autoTweetEnabled = true;
  bool _openingDetail = false;
  String? _xPostError;
  bool _isAutoTweetUpdating = false;
  bool _isTimelineShareUpdating = false;
  bool _initialReanalysisStarted = false;

  @override
  void initState() {
    super.initState();
    _recordImpressionController = TextEditingController();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadCaptureGuideSetting());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_loadSharingSettings());
    });
    if (widget.initialFrontImage == null && widget.startWithGallery) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await _pickFromGallery();
        if (mounted) unawaited(_initializeCamera());
      });
    } else if (widget.initialFrontImage == null) {
      unawaited(_initializeCamera());
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_startInitialReanalysis());
      });
    }
  }

  Future<void> _loadCaptureGuideSetting() async {
    var visible = true;
    try {
      final preferences = await SharedPreferences.getInstance();
      visible = preferences.getBool(_captureGuidePreferenceKey) ?? true;
    } catch (error) {
      logger.warning('撮影補助枠の設定復元に失敗しました: $error');
    }
    if (!mounted) return;
    setState(() {
      _showCaptureGuide = visible;
      _captureGuideSettingsReady = true;
    });
  }

  Future<void> _toggleCaptureGuide() async {
    if (!_captureGuideSettingsReady || _savingCaptureGuideSetting) return;
    final visible = !_showCaptureGuide;
    setState(() {
      _showCaptureGuide = visible;
      _savingCaptureGuideSetting = true;
    });
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_captureGuidePreferenceKey, visible);
    } catch (error) {
      logger.warning('撮影補助枠の設定保存に失敗しました: $error');
    } finally {
      if (mounted) setState(() => _savingCaptureGuideSetting = false);
    }
  }

  Future<void> _loadSharingSettings() async {
    var shareToTimeline = true;
    try {
      final preferences = await SharedPreferences.getInstance();
      shareToTimeline =
          preferences.getBool(_timelineSharePreferenceKey) ?? true;
      if (!preferences.containsKey(_timelineSharePreferenceKey)) {
        await preferences.setBool(_timelineSharePreferenceKey, true);
      }
    } catch (error, stackTrace) {
      logger.warning('タイムライン共有設定の復元に失敗しました: $error');
      logger.info(stackTrace.toString());
    }

    var autoTweetEnabled = true;
    if (!mounted) return;
    final user = context.read<AuthRepository>().currentUser;
    final userRepository = context.read<SakeUserRepository>();
    if (user != null) {
      final remote = await userRepository.fetchUser(user.uid);
      autoTweetEnabled = _parseBoolean(remote?['autoTweetEnabled']) ?? true;
    }
    if (!mounted) return;
    final saved = context.read<SakeScanNotifier>().currentState.savedSake;
    setState(() {
      _shareToTimeline = shareToTimeline;
      _autoTweetEnabled = autoTweetEnabled;
      if (saved != null && saved.isPublic != shareToTimeline) {
        _recordDirty = true;
        _recordSaved = false;
      }
    });
    context.read<SakeScanNotifier>().setShareToTimeline(shareToTimeline);
  }

  bool? _parseBoolean(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') return true;
      if (normalized == 'false' || normalized == '0') return false;
    }
    return null;
  }

  Future<void> _onTimelineShareChanged(bool value) async {
    if (_isTimelineShareUpdating ||
        _isAutoTweetUpdating ||
        _recordSaving ||
        _openingDetail)
      return;
    setState(() => _isTimelineShareUpdating = true);
    try {
      AppAnalytics.instance.event('scan', 'timeline_post');
      if (!value) {
        final shouldDisable = await showShareOptOutDialog(
          context,
          title: context.l10n.timelinePublishingTitle,
          description: context.l10n.timelinePublishingDescription,
          keepLabel: context.l10n.continueAnalysis,
          disableLabel: context.l10n.removeCheck,
        );
        if (!shouldDisable || !mounted) return;
      }
      if (!mounted) return;
      setState(() {
        _shareToTimeline = value;
        _xPostError = null;
        _recordDirty = true;
        _recordSaved = false;
        _recordSaveError = null;
      });
      context.read<SakeScanNotifier>().setShareToTimeline(value);
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_timelineSharePreferenceKey, value);
    } catch (error) {
      logger.warning('タイムライン共有設定の保存に失敗しました: $error');
    } finally {
      if (mounted) setState(() => _isTimelineShareUpdating = false);
    }
  }

  Future<void> _onAutoTweetChanged(bool value) async {
    if (_isAutoTweetUpdating ||
        _isTimelineShareUpdating ||
        _recordSaving ||
        _openingDetail)
      return;
    setState(() => _isAutoTweetUpdating = true);
    try {
      AppAnalytics.instance.event('scan', 'x_post');
      if (!value) {
        final shouldDisable = await showShareOptOutDialog(
          context,
          title: context.l10n.autoPostDialogTitle,
          description: context.l10n.autoPostDialogDescription,
          keepLabel: context.l10n.continuePosting,
          disableLabel: context.l10n.disableAutoPost,
        );
        if (!shouldDisable || !mounted) return;
      }
      if (!mounted) return;
      final response = await context.read<SakeUserRepository>().updateAutoTweet(
        value,
      );
      if (!mounted) return;
      if (response == null) throw StateError('X setting update failed');
      setState(() {
        _autoTweetEnabled = value;
        _xPostError = null;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(content: Text(context.l10n.autoPostUpdateFailed)),
          );
      }
    } finally {
      if (mounted) setState(() => _isAutoTweetUpdating = false);
    }
  }

  Future<void> _startInitialReanalysis() async {
    if (_initialReanalysisStarted || widget.initialFrontImage == null) return;
    _initialReanalysisStarted = true;
    final notifier = context.read<SakeScanNotifier>();
    _resetAnalysisRecordDraft();
    await notifier.submitFront(widget.initialFrontImage!);
    if (!mounted) return;
    if (notifier.currentState.status == SakeScanViewStatus.backScanning) {
      final backImage = widget.initialBackImage;
      if (backImage != null && await backImage.exists()) {
        await notifier.submitBack(backImage);
      } else {
        unawaited(_initializeCamera());
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focusRingTimer?.cancel();
    _recordImpressionController.dispose();
    final controller = _cameraController;
    _cameraController = null;
    if (controller != null) unawaited(controller.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      final controller = _cameraController;
      _cameraController = null;
      if (controller != null) unawaited(controller.dispose());
      if (mounted) setState(() {});
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_initializeCamera());
    }
  }

  Future<void> _initializeCamera() async {
    if (_initializingCamera || _cameraController != null || !mounted) return;
    _initializingCamera = true;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException('CameraUnavailable', 'No camera is available');
      }
      _availableCameras = cameras;
      final closeUpCamera = selectCloseUpSakeScanCamera(cameras);
      final description = _isCloseUpMode && closeUpCamera != null
          ? closeUpCamera
          : selectPreferredSakeScanCamera(cameras);
      await _openCamera(description);
    } on CameraException catch (error) {
      _reportCameraInitializationError(error);
    } finally {
      _initializingCamera = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _openCamera(CameraDescription description) async {
    final previousController = _cameraController;
    _cameraController = null;
    _focusRingTimer?.cancel();
    _focusRingPosition = null;
    if (mounted) setState(() {});
    if (previousController != null) await previousController.dispose();

    final controller = CameraController(
      description,
      ResolutionPreset.max,
      enableAudio: false,
    );
    try {
      await controller.initialize();
      var minZoomLevel = 1.0;
      var maxZoomLevel = 1.0;
      try {
        minZoomLevel = await controller.getMinZoomLevel();
        // 端末によっては非常に大きい倍率（例: 50x以上）が返るため、
        // スライダーの低倍率域が使いにくくならないよう10xまでにする。
        maxZoomLevel = (await controller.getMaxZoomLevel()).clamp(1.0, 10.0);
      } on CameraException {
        // ズーム取得非対応の端末では等倍のまま利用する。
      }
      if (!mounted) {
        await controller.dispose();
        return;
      }
      _cameraController = controller;
      _isCloseUpMode = description.lensType == CameraLensType.ultraWide;
      _minZoomLevel = minZoomLevel;
      _maxZoomLevel = maxZoomLevel;
      _currentZoomLevel = clampSakeScanZoomLevel(
        requestedZoomLevel: 1,
        minZoomLevel: minZoomLevel,
        maxZoomLevel: maxZoomLevel,
      );
      _zoomLevelAtScaleStart = _currentZoomLevel;
      setState(() {});
    } on CameraException {
      await controller.dispose();
      rethrow;
    }
  }

  Future<void> _toggleCloseUpMode() async {
    if (_initializingCamera || _capturing) return;
    final currentDescription = _cameraController?.description;
    if (currentDescription == null) return;
    final targetDescription = _isCloseUpMode
        ? selectPreferredSakeScanCamera(_availableCameras)
        : selectCloseUpSakeScanCamera(_availableCameras);
    if (targetDescription == null ||
        targetDescription.name == currentDescription.name) {
      return;
    }

    _initializingCamera = true;
    try {
      await _openCamera(targetDescription);
      await HapticFeedback.selectionClick();
    } on CameraException catch (error) {
      try {
        await _openCamera(currentDescription);
      } on CameraException {
        _reportCameraInitializationError(error);
      }
    } finally {
      _initializingCamera = false;
      if (mounted) setState(() {});
    }
  }

  void _reportCameraInitializationError(CameraException error) {
    if (!mounted) return;
    final permissionDenied = <String>{
      'CameraAccessDenied',
      'CameraAccessDeniedWithoutPrompt',
      'CameraAccessRestricted',
    }.contains(error.code);
    context.read<SakeScanNotifier>().reportCameraError(
      SakeScanException(
        kind: permissionDenied
            ? SakeScanErrorKind.cameraPermission
            : SakeScanErrorKind.unknown,
        message: error.description ?? error.code,
      ),
    );
  }

  Future<void> _capture() async {
    AppAnalytics.instance.event('scan', 'camera');
    final controller = _cameraController;
    final scanState = context.read<SakeScanNotifier>().currentState;
    if (_capturing ||
        scanState.isSubmitting ||
        controller == null ||
        !controller.value.isInitialized ||
        controller.value.isTakingPicture) {
      return;
    }
    _capturing = true;
    if (mounted) setState(() {});
    try {
      final captured = await controller.takePicture();
      // 補助枠は表示のみ。枠による切り取りをせず、撮影画像全体を渡す。
      final file = File(captured.path);
      await _saveCapturedImageToGallery(file);
      if (!mounted) return;
      await HapticFeedback.mediumImpact();
      await _submitImage(file);
    } on CameraException catch (error) {
      if (!mounted) return;
      context.read<SakeScanNotifier>().reportCameraError(
        SakeScanException(
          kind: SakeScanErrorKind.unknown,
          message: error.description ?? error.code,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      context.read<SakeScanNotifier>().reportCameraError(
        SakeScanException(
          kind: SakeScanErrorKind.compression,
          message: error.toString(),
        ),
      );
    } finally {
      _capturing = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _saveCapturedImageToGallery(File image) async {
    try {
      final result = await ImageGallerySaverPlus.saveFile(image.path);
      if (result is Map && result['isSuccess'] == true) {
        logger.info('撮影したラベル画像を写真ライブラリに保存しました');
        return;
      }
      logger.warning('撮影したラベル画像の写真ライブラリへの保存に失敗しました: $result');
    } catch (error, stackTrace) {
      logger.warning('撮影したラベル画像の写真ライブラリへの保存に失敗しました: $error');
      logger.info(stackTrace.toString());
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.uiText('写真ライブラリに保存できませんでした。端末の設定で写真への追加を許可してください。解析は続けます。'),
        ),
      ),
    );
  }

  Future<void> _pickFromGallery() async {
    AppAnalytics.instance.event('scan', 'gallery');
    final scanState = context.read<SakeScanNotifier>().currentState;
    if (_capturing || scanState.isSubmitting) return;
    _capturing = true;
    if (mounted) setState(() {});
    try {
      final file = await CustomImagePicker.pickImage(
        source: ImageSource.gallery,
      );
      if (file == null || !mounted) return;
      await HapticFeedback.selectionClick();
      await _submitImage(file);
    } on PlatformException catch (error) {
      if (!mounted) return;
      context.read<SakeScanNotifier>().reportCameraError(
        SakeScanException(
          kind: SakeScanErrorKind.unknown,
          message: error.message ?? error.code,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      context.read<SakeScanNotifier>().reportCameraError(
        SakeScanException(
          kind: SakeScanErrorKind.compression,
          message: error.toString(),
        ),
      );
    } finally {
      _capturing = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _focusAt(
    Offset tapPosition, {
    required Size viewportSize,
    required Size previewSize,
  }) async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    final supportsFocus = controller.value.focusPointSupported;
    final supportsExposure = controller.value.exposurePointSupported;
    if (!supportsFocus && !supportsExposure) return;

    final point = normalizeCameraPreviewPoint(
      tapPosition: tapPosition,
      viewportSize: viewportSize,
      previewSize: previewSize,
    );
    _showFocusRing(tapPosition);
    try {
      if (supportsFocus) {
        await controller.setFocusPoint(point);
      }
      if (supportsExposure) {
        await controller.setExposurePoint(point);
      }
    } on CameraException {
      // 端末が実行時にポイント指定を拒否しても、スキャン自体は継続する。
    }
  }

  void _showFocusRing(Offset position) {
    _focusRingTimer?.cancel();
    _focusRingPosition = position;
    if (mounted) setState(() {});
    _focusRingTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _focusRingPosition = null);
    });
  }

  Future<void> _setZoomLevel(double requestedZoomLevel) async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    final zoomLevel = clampSakeScanZoomLevel(
      requestedZoomLevel: requestedZoomLevel,
      minZoomLevel: _minZoomLevel,
      maxZoomLevel: _maxZoomLevel,
    );
    if ((zoomLevel - _currentZoomLevel).abs() < 0.01) return;

    final previousZoomLevel = _currentZoomLevel;
    _currentZoomLevel = zoomLevel;
    if (mounted) setState(() {});
    try {
      await controller.setZoomLevel(zoomLevel);
    } on CameraException {
      if (!mounted || controller != _cameraController) return;
      if ((_currentZoomLevel - zoomLevel).abs() < 0.01) {
        setState(() => _currentZoomLevel = previousZoomLevel);
      }
    }
  }

  void _closeScan(SakeScanState state) {
    context.read<SakeScanNotifier>().cancelDiagnostics(
      AnalysisReason.userCancel,
    );
    Navigator.of(context).maybePop<Sake>(state.savedSake ?? state.sake);
  }

  void _resetAnalysisRecordDraft() {
    final existing = widget.reassignTarget;
    _recordBaseMemo = existing?.impression ?? '';
    _recordImpressionController.text = _recordBaseMemo;
    setState(() {
      _recordMemoEdited = false;
      _recordTagsEdited = false;
      _scanAnswers = ScanRecordAnswers();
      _questionsDone = false;
      _locationInteracted = false;
      _recordPlace = existing?.drinkingPlace;
      _recordTags = {...?existing?.userTags};
      _recordDirty = false;
      _recordSaved = false;
      _recordSaving = false;
      _recordSaveError = null;
    });
  }

  void _updateQuestionDraft() {
    final memo = _scanAnswers.memo;
    _recordImpressionController.text = [
      if (_recordBaseMemo.trim().isNotEmpty) _recordBaseMemo,
      if (memo.isNotEmpty) memo,
    ].join('\n');
    if (memo.isNotEmpty) _markRecordDirty();
  }

  Future<void> _startCandidateAnalysis() async {
    final notifier = context.read<SakeScanNotifier>();
    // 候補確定後も記録画面に留まり、感想と公開設定を確認してから進む。
    await notifier.confirmCandidate();
  }

  Future<void> _openRecordPlacePicker() async {
    AppAnalytics.instance.event('scan', 'place');
    FocusScope.of(context).unfocus();
    final place = await PlacePickerSheet.show(
      context,
      initialPlace: _recordPlace?.displayName ?? '',
    );
    if (!mounted || place == null || place.displayName.trim().isEmpty) return;
    setState(() {
      _recordPlace = place;
      _recordDirty = true;
      _recordSaved = false;
      _recordSaveError = null;
    });
  }

  void _markRecordDirty() {
    _recordMemoEdited = true;
    if (_recordDirty && !_recordSaved && _recordSaveError == null) return;
    setState(() {
      _recordDirty = true;
      _recordSaved = false;
      _recordSaveError = null;
    });
  }

  Future<bool> _saveAnalysisRecord(SakeScanState state) async {
    if (_recordSaving) return false;
    final saved = state.savedSake;
    if (saved == null || saved.savedId == null || saved.savedId!.isEmpty) {
      setState(() => _recordSaveError = '記録を準備しています。少し待ってから保存してください。');
      return false;
    }
    setState(() {
      _recordSaving = true;
      _recordSaveError = null;
    });
    try {
      final stampSession = await SakeStampAwardSession.prepare(context);
      if (!mounted) return false;
      final placeName = _recordPlace?.displayName.trim();
      final savedNotifier = context.read<SavedSakeNotifier>();
      final latest = savedNotifier.savedSakes.firstWhere(
        (item) => item.savedId == saved.savedId,
        orElse: () => saved,
      );
      final updated = latest.copyWith(
        impression: _recordMemoEdited
            ? _recordImpressionController.text.trim()
            : latest.impression,
        place: placeName == null || placeName.isEmpty
            ? latest.place
            : placeName,
        drinkingPlace: _recordPlace ?? latest.drinkingPlace,
        userTags: _recordTagsEdited ? _recordTags.toList() : latest.userTags,
        isPublic: _shareToTimeline,
      );
      await savedNotifier.updateSavedSake(updated);
      if (saved.isPublic != _shareToTimeline) {
        final visibilityUpdated = await savedNotifier.updateTimelineVisibility(
          savedId: saved.savedId!,
          isPublic: _shareToTimeline,
          timelineComment: saved.timelineComment,
        );
        if (!visibilityUpdated) {
          throw StateError('タイムライン公開設定を保存できませんでした');
        }
      }
      if (!mounted) return false;
      final stored = savedNotifier.savedSakes.firstWhere(
        (item) => item.savedId == saved.savedId,
        orElse: () => updated,
      );
      context.read<SakeScanNotifier>().updateSavedRecord(stored);
      setState(() {
        _recordDirty = false;
        _recordSaved = true;
      });
      await stampSession?.record(context, stored);
      return true;
    } catch (_) {
      if (mounted) setState(() => _recordSaveError = '記録を保存できませんでした。');
      return false;
    } finally {
      if (mounted) setState(() => _recordSaving = false);
    }
  }

  Future<void> _openAnalyzedDetail(SakeScanState state) async {
    if (_openingDetail ||
        _recordSaving ||
        _isAutoTweetUpdating ||
        _isTimelineShareUpdating)
      return;
    setState(() {
      _openingDetail = true;
      _xPostError = null;
    });
    try {
      await _openAnalyzedDetailAndPost(state);
    } on SavedSakeXPostException catch (error) {
      if (mounted) setState(() => _xPostError = error.message);
    } catch (_) {
      if (mounted) setState(() => _xPostError = '記録を保存できませんでした。もう一度お試しください。');
    } finally {
      if (mounted) setState(() => _openingDetail = false);
    }
  }

  Future<void> _postScanToX(Sake sake) async {
    AppAnalytics.instance.event('scan', 'x_post', kind: 'start');
    if (!_autoTweetEnabled) return;
    final savedId = sake.savedId;
    if (savedId == null ||
        savedId.isEmpty ||
        context.read<AuthRepository>().currentUser == null) {
      throw const SavedSakeXPostException('Xに投稿するにはログインとお酒の保存が必要です。');
    }
    final repository = context.read<SakeScanRepository>();
    final savedNotifier = context.read<SavedSakeNotifier>();
    final sakeId = sake.sakeId;
    if (sakeId != null && sakeId > 0) {
      var overview = await repository.fetchOverview(sakeId);
      if (!mounted) return;
      final lensStatus = overview.lensDetailAnalysisStatus;
      if (lensStatus == 'idle' || lensStatus == 'running') {
        if (repository is! LensDetailAnalysisRepository) {
          throw const SavedSakeXPostException('解析結果を準備できませんでした。もう一度お試しください。');
        }
        final analysisRepository = repository as LensDetailAnalysisRepository;
        var status = await analysisRepository.startLensDetailAnalysis(sakeId);
        final deadline = DateTime.now().add(const Duration(minutes: 16));
        while (status == 'running' && DateTime.now().isBefore(deadline)) {
          await Future<void>.delayed(const Duration(seconds: 3));
          if (!mounted) return;
          status = await analysisRepository.fetchLensDetailAnalysisStatus(
            sakeId,
          );
        }
        if (!mounted) return;
        if (status != 'completed' && status != 'partial') {
          throw const SavedSakeXPostException(
            '解析結果を取得できませんでした。再試行するか、X投稿のチェックを外して詳細へ進んでください。',
          );
        }
        overview = await repository.fetchOverview(sakeId);
      }
      final deadline = DateTime.now().add(const Duration(seconds: 90));
      while ((overview.sake.description?.trim().isEmpty ?? true) &&
          overview.masterEnrichmentPending &&
          DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(seconds: 3));
        if (!mounted) return;
        overview = await repository.fetchOverview(sakeId);
      }
      if (!mounted) return;
      if (overview.sake.description?.trim().isEmpty ?? true) {
        throw const SavedSakeXPostException(
          '味わいの説明をまだ取得できていません。再試行するか、X投稿のチェックを外して詳細へ進んでください。',
        );
      }
      await savedNotifier.updateSavedSakeWithInfo(savedId, overview.sake);
      if (!mounted) return;
    }
    final synced = await context
        .read<SavedSakeNotifier>()
        .syncSavedSakeToServer(savedId, force: true);
    if (synced == null || !mounted) {
      throw const SavedSakeXPostException('写真の保存が完了していません。もう一度お試しください。');
    }
    await context.read<SavedSakeSyncRepository>().postSavedSakeToX(savedId);
  }

  Future<void> _openAnalyzedDetailAndPost(SakeScanState state) async {
    AppAnalytics.instance.event('scan', 'detail');
    FocusScope.of(context).unfocus();
    if (_recordDirty) {
      final saved = await _saveAnalysisRecord(state);
      if (!saved || !mounted) return;
    }
    var currentState = context.read<SakeScanNotifier>().currentState;
    var sake = currentState.savedSake ?? currentState.sake;
    if (sake == null) return;
    if (widget.reassignTarget != null) {
      await _postScanToX(sake);
      if (!mounted) return;
      Navigator.of(context).pop<Sake>(sake);
      return;
    }
    final savedId = sake.savedId;
    final place = _recordPlace;
    final user = context.read<AuthRepository>().currentUser;
    if (savedId != null && savedId.isNotEmpty && user != null && _recordSaved) {
      setState(() => _recordSaving = true);
      try {
        final savedNotifier = context.read<SavedSakeNotifier>();
        final latest = savedNotifier.savedSakes.firstWhere(
          (item) => item.savedId == savedId,
          orElse: () => sake!,
        );
        final synced = latest.syncStatus == SavedSakeSyncStatus.serverSynced
            ? latest
            : await savedNotifier.syncSavedSakeToServer(savedId, force: true);
        if (synced != null && place?.providerPlaceId != null && mounted) {
          unawaited(
            _syncAnalysisPlace(
              savedNotifier: savedNotifier,
              repository: context.read<PlaceMapRepository>(),
              savedId: savedId,
              synced: synced,
              place: place!,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _recordSaving = false);
      }
      if (!mounted) return;
      currentState = context.read<SakeScanNotifier>().currentState;
      sake = currentState.savedSake ?? currentState.sake;
      if (sake == null) return;
    }
    await _postScanToX(sake);
    if (!mounted) return;
    final detailPage = (sake.sakeId ?? 0) > 0
        ? SakeMasterDetailPage(
            stampScanSakeId: sake.sakeId,
            offerScanQuestions: !_questionsDone && _scanAnswers.drank == null,
            venueSake: VenueSake(
              sakeId: sake.sakeId,
              name: sake.name ?? '',
              brewery: sake.brewery,
              type: sake.type,
              recordCount: 0,
              primaryImageUrl: sake.primaryImageUrl,
              thumbnailImageUrl: sake.thumbnailImageUrl,
            ),
          )
        : SavedSakeDetailPage.forSake(sake);
    await Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: (_) => detailPage));
  }

  Future<void> _syncAnalysisPlace({
    required SavedSakeNotifier savedNotifier,
    required PlaceMapRepository repository,
    required String savedId,
    required Sake synced,
    required DrinkingPlace place,
  }) async {
    try {
      final result = await repository.savePlace(savedId: savedId, place: place);
      if (result == null) return;
      final withPlace = synced.copyWith(
        place: result.drinkingPlace.displayName,
        drinkingPlace: result.drinkingPlace,
      );
      await savedNotifier.updateSavedSake(withPlace);
      if (mounted) {
        context.read<SakeScanNotifier>().updateSavedRecord(withPlace);
      }
    } catch (error, stackTrace) {
      logger.warning('解析画面での場所登録に失敗しましたが詳細表示を続行します: $error');
      logger.info(stackTrace.toString());
    }
  }

  Future<void> _submitImage(File file) async {
    if (_isMenuCapture) {
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute(
          builder: (_) => AnalyticsScreen(
            name: 'menu',
            child: MenuSearchPage.wrapped(initialImage: file),
          ),
        ),
      );
      return;
    }
    final notifier = context.read<SakeScanNotifier>();
    final state = notifier.currentState;
    final shouldSubmitBack =
        state.status == SakeScanViewStatus.backScanning ||
        (state.status == SakeScanViewStatus.error && state.frontImage != null);
    if (shouldSubmitBack) {
      await notifier.submitBack(file);
    } else {
      _resetAnalysisRecordDraft();
      await notifier.submitFront(file);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SakeScanState>();
    final confirmedId = (state.savedSake ?? state.sake)?.sakeId;
    final stampKey =
        '${state.scanSessionId ?? state.frontImage?.path}:$confirmedId';
    if (state.status == SakeScanViewStatus.completed &&
        state.frontImage != null &&
        confirmedId != null &&
        confirmedId > 0 &&
        _stampAttemptKey != stampKey) {
      _stampAttemptKey = stampKey;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final current = context.read<SakeScanNotifier>().currentState;
        if (current.status != SakeScanViewStatus.completed ||
            (current.savedSake ?? current.sake)?.sakeId != confirmedId ||
            current.frontImage?.path != state.frontImage?.path ||
            current.scanSessionId != state.scanSessionId) {
          return;
        }
        final session = await SakeStampAwardSession.prepare(context);
        if (session != null && context.mounted) {
          await session.confirmedLabel(context, confirmedId);
        }
      });
    }

    if (state.status == SakeScanViewStatus.nonSake && !_nonSakeDialogOpen) {
      _nonSakeDialogOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => AlertDialog(
            title: Text(context.uiText('日本酒じゃないじゃーん！')),
            content: Text(context.uiText('日本酒のラベルを撮影してね。')),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(context.uiText('閉じる')),
              ),
            ],
          ),
        );
        if (!mounted) return;
        _resetAnalysisRecordDraft();
        context.read<SakeScanNotifier>().retry();
        _nonSakeDialogOpen = false;
      });
    }
    if (state.status == SakeScanViewStatus.error &&
        state.error?.statusCode == 429 &&
        !_limitDialogOpen) {
      _limitDialogOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final daily = state.error?.kind == SakeScanErrorKind.dailyLimit;
        final busy = state.error?.kind == SakeScanErrorKind.analysisBusy;
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(
              daily
                  ? '1日の解析上限に達しました'
                  : busy
                  ? '解析中です'
                  : 'しばらくお待ちください',
            ),
            content: Text(_errorText(state.error)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(context.uiText('閉じる')),
              ),
            ],
          ),
        );
        if (!mounted) return;
        context.read<SakeScanNotifier>().retry();
        _limitDialogOpen = false;
      });
    }
    if (state.status == SakeScanViewStatus.error &&
        state.error?.kind == SakeScanErrorKind.faceDetected &&
        !_faceDialogOpen) {
      _faceDialogOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => AlertDialog(
            title: Text(context.uiText('人の顔が検出されました')),
            content: Text(context.uiText('顔が写らないように撮影してください。')),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(context.uiText('閉じる')),
              ),
            ],
          ),
        );
        if (!mounted) return;
        _resetAnalysisRecordDraft();
        context.read<SakeScanNotifier>().retry();
        _faceDialogOpen = false;
        unawaited(_initializeCamera());
      });
    }
    final holdCandidates =
        state.status == SakeScanViewStatus.confirmingCandidate &&
        _locationInteracted &&
        !_questionsDone;
    final bottomPanelKey = switch (state.status) {
      SakeScanViewStatus.searchingFront ||
      SakeScanViewStatus.searchingBack ||
      SakeScanViewStatus.identifyingFallback => const ValueKey<String>(
        'matching-location',
      ),
      SakeScanViewStatus.confirmingCandidate when holdCandidates =>
        const ValueKey<String>('matching-location'),
      SakeScanViewStatus.loadingOverview ||
      SakeScanViewStatus.loadingDetails ||
      SakeScanViewStatus.completed => const ValueKey<String>('analysis-record'),
      _ => ValueKey<SakeScanViewStatus>(state.status),
    };
    if (state.status == SakeScanViewStatus.backScanning &&
        state.backLabelReason != null &&
        (state.scanSessionId ?? state.frontImage?.path) !=
            _promptedBackLabelSessionId) {
      _promptedBackLabelSessionId =
          state.scanSessionId ?? state.frontImage?.path;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_showBackLabelPrompt(state.backLabelReason!));
      });
    }
    return AnalyticsScreen(
      name: 'scan',
      child: Scaffold(
        backgroundColor: const Color(0xFF0A1428),
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildCameraSurface(state),
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.black54,
                        Colors.transparent,
                        Colors.transparent,
                        Colors.black54,
                      ],
                      stops: <double>[0, 0.22, 0.62, 1],
                    ),
                  ),
                ),
              ),
              if (_showCaptureGuide &&
                  _captureGuideSettingsReady &&
                  (state.status == SakeScanViewStatus.frontScanning ||
                      state.status == SakeScanViewStatus.backScanning))
                Positioned.fill(
                  child: IgnorePointer(
                    child: LabelCaptureGuide(
                      isBackLabel:
                          _isMenuCapture ||
                          state.status == SakeScanViewStatus.backScanning,
                    ),
                  ),
                ),
              if (state.status == SakeScanViewStatus.frontScanning ||
                  state.status == SakeScanViewStatus.backScanning)
                _buildCameraHeader(state),
              Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: KeyedSubtree(
                    key: bottomPanelKey,
                    child: _buildBottomPanel(state),
                  ),
                ),
              ),
              if (state.status == SakeScanViewStatus.searchingFront &&
                  state.lensPreviewTitles.isNotEmpty)
                Positioned(
                  top: 64,
                  left: 20,
                  right: 20,
                  child: LensProgressToasts(titles: state.lensPreviewTitles),
                ),
              Positioned(
                top: 8,
                left: 8,
                child: IconButton(
                  onPressed: () => _closeScan(state),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close_rounded),
                  style: IconButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.black54,
                  ),
                ),
              ),
              if (state.status == SakeScanViewStatus.frontScanning &&
                  widget.reassignTarget == null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: TextButton.icon(
                    onPressed: _capturing || state.isSubmitting
                        ? null
                        : () {
                            AppAnalytics.instance.event('scan', 'menu_switch');
                            setState(() => _isMenuCapture = !_isMenuCapture);
                          },
                    icon: Icon(
                      _isMenuCapture
                          ? Icons.wine_bar_outlined
                          : Icons.menu_book,
                      size: 18,
                    ),
                    label: Text(
                      _isMenuCapture
                          ? context.l10n.labelSearchMode
                          : context.l10n.menuSearchPageTitle,
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      disabledForegroundColor: Colors.white54,
                      backgroundColor: Colors.black54,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showBackLabelPrompt(SakeScanBackLabelReason reason) async {
    final message = switch (reason) {
      SakeScanBackLabelReason.ocrUnreadable =>
        context.l10n.scanBackPromptOcrUnreadable,
      SakeScanBackLabelReason.noCatalogMatch =>
        context.l10n.scanBackPromptNoCatalogMatch,
      SakeScanBackLabelReason.lowConfidence =>
        context.l10n.scanBackPromptLowConfidence,
    };
    final action = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.scanBackPromptTitle),
        content: Text(message),
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop('back'),
                child: Text(context.l10n.scanBackPromptAction),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.of(dialogContext).pop('retry'),
                child: Text(context.uiText('この写真でもう一度探す')),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop('retake'),
                child: Text(context.l10n.scanRetakeFrontAction),
              ),
            ],
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (action == 'retry') {
      final notifier = context.read<SakeScanNotifier>();
      final image = notifier.currentState.frontImage;
      if (image != null) {
        _promptedBackLabelSessionId = null;
        await notifier.submitFront(image);
      }
    } else if (action == 'retake') {
      _promptedBackLabelSessionId = null;
      context.read<SakeScanNotifier>().retakeFrontLabel();
    }
  }

  Widget _buildBottomPanel(SakeScanState state) {
    return switch (state.status) {
      SakeScanViewStatus.frontScanning ||
      SakeScanViewStatus.backScanning => _buildCaptureControls(state),
      SakeScanViewStatus.searchingFront || SakeScanViewStatus.searchingBack =>
        _buildMatchingQuestions(context.l10n.searchingLabel),
      SakeScanViewStatus.nonSake => const SizedBox.shrink(),
      SakeScanViewStatus.confirmingCandidate =>
        _locationInteracted && !_questionsDone
            ? _buildMatchingQuestions('照合できました。準備ができたら次へ', ready: true)
            : _buildCandidates(state),
      SakeScanViewStatus.loadingOverview => _buildAnalysisRecordPanel(state),
      SakeScanViewStatus.identifyingFallback => _buildMatchingQuestions(
        '候補を絞りきれなかったため、表・裏ラベルを詳しく解析しています…',
      ),
      SakeScanViewStatus.loadingDetails => _buildAnalysisRecordPanel(state),
      SakeScanViewStatus.completed => _buildAnalysisRecordPanel(state),
      SakeScanViewStatus.error => _buildError(state),
    };
  }

  Widget _buildCameraSurface(SakeScanState state) {
    final capturedImage = switch (state.status) {
      SakeScanViewStatus.frontScanning ||
      SakeScanViewStatus.backScanning => null,
      _ => state.backImage ?? state.frontImage,
    };
    if (capturedImage != null) {
      return Image.file(
        capturedImage,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.black),
      );
    }

    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFFFFD54F)),
        ),
      );
    }
    final previewSize = controller.value.previewSize;
    if (previewSize == null) {
      return const ColoredBox(color: Colors.black);
    }
    final displayedPreviewSize = Size(previewSize.height, previewSize.width);
    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        children: [
          LayoutBuilder(
            builder: (context, constraints) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) => unawaited(
                _focusAt(
                  details.localPosition,
                  viewportSize: constraints.biggest,
                  previewSize: displayedPreviewSize,
                ),
              ),
              onScaleStart: (_) {
                _zoomLevelAtScaleStart = _currentZoomLevel;
              },
              onScaleUpdate: (details) {
                if (details.pointerCount != 2) return;
                unawaited(
                  _setZoomLevel(_zoomLevelAtScaleStart * details.scale),
                );
              },
              child: ClipRect(
                child: FittedBox(
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  child: SizedBox.fromSize(
                    size: displayedPreviewSize,
                    child: CameraPreview(controller),
                  ),
                ),
              ),
            ),
          ),
          if (_focusRingPosition != null)
            Positioned(
              left: _focusRingPosition!.dx - 24,
              top: _focusRingPosition!.dy - 24,
              child: const IgnorePointer(child: _CameraFocusRing()),
            ),
        ],
      ),
    );
  }

  Widget _buildCameraHeader(SakeScanState state) {
    final isBack = state.status == SakeScanViewStatus.backScanning;
    return Positioned(
      top: 64,
      left: 20,
      right: 20,
      child: Column(
        children: [
          Text(
            _isMenuCapture
                ? context.l10n.menuCaptureTitle
                : isBack
                ? context.l10n.backLabelScanTitle
                : context.l10n.frontLabelScanTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _isMenuCapture
                ? context.l10n.menuCaptureDescription
                : isBack
                ? context.l10n.backLabelScanDescription
                : context.l10n.frontLabelScanDescription,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildCaptureControls(SakeScanState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton.icon(
            onPressed: _captureGuideSettingsReady && !_savingCaptureGuideSetting
                ? () => unawaited(_toggleCaptureGuide())
                : null,
            icon: Icon(
              _showCaptureGuide
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 18,
            ),
            label: Text(
              _showCaptureGuide
                  ? context.l10n.hideCaptureGuide
                  : context.l10n.showCaptureGuide,
            ),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.white54,
              backgroundColor: Colors.black54,
              minimumSize: const Size(0, 48),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 76,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (selectCloseUpSakeScanCamera(_availableCameras) != null)
                  Positioned(
                    left: 0,
                    child: _CameraCloseUpButton(
                      label: context.l10n.closeUpMode,
                      selected: _isCloseUpMode,
                      onPressed:
                          _initializingCamera ||
                              _capturing ||
                              state.isSubmitting
                          ? null
                          : () => unawaited(_toggleCloseUpMode()),
                    ),
                  ),
                Semantics(
                  button: true,
                  label: _isMenuCapture
                      ? context.l10n.menuCaptureTitle
                      : context.l10n.captureLabel,
                  child: SizedBox.square(
                    dimension: 76,
                    child: FilledButton(
                      onPressed:
                          _capturing ||
                              state.isSubmitting ||
                              _cameraController == null ||
                              !_cameraController!.value.isInitialized
                          ? null
                          : _capture,
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(
                          side: BorderSide(color: Colors.white, width: 4),
                        ),
                        backgroundColor: const Color(0xFFFFD54F),
                        foregroundColor: const Color(0xFF1D3567),
                      ),
                      child: const Icon(Icons.camera_alt_rounded, size: 34),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  child: Semantics(
                    button: true,
                    label: context.l10n.selectFromPhotoLibrary,
                    child: SizedBox.square(
                      dimension: 52,
                      child: IconButton.filledTonal(
                        onPressed: _capturing || state.isSubmitting
                            ? null
                            : _pickFromGallery,
                        tooltip: context.l10n.selectFromPhotoLibrary,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF1D3567),
                          disabledBackgroundColor: Colors.white38,
                          shape: const CircleBorder(
                            side: BorderSide(color: Colors.white70, width: 2),
                          ),
                        ),
                        icon: const Icon(Icons.photo_library_rounded, size: 27),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCandidates(SakeScanState state) {
    final candidate = state.selectedCandidate;
    if (candidate == null) return _buildError(state);
    return _BottomCard(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.68,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.whichSakeCandidate,
              style: const TextStyle(
                color: Color(0xFF1D3567),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE1E5EB)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Scrollbar(
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: state.candidates.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, index) {
                        final item = state.candidates[index];
                        final selected = index == state.selectedCandidateIndex;
                        final brewery = item.brewery?.trim();
                        final type = item.type?.trim();
                        final labelHint = item.labelHint?.trim();
                        final hasImage = _hasCandidateImage(item.imageUrl);
                        return Material(
                          color: selected
                              ? const Color(0xFFFFF8ED)
                              : Colors.white,
                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: selected ? 8 : 4,
                            ),
                            leading: _ScanCandidateThumbnail(
                              imageUrl: item.imageUrl,
                            ),
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SakeScanCandidateOrigin(candidate: item),
                                const SizedBox(height: 4),
                                Text(
                                  item.displayProductName,
                                  maxLines: null,
                                  overflow: TextOverflow.visible,
                                  style: const TextStyle(
                                    color: Color(0xFF1D3567),
                                    fontSize: 14,
                                    height: 1.28,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            subtitle:
                                (brewery == null || brewery.isEmpty) &&
                                    (type == null || type.isEmpty) &&
                                    (labelHint == null || labelHint.isEmpty) &&
                                    hasImage &&
                                    !item.officiallyVerified
                                ? null
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (brewery != null && brewery.isNotEmpty)
                                        Text(
                                          brewery,
                                          maxLines: null,
                                          style: const TextStyle(
                                            color: Color(0xFF4B5565),
                                            fontSize: 12,
                                            height: 1.25,
                                          ),
                                        ),
                                      if (type != null && type.isNotEmpty)
                                        Text(
                                          type,
                                          maxLines: null,
                                          style: const TextStyle(
                                            color: Color(0xFF697386),
                                            fontSize: 11,
                                            height: 1.25,
                                          ),
                                        ),
                                      if (labelHint != null &&
                                          labelHint.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          '照合元の商品名：$labelHint',
                                          maxLines: null,
                                          style: const TextStyle(
                                            color: Color(0xFF76521C),
                                            fontSize: 10.5,
                                            height: 1.25,
                                          ),
                                        ),
                                      ],
                                      if (!hasImage)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 3,
                                          ),
                                          child: Text(
                                            context.uiText('商品画像なし'),
                                            style: const TextStyle(
                                              color: Color(0xFFB45309),
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      if (item.officiallyVerified &&
                                          !item.isLensDiscovery)
                                        Text(
                                          context.l10n.officiallyVerified,
                                          style: const TextStyle(
                                            color: Color(0xFF2E7D32),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                    ],
                                  ),
                            trailing: Icon(
                              selected
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: selected
                                  ? const Color(0xFFFF7A1A)
                                  : const Color(0xFF697386),
                            ),
                            onTap: state.isSubmitting
                                ? null
                                : () {
                                    context
                                        .read<SakeScanNotifier>()
                                        .selectCandidate(index);
                                    unawaited(HapticFeedback.selectionClick());
                                  },
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: state.isSubmitting
                  ? null
                  : () {
                      unawaited(HapticFeedback.selectionClick());
                      unawaited(_startCandidateAnalysis());
                    },
              icon: const Icon(Icons.check_circle_outline),
              label: Text(context.l10n.yesThisSake),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFFD54F),
                foregroundColor: const Color(0xFF1D3567),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
            const SizedBox(height: 4),
            if (state.backImage != null) ...[
              OutlinedButton.icon(
                onPressed: state.isSubmitting
                    ? null
                    : () => unawaited(
                        context
                            .read<SakeScanNotifier>()
                            .identifyFallbackCandidates(),
                      ),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: Text(context.l10n.searchCandidatesWithAi),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF7A1A),
                  side: const BorderSide(color: Color(0xFFFF7A1A)),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.searchCandidatesWithAiDescription,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF697386), fontSize: 12),
              ),
              const SizedBox(height: 2),
            ],
            TextButton.icon(
              onPressed: state.isSubmitting
                  ? null
                  : () => unawaited(
                      context.read<SakeScanNotifier>().rejectCandidates(),
                    ),
              icon: const Icon(Icons.flip_camera_ios_outlined),
              label: Text(
                state.backImage == null
                    ? context.l10n.wrongTakeBackLabel
                    : context.l10n.wrongRetakeBackLabel,
              ),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF1D3567),
              ),
            ),
            TextButton.icon(
              onPressed: state.isSubmitting
                  ? null
                  : () => Navigator.of(
                      context,
                    ).pop<String>(candidate.canonicalProductName),
              icon: const Icon(Icons.search),
              label: Text(context.uiText('名前から検索する')),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF1D3567),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchingQuestions(String message, {bool ready = false}) {
    return ScanLocationPanel(
      message: message,
      answers: _scanAnswers,
      questionsDone: _questionsDone,
      ready: ready,
      placeName: _recordPlace?.displayName,
      onChanged: _updateQuestionDraft,
      onChoosePlace: () async {
        if (!_locationInteracted) setState(() => _locationInteracted = true);
        await _openRecordPlacePicker();
      },
      onInteraction: () {
        if (!_questionsDone && !_locationInteracted) {
          setState(() => _locationInteracted = true);
        }
      },
      onDone: () => setState(() => _questionsDone = true),
    );
  }

  Widget _buildAnalysisRecordPanel(SakeScanState state) {
    final analysisCompleted = state.status == SakeScanViewStatus.completed;
    final recordReady = state.savedSake != null;
    final showQuestions = !analysisCompleted && !_questionsDone;
    final canSave = recordReady && _recordDirty && !_recordSaving;
    final actionLabel = _recordSaving
        ? '保存中…'
        : analysisCompleted
        ? (_recordDirty ? '記録を保存して詳細へ' : '詳細を見る')
        : _recordSaved && !_recordDirty
        ? '保存済み'
        : recordReady
        ? (_recordSaved ? '記録を更新' : '記録を保存')
        : '記録を準備中…';

    return FractionallySizedBox(
      widthFactor: 1,
      heightFactor: 0.86,
      child: _BottomCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              analysisCompleted ? '回答を確認して、記録できます' : '解析を待つ間に、ひとつだけ',
              style: const TextStyle(
                color: Color(0xFF1D3567),
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              context.uiText('場所や感想、味わいは後からでも追加・変更できます。'),
              style: const TextStyle(color: Color(0xFF697386), fontSize: 12),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Scrollbar(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.only(right: 4, bottom: 12),
                  child: showQuestions
                      ? ScanRecordQuestions(
                          placeName: _recordPlace?.displayName,
                          answers: _scanAnswers,
                          onChanged: _updateQuestionDraft,
                          onChoosePlace: _openRecordPlacePicker,
                          onDone: () => setState(() => _questionsDone = true),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              context.uiText('飲んだ場所・買った場所'),
                              style: const TextStyle(
                                color: Color(0xFF1D3567),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Material(
                              color: const Color(0xFFF7F8FA),
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                onTap: _openRecordPlacePicker,
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 14,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.near_me_outlined,
                                        color: Color(0xFFFF7A1A),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          _recordPlace?.displayName
                                                      .trim()
                                                      .isNotEmpty ==
                                                  true
                                              ? _recordPlace!.displayName.trim()
                                              : '現在地・店舗名から選ぶ',
                                          style: TextStyle(
                                            color: _recordPlace == null
                                                ? const Color(0xFF697386)
                                                : const Color(0xFF1D3567),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right,
                                        color: Color(0xFF697386),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              context.uiText('タグ'),
                              style: const TextStyle(
                                color: Color(0xFF1D3567),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: sake_master.Sake.userMemoTags.map((
                                tag,
                              ) {
                                final selected = _recordTags.contains(tag);
                                return FilterChip(
                                  label: Text(tag),
                                  selected: selected,
                                  selectedColor: const Color(0xFFFFEDD8),
                                  checkmarkColor: const Color(0xFFFF7A1A),
                                  labelStyle: const TextStyle(
                                    color: Color(0xFF1D3567),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  onSelected: (_) {
                                    setState(() {
                                      _recordTagsEdited = true;
                                      if (selected) {
                                        _recordTags.remove(tag);
                                      } else {
                                        _recordTags.add(tag);
                                      }
                                      _recordDirty = true;
                                      _recordSaved = false;
                                      _recordSaveError = null;
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              context.uiText('ひとこと・感想'),
                              style: const TextStyle(
                                color: Color(0xFF1D3567),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _recordImpressionController,
                              onTapOutside: (_) =>
                                  FocusManager.instance.primaryFocus?.unfocus(),
                              maxLength: 200,
                              maxLines: 4,
                              onChanged: (_) => _markRecordDirty(),
                              style: const TextStyle(color: Color(0xFF1D3567)),
                              decoration: InputDecoration(
                                hintText: context.uiText('香りや味、食事との相性を残す'),
                                hintStyle: const TextStyle(
                                  color: Color(0xFF8B96A6),
                                ),
                                filled: true,
                                fillColor: const Color(0xFFF7F8FA),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            if (_recordSaveError != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                _recordSaveError!,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                ),
              ),
            ),
            const Divider(height: 12),
            CheckboxListTile(
              dense: true,
              visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              value: _shareToTimeline,
              onChanged:
                  _isTimelineShareUpdating || _recordSaving || _openingDetail
                  ? null
                  : (value) {
                      if (value != null) {
                        unawaited(_onTimelineShareChanged(value));
                      }
                    },
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: const Color(0xFF1D3567),
              contentPadding: EdgeInsets.zero,
              title: Text(
                context.l10n.shareToTimeline,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                context.l10n.onlyFirstImageShared,
                style: const TextStyle(fontSize: 10, height: 1.2),
              ),
            ),
            CheckboxListTile(
              dense: true,
              visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              value: _autoTweetEnabled,
              onChanged: _isAutoTweetUpdating || _recordSaving || _openingDetail
                  ? null
                  : (value) {
                      if (value != null) {
                        unawaited(_onAutoTweetChanged(value));
                      }
                    },
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: const Color(0xFF1D3567),
              contentPadding: EdgeInsets.zero,
              title: Text(
                context.l10n.scanPostToX,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                context.l10n.scanPostToXDescription,
                style: const TextStyle(fontSize: 10, height: 1.2),
              ),
            ),
            if (_xPostError != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _xPostError!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 11),
                ),
              ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (analysisCompleted)
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFF2E7D32),
                    size: 20,
                  )
                else
                  SizedBox.square(
                    dimension: 20,
                    child: Lottie.asset(
                      'assets/lottie/ai_loading.json',
                      fit: BoxFit.contain,
                      repeat: true,
                    ),
                  ),
                const SizedBox(width: 8),
                Text(
                  analysisCompleted ? '解析完了' : 'AI解析中',
                  style: const TextStyle(
                    color: Color(0xFF1D3567),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed:
                  _recordSaving ||
                      _openingDetail ||
                      _isAutoTweetUpdating ||
                      _isTimelineShareUpdating
                  ? null
                  : analysisCompleted
                  ? () => unawaited(_openAnalyzedDetail(state))
                  : showQuestions
                  ? () => setState(() => _questionsDone = true)
                  : canSave
                  ? () => unawaited(_saveAnalysisRecord(state))
                  : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: const Color(0xFFFFD54F),
                foregroundColor: const Color(0xFF1D3567),
                disabledBackgroundColor: const Color(0xFFE7EAF0),
                disabledForegroundColor: const Color(0xFF697386),
              ),
              child: Text(
                _openingDetail
                    ? (_autoTweetEnabled ? '解析結果を確認してXへ投稿中…' : '保存中…')
                    : showQuestions
                    ? '回答を確認する'
                    : actionLabel,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(SakeScanState state) {
    final atSavedLimit = state.error?.kind == SakeScanErrorKind.savedLimit;
    final canContinueWithBackLabel = state.frontImage != null;
    final faceDetected = state.error?.kind == SakeScanErrorKind.faceDetected;
    return _BottomCard(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.deepOrange, size: 36),
            const SizedBox(height: 10),
            Text(
              _errorText(state.error),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF1D3567), fontSize: 15),
            ),
            const SizedBox(height: 14),
            if (atSavedLimit)
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(context.uiText('閉じる')),
              )
            else if (canContinueWithBackLabel) ...[
              FilledButton.icon(
                onPressed: state.isSubmitting
                    ? null
                    : () {
                        if (faceDetected) {
                          context.read<SakeScanNotifier>().retry();
                          unawaited(_initializeCamera());
                        } else {
                          unawaited(
                            context.read<SakeScanNotifier>().submitFront(
                              state.frontImage!,
                            ),
                          );
                        }
                      },
                icon: Icon(
                  faceDetected ? Icons.camera_alt_outlined : Icons.refresh,
                ),
                label: Text(
                  faceDetected
                      ? context.uiText('表ラベルを撮り直す')
                      : context.uiText('この写真でもう一度探す'),
                ),
              ),
              if (!faceDetected)
                TextButton.icon(
                  onPressed: state.isSubmitting
                      ? null
                      : () => unawaited(
                          context
                              .read<SakeScanNotifier>()
                              .continueWithBackLabelAfterError(),
                        ),
                  icon: const Icon(Icons.flip_camera_ios_outlined),
                  label: Text(
                    state.backImage != null
                        ? context.l10n.reanalyze
                        : context.l10n.scanBackPromptAction,
                  ),
                ),
            ] else
              FilledButton.icon(
                onPressed: state.isSubmitting
                    ? null
                    : () {
                        context.read<SakeScanNotifier>().retry();
                        unawaited(_initializeCamera());
                      },
                icon: const Icon(Icons.refresh),
                label: Text(context.l10n.retryScan),
              ),
          ],
        ),
      ),
    );
  }

  String _errorText(SakeScanException? error) {
    return switch (error?.kind) {
      SakeScanErrorKind.dailyLimit =>
        Localizations.localeOf(context).languageCode == 'en'
            ? 'You have reached today’s analysis limit. Please try again tomorrow.'
            : error!.message,
      SakeScanErrorKind.analysisBusy => context.uiText(
        '前の解析が処理中です。完了してからもう一度お試しください。',
      ),
      SakeScanErrorKind.faceDetected => context.uiText(
        '人の顔が検出されました。顔が写らないように撮影してください。',
      ),
      SakeScanErrorKind.savedLimit => context.uiText(
        '保存酒が上限に達しています。マイページで保存を解除してから、もう一度お試しください。',
      ),
      SakeScanErrorKind.cameraPermission =>
        context.l10n.scanCameraPermissionDenied,
      SakeScanErrorKind.compression => context.l10n.scanErrorCompression,
      SakeScanErrorKind.timeout => context.l10n.scanErrorTimeout,
      SakeScanErrorKind.noCandidates => context.l10n.scanErrorNoCandidates,
      SakeScanErrorKind.sessionExpired => context.l10n.scanErrorSessionExpired,
      SakeScanErrorKind.rateLimited => context.l10n.scanErrorRateLimited,
      SakeScanErrorKind.server => context.l10n.scanErrorServer,
      SakeScanErrorKind.aiAnalysis => context.l10n.scanErrorAi,
      _ => context.l10n.scanErrorGeneric,
    };
  }
}

CameraDescription selectPreferredSakeScanCamera(
  List<CameraDescription> cameras,
) {
  if (cameras.isEmpty) {
    throw StateError('利用可能なカメラがありません');
  }
  final backCameras = cameras
      .where((camera) => camera.lensDirection == CameraLensDirection.back)
      .toList(growable: false);
  if (backCameras.isEmpty) return cameras.first;

  for (final lensType in <CameraLensType>[
    CameraLensType.wide,
    CameraLensType.unknown,
    CameraLensType.ultraWide,
    CameraLensType.telephoto,
  ]) {
    for (final camera in backCameras) {
      if (camera.lensType == lensType) return camera;
    }
  }
  return backCameras.first;
}

CameraDescription? selectCloseUpSakeScanCamera(
  List<CameraDescription> cameras,
) {
  for (final camera in cameras) {
    if (camera.lensDirection == CameraLensDirection.back &&
        camera.lensType == CameraLensType.ultraWide) {
      return camera;
    }
  }
  return null;
}

/// [BoxFit.cover] で切り取られたプレビュー上の座標をカメラの0〜1座標へ変換する。
Offset normalizeCameraPreviewPoint({
  required Offset tapPosition,
  required Size viewportSize,
  required Size previewSize,
}) {
  if (viewportSize.isEmpty || previewSize.isEmpty) {
    return const Offset(0.5, 0.5);
  }
  final fittedSizes = applyBoxFit(BoxFit.cover, previewSize, viewportSize);
  final sourceRect = Alignment.center.inscribe(
    fittedSizes.source,
    Offset.zero & previewSize,
  );
  final destinationRect = Alignment.center.inscribe(
    fittedSizes.destination,
    Offset.zero & viewportSize,
  );
  final normalizedDestinationX =
      ((tapPosition.dx - destinationRect.left) / destinationRect.width)
          .clamp(0.0, 1.0)
          .toDouble();
  final normalizedDestinationY =
      ((tapPosition.dy - destinationRect.top) / destinationRect.height)
          .clamp(0.0, 1.0)
          .toDouble();

  return Offset(
    (sourceRect.left + normalizedDestinationX * sourceRect.width) /
        previewSize.width,
    (sourceRect.top + normalizedDestinationY * sourceRect.height) /
        previewSize.height,
  );
}

double clampSakeScanZoomLevel({
  required double requestedZoomLevel,
  required double minZoomLevel,
  required double maxZoomLevel,
}) {
  if (!requestedZoomLevel.isFinite ||
      !minZoomLevel.isFinite ||
      !maxZoomLevel.isFinite ||
      minZoomLevel > maxZoomLevel) {
    return 1;
  }
  return requestedZoomLevel.clamp(minZoomLevel, maxZoomLevel).toDouble();
}

class _CameraFocusRing extends StatelessWidget {
  const _CameraFocusRing();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFFFD54F), width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

class _CameraCloseUpButton extends StatelessWidget {
  const _CameraCloseUpButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          backgroundColor: selected ? const Color(0xFFFFD54F) : Colors.black54,
          foregroundColor: selected ? const Color(0xFF1D3567) : Colors.white,
          disabledBackgroundColor: Colors.black26,
          disabledForegroundColor: Colors.white38,
          visualDensity: VisualDensity.compact,
        ),
        icon: const Icon(Icons.center_focus_strong, size: 16),
        label: Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _BottomCard extends StatelessWidget {
  const _BottomCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Colors.black38,
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ScanCandidateThumbnail extends StatelessWidget {
  const _ScanCandidateThumbnail({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final hasImage = _hasCandidateImage(imageUrl);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: ColoredBox(
        color: const Color(0xFFF0F2F5),
        child: SizedBox(
          width: 52,
          height: 52,
          child: hasImage
              ? Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const _NoCandidateImage(),
                )
              : const _NoCandidateImage(),
        ),
      ),
    );
  }
}

bool _hasCandidateImage(String? imageUrl) {
  final value = imageUrl?.trim();
  return value != null &&
      value.isNotEmpty &&
      !isSakePlaceholderImagePath(value);
}

class _NoCandidateImage extends StatelessWidget {
  const _NoCandidateImage();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Icon(
        Icons.image_not_supported_outlined,
        size: 20,
        color: Color(0xFF697386),
      ),
      const SizedBox(height: 2),
      Text(
        context.uiText('画像なし'),
        style: const TextStyle(
          color: Color(0xFF697386),
          fontSize: 8.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}
