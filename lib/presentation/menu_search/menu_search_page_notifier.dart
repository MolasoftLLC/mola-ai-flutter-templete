import 'package:http/http.dart' as http;
import '../../common/localization/fixed_ui_localizations.dart';
import '../../domain/repository/sake_scan_repository.dart';
import 'package:mola_gemini_flutter_template/common/analytics/app_analytics.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mola_gemini_flutter_template/common/utils/image_cropper_service.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/menu_analysis_history.dart';
import 'package:mola_gemini_flutter_template/domain/repository/gemini_mola_api_repository.dart';
import 'package:mola_gemini_flutter_template/infrastructure/local_database/menu_analysis_history_repository.dart';
import 'package:state_notifier/state_notifier.dart';
import 'package:provider/provider.dart';

import '../../common/services/ad_counter_service.dart';

import '../../common/logger.dart';
import '../../common/localization/app_locale_resolver.dart';
import '../../domain/repository/auth_repository.dart';
import '../../infrastructure/api_client/api_client.dart';
import '../../common/localization/localization_extensions.dart';
import '../../common/utils/ad_utils.dart';
import '../../common/utils/custom_image_picker.dart';
import '../../domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import '../../domain/notifier/my_page/my_page_notifier.dart';
import '../../domain/repository/sake_menu_recognition_repository.dart';
import '../common/dialogs/sake_preferences_dialog.dart';
import '../common/dialogs/ai_data_consent_dialog.dart';
import '../common/widgets/ad_consent_dialog.dart';
import '../auth/email_link_auth_page.dart';
import '../../common/utils/snack_bar_utils.dart';
import '../../common/sake/taste_match.dart';
import '../../common/sake/menu_taste_summary.dart';
import '../../domain/eintities/menu_sake_resolution.dart';
import '../../domain/eintities/sake_label_scan.dart';

import 'menu_camera_page.dart';
import '../../domain/repository/menu_extraction_stream.dart';

part 'menu_search_page_notifier.freezed.dart';

@freezed
abstract class MenuSearchPageState with _$MenuSearchPageState {
  const factory MenuSearchPageState({
    @Default(false) bool isLoading,
    @Default(false) bool isExtractingInfo,
    @Default(false) bool isGettingDetails,
    @Default(false) bool isMasterLookupComplete,
    @Default(false) bool isAdLoading,
    @Default(false) bool isAnalyzingInBackground,
    String? sakeName,
    String? hint,
    File? sakeImage,
    String? geminiResponse,
    @Default([]) List<Sake> extractedSakes,
    @Default(0) int displayedRowCount,
    SakeMenuRecognitionResponse? sakeMenuRecognitionResponse,
    String? errorMessage,
    List<Sake>? sakes,
    @Default({}) Map<String, bool> sakeLoadingStatus,
    // 元の名前と取得した詳細情報の名前のマッピング
    @Default({}) Map<String, String> nameMapping,
    @Default({}) Map<String, List<MenuSakeCandidate>> resolutionCandidates,
    @Default({}) Map<String, int> matchPercents,
    @Default({}) Map<String, SakeTasteProfileDetails> tasteProfiles,
    @Default(<String>[]) List<String> unverifiedNames,
    // ユーザーの好み
    String? preferences,
    // 日本酒リストが表示された後にスクロールしたかどうか
    @Default(false) bool hasScrolledToResults,
    // メニュー解析履歴
    @Default([]) List<MenuAnalysisHistoryItem> menuAnalysisHistory,
    // 現在選択されている履歴項目のID
    String? selectedHistoryItemId,
    // 店舗名の編集中かどうか
    @Default(false) bool isEditingStoreName,
  }) = _MenuSearchPageState;
}

extension MenuAnalysisBatch on MenuSearchPageState {
  int get nextBatchSize => min(15, extractedSakes.length - displayedRowCount);
}

class MenuSearchPageNotifier extends StateNotifier<MenuSearchPageState>
    with LocatorMixin, RouteAware, WidgetsBindingObserver {
  MenuSearchPageNotifier({
    required this.context,
    this.initialImage,
    MenuAnalysisHistoryRepository? historyRepository,
  }) : _historyRepository =
           historyRepository ??
           MenuAnalysisHistoryRepository(
             ownerId: context.read<AuthRepository>().currentUser?.uid,
           ),
       super(const MenuSearchPageState());

  StreamSubscription<dynamic>? _historyAuthSubscription;
  Timer? _cloudSyncTimer;
  Timer? _syncSoonTimer;
  int _detailsGeneration = 0;
  bool _resolvingDetails = false;
  final Set<String> _selectedMenuNames = {};
  final Map<String, Sake> rowDetails = {};
  final Set<String> discoverableRows = {};
  final Set<String> _confirmingDiscoveries = {};

  final BuildContext context;
  final GlobalKey resultsSectionKey = GlobalKey();
  final File? initialImage;
  final MenuAnalysisHistoryRepository _historyRepository;
  DrinkingPlace? _analysisPlace;
  DrinkingPlace? get analysisPlace => _analysisPlace;

  Future<void> setAnalysisPlace(DrinkingPlace place) async {
    _analysisPlace = place;
    final generation = _detailsGeneration;
    await _writeHistory(() async {
      if (!mounted || generation != _detailsGeneration) return;
      final id = _activeAnalysisId;
      if (id != null &&
          state.menuAnalysisHistory.any((item) => item.id == id)) {
        await _setHistoryPlace(id, place);
      }
    });
  }

  String? _activeAnalysisId;
  DateTime? _activeAnalysisDate;
  MenuAnalysisHistoryItem? _pendingHistoryItem;
  String? get currentAnalysisHistoryId => _activeAnalysisId;
  bool get hasPendingHistorySave => _pendingHistoryItem != null;
  final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
  GeminiMolaApiRepository get geminiMolaApiRepository =>
      read<GeminiMolaApiRepository>();
  SakeMenuRecognitionRepository get sakeMenuRecognitionRepository =>
      _analysisRepository ?? read<SakeMenuRecognitionRepository>();

  @override
  Future<void> initState() async {
    super.initState();
    // final prompt2 = '今から質問をします。「日本酒のみむろ杉の特徴を教えて」';
    // final prompt =
    //     '田所酒っていう日本酒の特徴を教えてください。もしそんな日本酒が存在しないなら「該当の日本酒は存在しないようです。」と言ってください。その後似たような名前の日本酒の候補がほしいです。';
    // await requestGemini(prompt2);

    // 初期化と移行を実行
    _historyAuthSubscription = context
        .read<AuthRepository>()
        .authStateChanges()
        .listen((user) {
          if (mounted && user?.uid != _historyRepository.ownerId) {
            state = state.copyWith(menuAnalysisHistory: const []);
          }
        });
    await _initializeWithMigration();
    _cloudSyncTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => unawaited(_syncHistory()),
    );
    unawaited(_syncHistory());
  }

  Future<void> _initializeWithMigration() async {
    try {
      logger.info('MenuSearchPageNotifier 初期化を開始します');
      // 既存の画像を永続的なストレージに移行
      await migrateMenuAnalysisImages();
      logger.info('画像の移行が完了しました');

      // メニュー解析履歴を読み込む
      await loadMenuAnalysisHistory();
      logger.info('メニュー解析履歴の読み込みが完了しました');

      logger.info('MenuSearchPageNotifier 初期化が完了しました');
    } catch (e) {
      logger.shout('MenuSearchPageNotifier 初期化中にエラーが発生しました: $e');
    }
  }

  void _scheduleHistorySync() {
    _syncSoonTimer?.cancel();
    _syncSoonTimer = Timer(
      const Duration(seconds: 2),
      () => unawaited(_syncHistory()),
    );
  }

  Future<void> syncHistoryNow() => _syncHistory();

  Future<void> _syncHistory() async {
    if (!mounted || state.isExtractingInfo || state.isGettingDetails) return;
    final uid = _historyRepository.ownerId;
    if (uid == null) return;
    bool isOwner() =>
        mounted &&
        context.mounted &&
        context.read<AuthRepository>().currentUser?.uid == uid;
    try {
      await _historyRepository.synchronize(context.read<ApiClient>(), isOwner);
      if (isOwner()) await loadMenuAnalysisHistory();
    } catch (error) {
      // Keep the local record and durable outbox; retry on the next interval.
      logger.warning('メニュー履歴は端末に保存済み。サーバー同期を再試行します: $error');
    }
  }

  @override
  void dispose() {
    _analysisRepository?.cancelMenuExtraction();
    menuReadingProgress.dispose();
    _analysisTrace?.cancel(AnalysisReason.navigation);
    if (_resolvingDetails) {
      AppAnalytics.instance.event(
        'menu',
        'menu_details',
        kind: 'cancel',
        flowId: _usageFlow,
      );
    }
    _historyAuthSubscription?.cancel();
    _cloudSyncTimer?.cancel();
    _syncSoonTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {}
  }

  // ユーザーの好みを設定
  void setPreferences(String preferences) {
    state = state.copyWith(preferences: preferences);
  }

  File? _originalImage;
  int _photoGeneration = 0;
  int _analysisGeneration = 0;
  bool _startingAnalysis = false;
  SakeMenuRecognitionRepository? _analysisRepository;
  final menuReadingProgress = ValueNotifier<MenuReadingProgress>(
    const MenuReadingProgress(),
  );

  void _onMenuReadingProgress(MenuReadingProgress progress, String? flow) {
    if (mounted && flow != null && flow == _usageFlow) {
      if (progress.stage != null) {
        final stage = AnalysisStage.values
            .where((s) => s.wire == progress.stage)
            .firstOrNull;
        if (stage != null) {
          _analysisTrace?.move(stage);
        }
      }
      menuReadingProgress.value = progress;
    }
  }

  File? get originalImage => _originalImage;
  bool get isPhotoCropped =>
      _originalImage != null && state.sakeImage?.path != _originalImage!.path;

  Future<void> pickImageFromGallery() => _pickPhoto(ImageSource.gallery);
  Future<void> pickImageFromCamera() => _pickPhoto(ImageSource.camera);

  Future<void> _pickPhoto(ImageSource source) async {
    AppAnalytics.instance.event(
      'menu',
      source == ImageSource.camera ? 'camera' : 'gallery',
    );
    try {
      final image = source == ImageSource.camera
          ? await Navigator.of(context).push<File>(
              MaterialPageRoute(builder: (_) => const MenuCameraPage()),
            )
          : await CustomImagePicker.pickImage(source: source);
      if (image != null && mounted) await selectPhoto(image);
    } catch (error) {
      if (!mounted || !context.mounted) return;
      logger.warning('メニュー写真を選択できませんでした: $error');
      state = state.copyWith(errorMessage: context.l10n.errorSelectImage);
    }
  }

  /// Keep the full photograph; cropping is an explicit action on confirmation.
  Future<void> selectPhoto(File image) async {
    final generation = ++_photoGeneration;
    final path = await ImageCropperService.saveImagePermanently(
      image,
      'menu_original',
    );
    if (!mounted || generation != _photoGeneration) return;
    clearImage(reason: AnalysisReason.retake);
    _originalImage = path == null ? image : File(path);
    state = state.copyWith(sakeImage: _originalImage);
  }

  void applyCroppedPhoto(File image) {
    if (!mounted || state.isLoading) return;
    _originalImage ??= state.sakeImage;
    state = state.copyWith(sakeImage: image, errorMessage: null);
  }

  void restoreOriginalPhoto() {
    if (_originalImage != null && !state.isLoading) {
      state = state.copyWith(sakeImage: _originalImage, errorMessage: null);
    }
  }

  /// Ignore late network/ad replies after cancellation, retaining both photos.
  void cancelAnalysis() {
    final image = state.sakeImage;
    final original = _originalImage;
    final place = _analysisPlace;
    clearImage();
    _analysisPlace = place;
    _originalImage = original;
    state = state.copyWith(sakeImage: image);
  }

  void clearImage({AnalysisReason reason = AnalysisReason.userCancel}) {
    _analysisPlace = null;
    _analysisGeneration++;
    _startingAnalysis = false;
    _originalImage = null;
    _analysisRepository?.cancelMenuExtraction();
    _analysisRepository = null;
    menuReadingProgress.value = const MenuReadingProgress();
    _analysisTrace?.cancel(reason);
    _analysisTrace = null;
    if (_resolvingDetails) {
      AppAnalytics.instance.event(
        'menu',
        'menu_details',
        kind: 'cancel',
        flowId: _usageFlow,
      );
    }
    _usageFlow = null;

    _detailsGeneration++;
    _resolvingDetails = false;
    _selectedMenuNames.clear();
    rowDetails.clear();
    discoverableRows.clear();
    _activeAnalysisId = null;
    _activeAnalysisDate = null;
    _pendingHistoryItem = null;
    state = state.copyWith(
      sakeImage: null,
      isLoading: false,
      isExtractingInfo: false,
      isGettingDetails: false,
      isAdLoading: false,
      isAnalyzingInBackground: false,
      resolutionCandidates: {},
      matchPercents: {},
      tasteProfiles: {},
      unverifiedNames: [],
      isMasterLookupComplete: false,
      extractedSakes: [],
      displayedRowCount: 0,
      sakeMenuRecognitionResponse: null,
      sakes: <Sake>[],
      sakeLoadingStatus: {},
      nameMapping: {},
      errorMessage: null,
    );
  }

  AnalysisTrace? _analysisTrace;
  String? _usageFlow;
  Future<void> extractAndFetchSakeInfo(File? imageFile) async {
    if (imageFile == null ||
        _startingAnalysis ||
        state.isLoading ||
        state.isGettingDetails) {
      return;
    }

    _startingAnalysis = true;
    final generation = ++_analysisGeneration;
    bool isCurrent() => mounted && generation == _analysisGeneration;
    try {
      if (read<AuthRepository>().currentUser == null) {
        final login = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(dialogContext.uiText('メニュー解析にはログインが必要です')),
            content: Text(
              dialogContext.uiText('解析結果の保存と利用回数の管理のため、ログインしてください。'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(dialogContext.uiText('キャンセル')),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(dialogContext.uiText('ログイン')),
              ),
            ],
          ),
        );
        if (login != true || !context.mounted) return;
        await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => EmailLinkAuthPage.signIn()),
        );
        if (!isCurrent() ||
            !context.mounted ||
            read<AuthRepository>().currentUser == null) {
          return;
        }
      }
      if (!await ensureAiDataConsent(context) || !mounted || !context.mounted) {
        return;
      }
      if (!await _ensureSakePreferencesReady()) {
        return;
      }

      if (!isCurrent()) return;
      await _historyWriteQueue;
      if (!isCurrent()) return;
      _analysisRepository = read<SakeMenuRecognitionRepository>().forkSession();
      _analysisTrace?.cancel(AnalysisReason.superseded);
      _analysisTrace = AppAnalytics.instance.startAnalysis(AnalysisMode.menu);
      final trace = _analysisTrace!;
      _usageFlow = trace.flowId;

      _detailsGeneration++;
      _resolvingDetails = false;
      _selectedMenuNames.clear();
      rowDetails.clear();
      discoverableRows.clear();
      _activeAnalysisId =
          'history_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
      _activeAnalysisDate = DateTime.now();
      _pendingHistoryItem = null;

      // 初期状態をリセット
      state = state.copyWith(
        isLoading: true,
        isExtractingInfo: true,
        isMasterLookupComplete: false,
        errorMessage: null,
        extractedSakes: [],
        displayedRowCount: 0,
        sakes: <Sake>[],
        sakeLoadingStatus: {},
        nameMapping: {},
        resolutionCandidates: {},
        matchPercents: {},
        tasteProfiles: {},
        unverifiedNames: [],
        isAdLoading: true,
        hasScrolledToResults: false,
        isAnalyzingInBackground: false,
      );

      try {
        // Check if we should show an ad using shared counter (3-search cycle)
        final shouldShowAd = await AdCounterService.shouldShowAd();
        if (!isCurrent()) return;

        if (shouldShowAd) {
          trace.move(AnalysisStage.adOffer);
          // 広告表示前に同意ダイアログを表示
          final consent = await AdConsentDialog.show(
            context,
            title: context.l10n.adConfirmation,
            description: context.l10n.menuAdDescription,
            icon: Icons.menu_book,
          );

          if (!isCurrent()) return;
          // ユーザーが同意した場合のみ広告を表示
          if (consent == true) {
            trace.move(AnalysisStage.adLoad);
            // 広告のロードを開始
            try {
              final rewardedAd = await AdUtils.loadRewardedAd(
                onAdLoaded: (ad) {
                  trace.note(
                    AnalysisReason.adLoaded,
                    at: AnalysisStage.adLoad,
                    kind: 'success',
                  );
                  logger.info('リワード広告がロードされました');
                },
                onAdDismissed: () {
                  if (!isCurrent()) return;
                  logger.info('リワード広告が閉じられました');

                  // 広告が閉じられた時の処理
                  if (state.isAnalyzingInBackground) {
                    // まだ解析中の場合は、解析中の表示を継続
                    logger.info('広告が閉じられましたが、まだ解析中です');
                    state = state.copyWith(
                      isAdLoading: false,
                      isLoading: true,
                      isExtractingInfo: true,
                    );
                  } else if (state.extractedSakes.isNotEmpty) {
                    // 解析が完了している場合は、詳細情報を取得
                    logger.info('広告が閉じられ、解析も完了しています。詳細情報を取得します');
                    state = state.copyWith(
                      isAdLoading: false,
                      isLoading: false,
                    );
                    _analyzeFirstBatch();
                  } else {
                    // 解析結果がない場合（エラーなど）
                    state = state.copyWith(
                      isAdLoading: false,
                      isLoading: false,
                    );
                  }
                },
                onAdFailedToLoad: (error) {
                  if (!isCurrent()) return;
                  trace.error(AnalysisReason.adLoadFailed);
                  logger.shout('リワード広告のロードに失敗しました: ${error.message}');
                  state = state.copyWith(isAdLoading: false);
                },
                onUserEarnedReward: (reward) {
                  logger.info('ユーザーが報酬を獲得しました: ${reward.amount}');
                },
              );

              if (!isCurrent()) {
                rewardedAd?.dispose();
                return;
              }
              if (rewardedAd != null) {
                trace.note(
                  AnalysisReason.adVisible,
                  at: AnalysisStage.adShow,
                  kind: 'start',
                );
                // 広告を表示し、同時に裏側で解析を開始
                state = state.copyWith(
                  isAdLoading: true,
                  isAnalyzingInBackground: true,
                );

                // 広告を表示
                try {
                  // 裏側で解析を開始（非同期で実行）
                  _extractSakeInfoInBackground(imageFile);

                  // 広告を表示（ユーザーはこれを見ている間に解析が進む）
                  await AdUtils.showRewardedAd(
                    rewardedAd,
                    onDiagnostic: (event) {
                      if (!isCurrent()) {
                        return;
                      }
                      final reason = switch (event) {
                        'rewarded' => AnalysisReason.adRewarded,
                        'dismissed' => AnalysisReason.adDismissed,
                        'closed_no_reward' => AnalysisReason.adClosedNoReward,
                        'failed_to_show' => AnalysisReason.adShowFailed,
                        _ => AnalysisReason.adVisible,
                      };
                      trace.note(
                        reason,
                        at: AnalysisStage.adShow,
                        kind: event == 'failed_to_show'
                            ? 'failure'
                            : event == 'dismissed'
                            ? 'success'
                            : 'progress',
                      );
                    },
                    onUserEarnedReward: (reward) {
                      logger.info('ユーザーが報酬を獲得しました: ${reward.amount}');
                    },
                  );

                  return; // 処理完了（残りの処理はコールバックで行われる）
                } catch (e) {
                  if (!isCurrent()) return;
                  trace.note(
                    AnalysisReason.adShowFailed,
                    at: AnalysisStage.adShow,
                    kind: 'failure',
                  );
                  logger.shout('広告の表示に失敗しました: $e');
                  // 実行中の抽出を継続し、同じ写真の二重送信を避ける。
                  // 抽出済み/失敗済みなら、待機表示へ巻き戻さない。
                  final extracting = state.isAnalyzingInBackground;
                  state = state.copyWith(
                    isAdLoading: false,
                    isLoading: extracting,
                    isExtractingInfo: extracting,
                    isAnalyzingInBackground: false,
                  );
                  if (state.extractedSakes.isNotEmpty &&
                      !state.isAnalyzingInBackground) {
                    await _analyzeFirstBatch();
                  }
                }

                return; // 処理完了
              }
            } catch (e) {
              if (!isCurrent()) return;
              trace.error(AnalysisReason.adLoadFailed);
              logger.shout('広告処理でエラーが発生しました: $e');
              state = state.copyWith(
                isAdLoading: false,
                isAnalyzingInBackground: false,
              );
            }
          } else {
            // ユーザーが広告視聴を拒否した場合
            trace.cancel(AnalysisReason.adDeclined);

            logger.info('ユーザーが広告視聴を拒否しました');

            // SnackBarで通知
            SnackBarUtils.showWarningSnackBar(
              context,
              message: context.l10n.analysisCancelled,
              duration: const Duration(seconds: 4),
            );

            // 解析をキャンセルして処理を終了
            state = state.copyWith(
              isLoading: false,
              isExtractingInfo: false,
              isGettingDetails: false,
              isAdLoading: false,
              isAnalyzingInBackground: false,
            );
            return;
          }
        } else {
          // No ad needed, proceed directly to analysis
          await _extractSakeInfoInForeground(imageFile);
          return;
        }

        // 広告のロードに失敗した場合や広告がnullの場合はここに到達する
        // 通常の処理を続行
        await _extractSakeInfoInForeground(imageFile);
      } catch (e) {
        if (!isCurrent()) return;
        trace.fail(
          _menuFailureReason(e),
          httpStatus: e is SakeCandidateResolutionException
              ? e.statusCode
              : null,
        );
        state = state.copyWith(
          isLoading: false,
          isExtractingInfo: false,
          isGettingDetails: false,
          isAdLoading: false,
          isAnalyzingInBackground: false,
          errorMessage: e is SakeCandidateResolutionException
              ? e.message
              : context.l10n.errorMenuExtraction,
        );
      }
    } catch (error) {
      if (!isCurrent() || !context.mounted) return;
      _analysisTrace?.fail(_menuFailureReason(error));
      logger.warning('メニュー解析の開始に失敗しました: $error');
      state = state.copyWith(
        isLoading: false,
        isExtractingInfo: false,
        isGettingDetails: false,
        isAdLoading: false,
        isAnalyzingInBackground: false,
        errorMessage: context.l10n.errorMenuExtraction,
      );
    } finally {
      if (isCurrent()) _startingAnalysis = false;
    }
  }

  Future<bool> _ensureSakePreferencesReady() async {
    final myPageNotifier = read<MyPageNotifier>();
    final bool ensured = await ensureSakePreferences(
      context: context,
      myPageNotifier: myPageNotifier,
    );

    if (!ensured) {
      SnackBarUtils.showWarningSnackBar(
        context,
        message: context.l10n.noPreferenceConfigured,
        duration: const Duration(seconds: 3),
      );
      return false;
    }

    final String? latest = myPageNotifier.state.preferences;
    if (latest != null && latest.trim().isNotEmpty) {
      state = state.copyWith(preferences: latest.trim());
    }

    return true;
  }

  Future<void> _analyzeFirstBatch() async {
    if (!state.isMasterLookupComplete) await analyzeNextBatch();
  }

  Future<void> analyzeNextBatch() async {
    if (_resolvingDetails || state.nextBatchSize == 0) return;
    final start = state.displayedRowCount;
    final end = start + state.nextBatchSize;
    final extractedSakes = state.extractedSakes.sublist(start, end);
    final usageFlow = _usageFlow;
    AppAnalytics.instance.event(
      'menu',
      'menu_details',
      kind: 'start',
      flowId: usageFlow,
    );
    _resolvingDetails = true;
    final generation = _detailsGeneration;
    bool isCurrent() => mounted && generation == _detailsGeneration;
    state = state.copyWith(
      isGettingDetails: true,
      errorMessage: null,
      sakeLoadingStatus: {
        ...state.sakeLoadingStatus,
        for (final sake in extractedSakes)
          if (sake.name?.isNotEmpty == true)
            menuRowKey(sake.name, sake.type): true,
      },
    );
    try {
      // DB-only pass: one slow external lookup cannot hold back known products.
      final resolutions = await sakeMenuRecognitionRepository.resolveMenuSakes(
        extractedSakes,
        masterOnly: true,
      );
      if (!isCurrent()) return;
      final pending = <Sake>[];
      final ready = <Sake>[];
      final known = <Sake>[];
      final unresolved = <Sake>[];
      for (final source in extractedSakes) {
        final rowKey = menuRowKey(source.name, source.type);
        if (_selectedMenuNames.contains(rowKey)) {
          ready.add(source);
          continue;
        }
        final resolution = resolutions
            .where(
              (item) => menuRowKey(item.inputName, item.inputType) == rowKey,
            )
            .firstOrNull;
        final suggestion = resolution?.suggestedCandidate;
        final hasTaste = suggestion?.tasteProfile != null;
        final isKnown = suggestion != null;
        if (hasTaste) {
          ready.add(source);
        } else if (isKnown) {
          known.add(source);
        } else {
          unresolved.add(source);
        }
        if (resolution != null) {
          _applyMenuResolution(resolution, loading: !hasTaste);
        }
        if (!hasTaste && source.name?.isNotEmpty == true) pending.add(source);
      }
      // Stable partition once after DB lookup; later enrichment never moves rows.
      state = state.copyWith(
        extractedSakes: [
          ...state.extractedSakes.take(start),
          ...ready,
          ...known,
          ...unresolved,
          ...state.extractedSakes.skip(end),
        ],
        displayedRowCount: end,
        isMasterLookupComplete: true,
      );
      await addCurrentAnalysisToHistory(analysisStatus: 'details_pending');
      // The preference refresh can complete alongside AI enrichment.
      unawaited(read<MyPageNotifier>().refreshTasteProfile());
      for (final source in pending) {
        if (!isCurrent()) return;
        if (_selectedMenuNames.contains(menuRowKey(source.name, source.type))) {
          continue;
        }
        try {
          final enriched = await sakeMenuRecognitionRepository.resolveMenuSakes(
            [source],
            selectedSakeId:
                rowDetails[menuRowKey(source.name, source.type)]?.sakeId,
          );
          if (!isCurrent()) return;
          if (_selectedMenuNames.contains(
            menuRowKey(source.name, source.type),
          )) {
            continue;
          }
          for (final resolution in enriched) {
            _applyMenuResolution(resolution, loading: false);
          }
          if (enriched.isEmpty) {
            _finishMenuRow(menuRowKey(source.name, source.type));
          }
        } catch (error) {
          if (!isCurrent()) return;
          AppAnalytics.instance.event(
            'menu',
            'menu_details',
            kind: 'failure',
            flowId: usageFlow,
          );
          logger.warning('メニューの商品情報取得に失敗しました: ${source.name}: $error');
          _finishMenuRow(menuRowKey(source.name, source.type));
        }
        await addCurrentAnalysisToHistory(analysisStatus: 'partial');
      }
      if (isCurrent()) {
        AppAnalytics.instance.event(
          'menu',
          'menu_details',
          kind: 'success',
          flowId: usageFlow,
        );
      }
    } catch (error) {
      if (!isCurrent()) return;
      AppAnalytics.instance.event(
        'menu',
        'menu_details',
        kind: 'failure',
        flowId: usageFlow,
      );
      logger.warning('メニューマスター照合に失敗しました: $error');
      if (context.mounted) {
        state = state.copyWith(errorMessage: context.l10n.errorSakeDetailFetch);
      }
    } finally {
      if (isCurrent()) {
        _resolvingDetails = false;
        state = state.copyWith(
          isGettingDetails: false,
          isMasterLookupComplete: true,
          sakeLoadingStatus: {
            ...state.sakeLoadingStatus,
            for (final sake in extractedSakes)
              if (sake.name?.isNotEmpty == true)
                menuRowKey(sake.name, sake.type): false,
          },
        );
        await addCurrentAnalysisToHistory();
      }
    }
  }

  void _finishMenuRow(String name) {
    state = state.copyWith(
      sakeLoadingStatus: {...state.sakeLoadingStatus, name: false},
    );
  }

  void _applyMenuResolution(
    MenuSakeResolution resolution, {
    required bool loading,
  }) {
    final name = menuRowKey(resolution.inputName, resolution.inputType);
    if (resolution.canDiscover && resolution.suggestedCandidate == null) {
      discoverableRows.add(name);
    } else {
      discoverableRows.remove(name);
    }
    final choices = {...state.resolutionCandidates};
    if (resolution.alternatives.isNotEmpty) {
      choices[name] = resolution.alternatives;
    }
    if (resolution.status == MenuSakeResolutionStatus.multiple) {
      choices[name] = resolution.candidates;
    }
    final selected = resolution.suggestedCandidate;
    // Keep alternatives visible after a choice or its profile enrichment.
    if (selected != null && choices[name] != null) {
      choices[name] = choices[name]!
          .map(
            (candidate) => candidate.sake.sakeId == selected.sake.sakeId
                ? selected
                : candidate,
          )
          .toList();
    }
    final unverified = {...state.unverifiedNames}..remove(name);
    if (selected == null && resolution.fallback != null) unverified.add(name);
    final sake = selected?.sake ?? resolution.fallback;
    final profile = resolution.suggestedTasteProfile;
    final mapped = {...state.nameMapping};
    final profiles = {...state.tasteProfiles}..remove(name);
    final scores = {...state.matchPercents}..remove(name);
    if (sake != null) {
      rowDetails[name] = sake;
      mapped[name] = sake.name ?? resolution.inputName;
    }
    final sakes = rowDetails.values.toList();
    if (profile != null) {
      profiles[name] = profile;
      final myPage = read<MyPageNotifier>().state;
      final percent = calculateOptionalSakeTasteMatchPercent(
        profile: profile,
        preference: menuTastePreference(
          profile: myPage.tasteProfile,
          preferences: myPage.preferences,
        ),
      );
      if (percent != null) scores[name] = percent;
    }
    state = state.copyWith(
      sakes: sakes,
      nameMapping: mapped,
      resolutionCandidates: choices,
      unverifiedNames: unverified.toList(),
      tasteProfiles: profiles,
      matchPercents: scores,
      sakeLoadingStatus: {...state.sakeLoadingStatus, name: loading},
    );
  }

  void selectMenuCandidate(
    String inputName,
    MenuSakeCandidate candidate, {
    bool enrich = true,
  }) {
    discoverableRows.remove(inputName);
    rowDetails[inputName] = candidate.sake;
    _selectedMenuNames.add(inputName);
    final mapped = Map<String, String>.from(state.nameMapping);
    mapped[inputName] = candidate.sake.name ?? inputName;
    final sakes = rowDetails.values.toList();
    final scores = Map<String, int>.from(state.matchPercents);
    final profiles = Map<String, SakeTasteProfileDetails>.from(
      state.tasteProfiles,
    );
    if (candidate.tasteProfile != null) {
      profiles[inputName] = candidate.tasteProfile!;
    } else {
      profiles.remove(inputName);
    }
    final myPage = read<MyPageNotifier>().state;
    final preference = menuTastePreference(
      profile: myPage.tasteProfile,
      preferences: myPage.preferences,
    );
    final matchPercent = calculateOptionalSakeTasteMatchPercent(
      profile: candidate.tasteProfile,
      preference: preference,
    );
    if (matchPercent != null) {
      scores[inputName] = matchPercent;
    } else {
      scores.remove(inputName);
    }
    final choices = Map<String, List<MenuSakeCandidate>>.from(
      state.resolutionCandidates,
    );
    if (choices[inputName] != null &&
        !choices[inputName]!.any(
          (item) => item.sake.sakeId == candidate.sake.sakeId,
        )) {
      choices[inputName] = [...choices[inputName]!, candidate];
    }
    state = state.copyWith(
      sakes: sakes,
      nameMapping: mapped,
      matchPercents: scores,
      tasteProfiles: profiles,
      resolutionCandidates: choices,
      unverifiedNames: state.unverifiedNames
          .where((key) => key != inputName)
          .toList(),
      sakeLoadingStatus: {
        ...state.sakeLoadingStatus,
        inputName: enrich && candidate.tasteProfile == null,
      },
    );
    unawaited(addCurrentAnalysisToHistory());
    if (enrich && candidate.tasteProfile == null) {
      unawaited(_enrichSelectedMenuCandidate(inputName, candidate));
    }
  }

  Future<Sake?> confirmMenuDiscovery(Sake source) async {
    final key = menuRowKey(source.name, source.type);
    if (!_confirmingDiscoveries.add(key)) return null;
    final generation = _detailsGeneration;
    try {
      final prepared = await sakeMenuRecognitionRepository.prepareMenuDiscovery(
        source,
      );
      if (!mounted ||
          !context.mounted ||
          generation != _detailsGeneration ||
          _selectedMenuNames.contains(key)) {
        return null;
      }
      final candidate = Map<String, dynamic>.from(prepared['candidate'] as Map);
      final repository = context.read<SakeScanRepository>();
      final confirmed = await (repository as LensDiscoveryRepository)
          .confirmDiscovery(
            prepared['scanSessionId'] as String,
            prepared['candidateKey'] as String,
          );
      if (!mounted ||
          generation != _detailsGeneration ||
          _selectedMenuNames.contains(key)) {
        return null;
      }
      final sake = Sake.fromJson(candidate).copyWith(sakeId: confirmed.sakeId);
      selectMenuCandidate(key, MenuSakeCandidate(sake: sake), enrich: false);
      if (repository is LensDetailAnalysisRepository) {
        try {
          await (repository as LensDetailAnalysisRepository)
              .startLensDetailAnalysis(confirmed.sakeId);
        } catch (e) {
          logger.warning('メニュー新発見の詳細補完開始に失敗しました: $e');
        }
      }
      await refreshMenuProduct(key, confirmed.sakeId, generation);
      if (!mounted ||
          generation != _detailsGeneration ||
          rowDetails[key]?.sakeId != confirmed.sakeId) {
        return null;
      }
      return rowDetails[key];
    } catch (error) {
      if (mounted && context.mounted && generation == _detailsGeneration) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              Localizations.localeOf(context).languageCode == 'en'
                  ? 'Could not add this sake. Please try again.'
                  : '追加できませんでした。$error',
            ),
          ),
        );
      }
      return null;
    } finally {
      _confirmingDiscoveries.remove(key);
    }
  }

  Future<void> refreshMenuProduct(
    String key,
    int id, [
    int? expectedGeneration,
  ]) async {
    final generation = expectedGeneration ?? _detailsGeneration;
    bool isCurrent() =>
        mounted &&
        generation == _detailsGeneration &&
        rowDetails[key]?.sakeId == id;
    if (!isCurrent()) return;
    try {
      final overview = await context.read<SakeScanRepository>().fetchOverview(
        id,
      );
      if (!isCurrent() || overview.sake.sakeId != id) return;
      selectMenuCandidate(
        key,
        MenuSakeCandidate(
          sake: overview.sake,
          tasteProfile: overview.master.tasteProfile,
        ),
        enrich: false,
      );
    } catch (error) {
      logger.warning('メニュー商品の詳細を更新できませんでした: $error');
    }
  }

  Future<void> _enrichSelectedMenuCandidate(
    String inputName,
    MenuSakeCandidate candidate,
  ) async {
    final generation = _detailsGeneration;
    try {
      final source = state.extractedSakes
          .where((sake) => menuRowKey(sake.name, sake.type) == inputName)
          .firstOrNull;
      if (source == null) return;
      final results = await sakeMenuRecognitionRepository.resolveMenuSakes([
        source,
      ], selectedSakeId: candidate.sake.sakeId);
      if (!mounted ||
          generation != _detailsGeneration ||
          rowDetails[inputName]?.sakeId != candidate.sake.sakeId) {
        return;
      }
      final selected = results
          .expand((result) => result.candidates)
          .where((item) => item.sake.sakeId == candidate.sake.sakeId)
          .firstOrNull;
      if (selected != null) {
        _applyMenuResolution(
          MenuSakeResolution(
            inputName: source.name!,
            inputType: source.type,
            status: MenuSakeResolutionStatus.resolved,
            candidates: [selected],
          ),
          loading: false,
        );
      }
    } catch (error) {
      logger.warning('選択したメニュー商品の味情報取得に失敗しました: $error');
    } finally {
      if (mounted &&
          generation == _detailsGeneration &&
          rowDetails[inputName]?.sakeId == candidate.sake.sakeId) {
        _finishMenuRow(inputName);
        await addCurrentAnalysisToHistory();
      }
    }
  }

  /// フォアグラウンドでメニュー解析を実行する
  Future<void> _extractSakeInfoInForeground(File imageFile) async {
    final usageFlow = _usageFlow;
    final trace = _analysisTrace;
    bool isCurrent() => mounted && _usageFlow == usageFlow && usageFlow != null;
    final repository = sakeMenuRecognitionRepository;
    try {
      // 画像から日本酒情報を抽出（直接List<Sake>を取得）
      final extractedSakes = await repository.extractSakeInfoProgressively(
        imageFile,
        onProgress: (progress) => _onMenuReadingProgress(progress, usageFlow),
      );
      if (!isCurrent()) return;

      if (extractedSakes == null || extractedSakes.isEmpty) {
        trace?.fail(AnalysisReason.emptyResult);
        AppAnalytics.instance.event(
          'menu',
          'search_empty',
          kind: 'failure',
          flowId: usageFlow,
        );
        state = state.copyWith(
          isLoading: false,
          isExtractingInfo: false,
          isAdLoading: false,
          isAnalyzingInBackground: false,
          errorMessage: context.l10n.errorNoSakeExtracted,
        );
        return;
      }
      trace?.succeed();
      // 抽出した日本酒情報を表示用に保存し、ローディングを終了
      // 各日本酒の読み込み状態を初期化
      final Map<String, bool> initialLoadingStatus = {};
      for (final sake in extractedSakes) {
        if (sake.name != null) {
          initialLoadingStatus[menuRowKey(sake.name, sake.type)] =
              false; // false = まだ読み込んでいない
        }
      }

      state = state.copyWith(
        isLoading: false,
        isExtractingInfo: false,
        isAdLoading: false,
        isAnalyzingInBackground: false,
        extractedSakes: extractedSakes,
        sakeLoadingStatus: initialLoadingStatus,
        hasScrolledToResults: false,
      );

      // マスター解決を待たず、抽出できた酒名をまず履歴へ確定保存する。
      await addCurrentAnalysisToHistory(analysisStatus: 'details_pending');
      if (!isCurrent()) return;
      // 詳細情報を取得
      await _analyzeFirstBatch();
    } catch (e) {
      if (!isCurrent()) return;
      trace?.fail(
        _menuFailureReason(e),
        httpStatus: e is SakeCandidateResolutionException ? e.statusCode : null,
      );
      logger.shout('メニュー解析中にエラーが発生しました: $e');
      state = state.copyWith(
        isLoading: false,
        isExtractingInfo: false,
        isGettingDetails: false,
        isAdLoading: false,
        isAnalyzingInBackground: false,
        errorMessage: e is SakeCandidateResolutionException
            ? e.message
            : context.l10n.errorMenuExtraction,
      );
    }
  }

  /// バックグラウンドでメニュー解析を実行する（広告表示中に実行）
  Future<void> _extractSakeInfoInBackground(File imageFile) async {
    final usageFlow = _usageFlow;
    final trace = _analysisTrace;
    bool isCurrent() => mounted && _usageFlow == usageFlow && usageFlow != null;
    final repository = sakeMenuRecognitionRepository;
    try {
      logger.info('バックグラウンドでメニュー解析を開始します');

      // 画像から日本酒情報を抽出（直接List<Sake>を取得）
      final extractedSakes = await repository.extractSakeInfoProgressively(
        imageFile,
        onProgress: (progress) => _onMenuReadingProgress(progress, usageFlow),
      );
      if (!isCurrent()) return;

      if (extractedSakes == null || extractedSakes.isEmpty) {
        trace?.fail(AnalysisReason.emptyResult);
        AppAnalytics.instance.event(
          'menu',
          'search_empty',
          kind: 'failure',
          flowId: usageFlow,
        );
        state = state.copyWith(
          isLoading: false,
          isExtractingInfo: false,
          isAnalyzingInBackground: false,
          errorMessage: context.l10n.errorNoSakeExtracted,
        );
        return;
      }
      trace?.succeed();
      // 抽出した日本酒情報を表示用に保存
      // 各日本酒の読み込み状態を初期化
      final Map<String, bool> initialLoadingStatus = {};
      for (final sake in extractedSakes) {
        if (sake.name != null) {
          initialLoadingStatus[menuRowKey(sake.name, sake.type)] =
              false; // false = まだ読み込んでいない
        }
      }

      logger.info('バックグラウンド解析が完了しました: ${extractedSakes.length}件の日本酒情報を抽出');

      // 履歴の初回保存が終わるまでは解析中として扱う。広告終了コールバックと
      // 詳細取得が競合して、完成済み履歴を details_pending で上書きするのを防ぐ。
      state = state.copyWith(
        isExtractingInfo: false,
        extractedSakes: extractedSakes,
        sakeLoadingStatus: initialLoadingStatus,
        hasScrolledToResults: false,
      );
      await addCurrentAnalysisToHistory(analysisStatus: 'details_pending');
      if (!isCurrent()) return;

      if (state.isAdLoading) {
        logger.info('広告表示中のため、解析結果を保存し広告終了を待ちます');
        state = state.copyWith(isAnalyzingInBackground: false);
      } else {
        logger.info('広告が既に終了しているため、結果を表示します');
        state = state.copyWith(
          isLoading: false,
          isAnalyzingInBackground: false,
        );
        await _analyzeFirstBatch();
      }
    } catch (e) {
      if (!isCurrent()) return;
      trace?.fail(
        _menuFailureReason(e),
        httpStatus: e is SakeCandidateResolutionException ? e.statusCode : null,
      );
      logger.shout('バックグラウンド解析中にエラーが発生しました: $e');
      state = state.copyWith(
        isLoading: false,
        isExtractingInfo: false,
        isAnalyzingInBackground: false,
        errorMessage: e is SakeCandidateResolutionException
            ? e.message
            : context.l10n.errorMenuExtraction,
      );
    }
  }

  // 日本酒リストが表示された後にスクロールしたかどうかを設定
  void setHasScrolledToResults(bool value) {
    state = state.copyWith(hasScrolledToResults: value);
  }

  // メニュー解析履歴を読み込む
  Future<String?> loadMoreMenuHistory({String? cursor}) async {
    bool isOwner() =>
        mounted &&
        context.mounted &&
        context.read<AuthRepository>().currentUser?.uid ==
            _historyRepository.ownerId;
    if (!isOwner()) return null;
    if (_historyRepository.ownerId == null) return null;
    final next = await _historyRepository.fetchPage(
      context.read<ApiClient>(),
      isOwner,
      cursor: cursor,
    );
    if (isOwner()) await loadMenuAnalysisHistory();
    return isOwner() ? next : null;
  }

  Future<void> loadMenuAnalysisHistory() async {
    try {
      final history = await _historyRepository.load();
      if (!mounted || !context.mounted) return;
      final currentUid = context.read<AuthRepository>().currentUser?.uid;
      state = state.copyWith(
        menuAnalysisHistory: currentUid == _historyRepository.ownerId
            ? history
            : const [],
        errorMessage: state.errorMessage == context.l10n.menuHistoryLoadFailed
            ? null
            : state.errorMessage,
      );
    } catch (e) {
      logger.shout('メニュー解析履歴の読み込みに失敗しました: $e');
      if (!mounted || !context.mounted) return;
      // Initial history loading must not make an empty analysis screen look
      // like a failed menu scan. Keep failures in the log and retry on sync.
      if (state.menuAnalysisHistory.isNotEmpty) {
        state = state.copyWith(
          errorMessage: context.l10n.menuHistoryLoadFailed,
        );
      }
    }
  }

  // メニュー解析履歴を保存する
  Future<void> saveMenuAnalysisHistory() async {
    try {
      await _historyRepository.replaceAll(state.menuAnalysisHistory);
    } catch (e) {
      logger.shout('メニュー解析履歴の保存に失敗しました: $e');
      state = state.copyWith(errorMessage: context.l10n.menuHistorySaveFailed);
      rethrow;
    }
  }

  Future<void> _historyWriteQueue = Future<void>.value();

  Future<void> _writeHistory(Future<void> Function() action) {
    final next = _historyWriteQueue.then((_) => action());
    _historyWriteQueue = next.catchError((Object error, StackTrace stackTrace) {
      logger.warning('メニュー履歴の更新に失敗しました: $error');
    });
    return next;
  }

  // 現在の解析結果をメニュー解析履歴に追加する
  Future<void> addCurrentAnalysisToHistory({String? analysisStatus}) {
    final generation = _detailsGeneration;
    return _writeHistory(() async {
      if (!mounted || generation != _detailsGeneration) return;
      await _addCurrentAnalysisToHistory(analysisStatus: analysisStatus);
    });
  }

  Future<void> _addCurrentAnalysisToHistory({String? analysisStatus}) async {
    if (state.extractedSakes.isEmpty) return;
    final analysisId = _activeAnalysisId ??=
        'history_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
    final analysisDate = _activeAnalysisDate ??= DateTime.now();
    final generation = _detailsGeneration;
    bool isCurrent() => mounted && generation == _detailsGeneration;
    try {
      final existing = state.menuAnalysisHistory
          .where((item) => item.id == analysisId)
          .firstOrNull;
      String? imagePath = existing?.imagePath;
      if (imagePath == null && state.sakeImage != null) {
        try {
          imagePath = await ImageCropperService.saveImagePermanently(
            state.sakeImage!,
            'menu',
          );
        } catch (e) {
          // 画像の複製失敗だけで、抽出済みの商品名まで失わない。
          logger.warning('メニュー履歴画像の保存に失敗しました: $e');
        }
      }
      if (!isCurrent()) return;
      final savedSakes = buildMenuHistorySakes(
        extracted: state.extractedSakes
            .where((sake) => sake.name?.trim().isNotEmpty == true)
            .map((sake) => (name: sake.name!.trim(), type: sake.type))
            .toList(growable: false),
        resolved: (state.sakes ?? const <Sake>[])
            .where((sake) => sake.name?.trim().isNotEmpty == true)
            .map(
              (sake) => (
                sakeId: sake.sakeId,
                name: sake.name!.trim(),
                type: sake.type,
              ),
            )
            .toList(growable: false),
        nameMapping: state.nameMapping,
        matchPercents: state.matchPercents,
        details: rowDetails,
        tasteProfiles: state.tasteProfiles,
      );
      final newHistoryItem = MenuAnalysisHistoryItem(
        id: analysisId,
        date: analysisDate,
        storeName: _analysisPlace?.displayName ?? existing?.storeName,
        drinkingPlace: _analysisPlace ?? existing?.drinkingPlace,
        sakes: savedSakes,
        imagePath: imagePath,
        analysisStatus:
            analysisStatus ??
            (state.resolutionCandidates.isEmpty &&
                    state.unverifiedNames.isEmpty &&
                    state.extractedSakes
                        .where((sake) => sake.name?.trim().isNotEmpty == true)
                        .every(
                          (sake) => state.nameMapping.containsKey(
                            menuRowKey(sake.name, sake.type),
                          ),
                        )
                ? 'complete'
                : 'partial'),
      );
      await _historyRepository.upsert(newHistoryItem);
      if (!isCurrent()) return;
      _scheduleHistorySync();
      final updatedHistory = [
        newHistoryItem,
        ...state.menuAnalysisHistory.where((item) => item.id != analysisId),
      ];
      updatedHistory.sort((a, b) => b.date.compareTo(a.date));
      _pendingHistoryItem = null;
      state = state.copyWith(
        menuAnalysisHistory: updatedHistory.toList(growable: false),
        errorMessage: state.errorMessage == context.l10n.menuHistorySaveFailed
            ? null
            : state.errorMessage,
      );
      logger.info('メニュー解析履歴に追加しました: ${newHistoryItem.id}');
    } catch (e) {
      if (!isCurrent()) return;
      logger.shout('メニュー解析履歴への追加に失敗しました: $e');
      _pendingHistoryItem = MenuAnalysisHistoryItem(
        id: analysisId,
        date: analysisDate,
        drinkingPlace: _analysisPlace,
        storeName: _analysisPlace?.displayName,
        sakes: buildMenuHistorySakes(
          extracted: state.extractedSakes
              .where((sake) => sake.name?.trim().isNotEmpty == true)
              .map((sake) => (name: sake.name!.trim(), type: sake.type))
              .toList(growable: false),
          resolved: const [],
          nameMapping: const {},
          matchPercents: const {},
        ),
        imagePath: state.sakeImage?.path,
        analysisStatus: analysisStatus ?? 'partial',
      );
      state = state.copyWith(errorMessage: context.l10n.menuHistorySaveFailed);
    }
  }

  Future<void> retrySaveMenuAnalysisHistory() async {
    final pending = _pendingHistoryItem;
    if (pending == null) return;
    try {
      await _historyRepository.upsert(pending);
      _scheduleHistorySync();
      final updated = [
        pending,
        ...state.menuAnalysisHistory.where((item) => item.id != pending.id),
      ]..sort((a, b) => b.date.compareTo(a.date));
      _pendingHistoryItem = null;
      state = state.copyWith(
        menuAnalysisHistory: updated.toList(growable: false),
        errorMessage: null,
      );
    } catch (e) {
      logger.shout('メニュー解析履歴の再保存に失敗しました: $e');
      state = state.copyWith(errorMessage: context.l10n.menuHistorySaveFailed);
    }
  }

  /// SharedPreferencesの旧一括履歴を、1件単位の永続ストレージへ移行する。
  Future<void> migrateMenuAnalysisImages() async {
    try {
      await _historyRepository.migrateLegacy();
    } catch (e) {
      logger.shout('メニュー解析履歴の画像の移行に失敗しました: $e');
      if (mounted && context.mounted && state.menuAnalysisHistory.isNotEmpty) {
        state = state.copyWith(
          errorMessage: context.l10n.menuHistoryLoadFailed,
        );
      }
    }
  }

  final Set<String> _historyDetailsLoading = {};

  Future<void> restoreHistoryDetails(String historyId) async {
    final item = state.menuAnalysisHistory
        .where((item) => item.id == historyId)
        .firstOrNull;
    if (item == null || !_historyDetailsLoading.add(historyId)) return;
    try {
      final ids = item.sakes
          .where((sake) => sake.details == null || sake.tasteProfile == null)
          .map((sake) => sake.sakeId)
          .whereType<int>()
          .where((id) => id > 0)
          .toSet()
          .take(50)
          .toList();
      if (ids.isEmpty) return;
      final response = await read<ApiClient>().fetchMenuHistoryDetails({
        'sakeIds': ids,
        'locale': await resolveAppLocaleLanguageCode(),
      });
      if (!mounted || !response.isSuccessful) return;
      final overviews = ((response.body as Map)['details'] as List)
          .map(
            (row) =>
                SakeOverview.fromJson(Map<String, dynamic>.from(row as Map)),
          )
          .toList();
      await _writeHistory(() async {
        if (!mounted) return;
        final latest = state.menuAnalysisHistory
            .where((item) => item.id == historyId)
            .firstOrNull;
        if (latest == null) return;
        final myPage = read<MyPageNotifier>().state;
        final preference = menuTastePreference(
          profile: myPage.tasteProfile,
          preferences: myPage.preferences,
        );
        final sakes = latest.sakes.map((sake) {
          final overview = overviews
              .where((detail) => detail.sake.sakeId == sake.sakeId)
              .firstOrNull;
          if (overview == null) return sake;
          final profile = sake.tasteProfile ?? overview.master.tasteProfile;
          final percent =
              sake.matchPercent ??
              calculateOptionalSakeTasteMatchPercent(
                profile: profile,
                preference: preference,
              );
          return SavedSake(
            name: sake.name,
            type: sake.type,
            extractedName: sake.extractedName,
            sakeId: sake.sakeId,
            matchPercent: percent,
            recommendationBasis: sake.recommendationBasis,
            isRecommended: percent == null ? sake.isRecommended : percent >= 70,
            details: sake.details ?? overview.sake,
            tasteProfile: profile,
          );
        }).toList();
        final updated = latest.copyWith(sakes: sakes);
        await _historyRepository.upsert(updated);
        _scheduleHistorySync();
        if (!mounted) return;
        state = state.copyWith(
          menuAnalysisHistory: state.menuAnalysisHistory
              .map((item) => item.id == historyId ? updated : item)
              .toList(),
        );
      });
    } catch (error) {
      logger.warning('以前のメニュー履歴の詳細補完に失敗しました: $error');
    } finally {
      _historyDetailsLoading.remove(historyId);
    }
  }

  Future<void> setHistoryPlace(String historyId, DrinkingPlace? place) =>
      _writeHistory(() => _setHistoryPlace(historyId, place));

  Future<void> _setHistoryPlace(String historyId, DrinkingPlace? place) async {
    final item = state.menuAnalysisHistory.firstWhere(
      (item) => item.id == historyId,
    );
    final updated = item.copyWith(
      drinkingPlace: place,
      clearDrinkingPlace: place == null,
      clearStoreName: place == null,
      storeName: place?.displayName,
    );
    await _historyRepository.upsert(updated);
    if (historyId == _activeAnalysisId) _analysisPlace = place;
    _scheduleHistorySync();
    if (!mounted) return;
    state = state.copyWith(
      menuAnalysisHistory: state.menuAnalysisHistory
          .map((item) => item.id == historyId ? updated : item)
          .toList(),
    );
  }

  // 店舗名を設定する
  Future<void> setStoreName(String historyId, String storeName) async {
    try {
      final updatedHistory = state.menuAnalysisHistory.map((item) {
        if (item.id == historyId) {
          return item.copyWith(storeName: storeName);
        }
        return item;
      }).toList();
      final updatedItem = updatedHistory.firstWhere(
        (item) => item.id == historyId,
      );
      await _historyRepository.upsert(updatedItem);
      _scheduleHistorySync();
      state = state.copyWith(
        menuAnalysisHistory: updatedHistory,
        isEditingStoreName: false,
      );
      logger.info('店舗名を設定しました: $historyId, $storeName');
    } catch (e) {
      logger.shout('店舗名の設定に失敗しました: $e');
      state = state.copyWith(errorMessage: context.l10n.menuHistorySaveFailed);
    }
  }

  // 履歴項目を選択する
  void selectHistoryItem(String? historyId) {
    AppAnalytics.instance.event('menu', 'history');
    state = state.copyWith(selectedHistoryItemId: historyId);
  }

  // 店舗名の編集状態を設定する
  void setEditingStoreName(bool isEditing) {
    state = state.copyWith(isEditingStoreName: isEditing);
  }

  // 履歴項目を削除する
  Future<void> deleteHistoryItem(String historyId) =>
      _writeHistory(() => _deleteHistoryItem(historyId));

  Future<void> _deleteHistoryItem(String historyId) async {
    try {
      // 削除対象の履歴項目を取得
      final itemToDelete = state.menuAnalysisHistory.firstWhere(
        (item) => item.id == historyId,
        orElse: () => throw Exception('削除対象の履歴項目が見つかりませんでした'),
      );
      await _historyRepository.delete(historyId);
      _scheduleHistorySync();

      // ファイルが存在する場合は削除を試みる
      if (itemToDelete.imagePath != null) {
        final file = File(itemToDelete.imagePath!);
        if (file.existsSync()) {
          try {
            await file.delete();
            logger.info('画像ファイルを削除しました: ${itemToDelete.imagePath}');
          } catch (e) {
            logger.warning('画像ファイルの削除に失敗しました: $e');
          }
        }
      }

      // 削除対象の履歴項目を除外した新しいリストを作成
      final updatedHistory = state.menuAnalysisHistory
          .where((item) => item.id != historyId)
          .toList();

      state = state.copyWith(menuAnalysisHistory: updatedHistory);
      logger.info('メニュー解析履歴を削除しました: $historyId');
    } catch (e) {
      logger.shout('メニュー解析履歴の削除に失敗しました: $e');
      state = state.copyWith(errorMessage: context.l10n.menuHistorySaveFailed);
      rethrow;
    }
  }
}

AnalysisReason _menuFailureReason(Object error) {
  if (error is TimeoutException) {
    return AnalysisReason.timeout;
  }
  if (error is SocketException ||
      error is http.ClientException ||
      error is HandshakeException) {
    return AnalysisReason.network;
  }
  if (error is SakeCandidateResolutionException) {
    if (error.code == 'stream_disconnected') {
      return AnalysisReason.network;
    }
    if (error.code == 'server_stream_error') {
      return AnalysisReason.server;
    }
    if (error.code == 'daily_analysis_limit') {
      return AnalysisReason.quotaDaily;
    }
    if (error.code == 'analysis_busy') {
      return AnalysisReason.analysisBusy;
    }
    if (error.statusCode == 429) {
      return AnalysisReason.rateLimited;
    }
    if ((error.statusCode ?? 0) >= 500) {
      return AnalysisReason.server;
    }
    return AnalysisReason.invalidResponse;
  }
  return AnalysisReason.unknownError;
}
