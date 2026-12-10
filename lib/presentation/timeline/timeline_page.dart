import '../../common/localization/fixed_ui_localizations.dart';
import 'package:mola_gemini_flutter_template/common/analytics/app_analytics.dart';
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_state_notifier/flutter_state_notifier.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import '../../common/utils/snack_bar_utils.dart';
import '../../common/localization/localization_extensions.dart';
import '../../domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import '../../domain/notifier/favorite/favorite_notifier.dart';
import '../../domain/notifier/my_page/my_page_notifier.dart';
import '../../domain/notifier/saved_sake/saved_sake_notifier.dart';
import '../../domain/repository/place_map_repository.dart';
import '../../domain/repository/sake_scan_repository.dart';
import '../../domain/eintities/sake_label_scan.dart';
import '../common/widgets/sake_card_rail.dart';
import '../app_page_notifier.dart';
import '../common/widgets/guest_limit_dialog.dart';
import '../common/widgets/primary_app_bar.dart';
import '../sake_map/sake_master_detail_page.dart';
import '../main_search/main_search_page.dart';
import 'envy_result.dart';
import 'timeline_envy_ranking_page.dart';
import 'timeline_page_notifier.dart';

class TimelinePage extends StatelessWidget {
  const TimelinePage._({super.key, required this.feedType});

  final TimelineFeedType feedType;

  static Widget wrapped() {
    return _build(feedType: TimelineFeedType.public);
  }

  static Widget myPosts() {
    return _build(feedType: TimelineFeedType.mine);
  }

  static Widget _build({required TimelineFeedType feedType}) {
    return MultiProvider(
      providers: [
        StateNotifierProvider<TimelinePageNotifier, TimelinePageState>(
          create: (_) => TimelinePageNotifier(feedType: feedType),
        ),
      ],
      child: TimelinePage._(feedType: feedType),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _TimelinePageContent(feedType: feedType);
  }
}

class _TimelinePageContent extends StatefulWidget {
  const _TimelinePageContent({required this.feedType});

  final TimelineFeedType feedType;

  @override
  State<_TimelinePageContent> createState() => _TimelinePageContentState();
}

class _TimelinePageContentState extends State<_TimelinePageContent> {
  static const _envyTutorialPrefKey = 'timeline_envy_button_tutorial_shown';
  final GlobalKey _envyCoachMarkKey = GlobalKey();
  TutorialCoachMark? _tutorialCoachMark;
  bool _hasShownTutorial = false;
  bool _isTutorialVisible = false;
  bool _isTutorialScheduled = false;
  bool _hasLoadedTutorialPreference = false;
  final Set<String> _deletingPostIds = {};
  final Map<int, Future<SakeTasteProfileDetails?>> _tasteProfiles = {};

  // Only fetch newly loaded IDs, in the profile API's supported batch size.
  // This never invokes detail enrichment or AI analysis.
  void _loadTasteProfiles(List<Sake> sakes) {
    final missing = sakes
        .map((sake) => sake.sakeId ?? 0)
        .where((id) => id > 0 && !_tasteProfiles.containsKey(id))
        .toSet()
        .toList();
    for (var start = 0; start < missing.length; start += 50) {
      final ids = missing.skip(start).take(50).toList();
      final batch = context
          .read<SakeScanRepository>()
          .fetchTasteProfiles(ids)
          .catchError((Object _) => <int, SakeTasteProfileDetails>{});
      for (final id in ids) {
        _tasteProfiles[id] = batch.then((profiles) => profiles[id]);
      }
    }
  }

  Future<void> _refreshTimeline() async {
    _tasteProfiles.clear();
    await context.read<TimelinePageNotifier>().refresh();
    if (mounted) setState(() {});
  }

  Future<void> _deletePost(Sake sake) async {
    final id = sake.savedId;
    if (id == null || id.isEmpty || _deletingPostIds.contains(id)) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.uiText('タイムラインから削除しますか？')),
        content: Text(
          context.uiText('保存したお酒・写真・感想などの記録は残ります。Xに投稿済みの内容は削除されません。'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.uiText('キャンセル')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              context.uiText('削除'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || _deletingPostIds.contains(id)) return;
    setState(() => _deletingPostIds.add(id));
    try {
      final success = await context
          .read<SavedSakeNotifier>()
          .updateTimelineVisibility(savedId: id, isPublic: false);
      if (!mounted) return;
      if (!success) throw StateError('投稿を削除できませんでした。');
      context.read<TimelinePageNotifier>().removePost(id);
      SnackBarUtils.showInfoSnackBar(
        context,
        message: context.uiText('タイムラインから削除しました。'),
      );
    } catch (_) {
      if (mounted) {
        SnackBarUtils.showWarningSnackBar(
          context,
          message: context.uiText('削除できませんでした。もう一度お試しください。'),
        );
      }
    } finally {
      if (mounted) setState(() => _deletingPostIds.remove(id));
    }
  }

  bool _isTimelineTabActive(BuildContext context) {
    try {
      return context.select((AppPageState state) => state.currentIndex == 3);
    } on ProviderNotFoundException {
      return false;
    }
  }

  bool _hasReadTimelineIntro(BuildContext context) {
    try {
      return context.select((AppPageState state) => state.hasReadTimelineIntro);
    } on ProviderNotFoundException {
      return false;
    }
  }

  @override
  void initState() {
    super.initState();
    _restoreTutorialPreference();
  }

  @override
  void dispose() {
    _tutorialCoachMark?.finish();
    super.dispose();
  }

  void _scheduleEnvyCoachMark(bool shouldShow) {
    if (!shouldShow ||
        _hasShownTutorial ||
        _isTutorialVisible ||
        _isTutorialScheduled ||
        !_hasLoadedTutorialPreference) {
      return;
    }
    _isTutorialScheduled = true;
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) {
        _isTutorialScheduled = false;
        return;
      }
      _isTutorialScheduled = false;
      _showEnvyCoachMark();
    });
  }

  void _showEnvyCoachMark() {
    if (!mounted || _hasShownTutorial || _isTutorialVisible) {
      return;
    }
    final targetContext = _envyCoachMarkKey.currentContext;
    final renderObject = targetContext?.findRenderObject();
    if (renderObject == null || !renderObject.attached) {
      _scheduleEnvyCoachMark(true);
      return;
    }
    _tutorialCoachMark = TutorialCoachMark(
      targets: _buildEnvyTargets(),
      alignSkip: Alignment.topRight,
      textSkip: context.l10n.understood,
      colorShadow: Colors.black87,
      opacityShadow: 0.85,
      onFinish: _markTutorialComplete,
      onSkip: () {
        _markTutorialComplete();
        return true;
      },
    )..show(context: context);
    _isTutorialVisible = true;
  }

  void _markTutorialComplete() {
    _isTutorialVisible = false;
    _hasShownTutorial = true;
    _tutorialCoachMark = null;
    unawaited(_persistTutorialShown());
  }

  Future<void> _restoreTutorialPreference() async {
    final prefs = await SharedPreferences.getInstance();
    final hasShown = prefs.getBool(_envyTutorialPrefKey) ?? false;
    if (mounted) {
      setState(() {
        _hasShownTutorial = hasShown;
        _hasLoadedTutorialPreference = true;
      });
    } else {
      _hasShownTutorial = hasShown;
      _hasLoadedTutorialPreference = true;
    }
  }

  Future<void> _persistTutorialShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_envyTutorialPrefKey, true);
  }

  List<TargetFocus> _buildEnvyTargets() {
    return [
      TargetFocus(
        identify: 'timeline-envy-button',
        keyTarget: _envyCoachMarkKey,
        shape: ShapeLightFocus.Circle,
        paddingFocus: 12,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            child: _buildEnvyCoachMarkContent(),
          ),
        ],
      ),
    ];
  }

  Widget _buildEnvyCoachMarkContent() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.envyTutorialTitle,
              style: const TextStyle(
                color: Color(0xFF1D3567),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.envyTutorialDescription,
              style: const TextStyle(
                color: Color(0xFF1D3567),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feedType = widget.feedType;
    final isMyPosts = feedType == TimelineFeedType.mine;
    final title = isMyPosts ? context.l10n.myPosts : context.l10n.everyoneSake;
    final emptyMessage = isMyPosts
        ? context.l10n.myPostsEmpty
        : context.l10n.publicTimelineEmpty;
    final bool isTimelineTabActive = _isTimelineTabActive(context);
    final bool hasReadTimelineIntro = _hasReadTimelineIntro(context);
    final notifier = context.watch<TimelinePageNotifier>();
    final isLoading = context.select(
      (TimelinePageState state) => state.isLoading,
    );
    final isRefreshing = context.select(
      (TimelinePageState state) => state.isRefreshing,
    );
    final sakes = context.select((TimelinePageState state) => state.sakes);
    if (Provider.of<MyPageState?>(context)?.tasteProfile != null) {
      _loadTasteProfiles(sakes);
    }
    final errorMessage = context.select(
      (TimelinePageState state) => state.errorMessage,
    );

    final savedNotifier = context.read<SavedSakeNotifier>();
    final favoriteNotifier = context.read<FavoriteNotifier>();
    final savedList = context.select(
      (SavedSakeState state) => state.bookmarkedSakes,
    );
    final favoriteList = context.select(
      (FavoriteState state) => state.myFavoriteList,
    );
    final enviedIds = context.select(
      (TimelinePageState state) => state.enviedIds,
    );
    final pendingEnvies = context.select(
      (TimelinePageState state) => state.pendingEnvyIds,
    );
    final pendingReports = context.select(
      (TimelinePageState state) => state.pendingReportIds,
    );
    final hasMore = context.select((TimelinePageState state) => state.hasMore);
    final isLoadingMore = context.select(
      (TimelinePageState state) => state.isLoadingMore,
    );

    Future<bool> ensureLoggedIn() async {
      if (notifier.isLoggedIn) {
        return true;
      }
      await GuestLimitDialog.show(
        context,
        title: context.l10n.timelineLoginTitle,
        message: context.l10n.timelineLoginMessage,
      );
      return false;
    }

    final bool showInitialLoading = isLoading && sakes.isEmpty && !isRefreshing;
    final bool showErrorState = errorMessage != null && sakes.isEmpty;
    final bool showFallback = sakes.isEmpty;
    final bool showLoadingIndicator = !showFallback && isLoadingMore;
    final bool showRankingShortcut = feedType == TimelineFeedType.public;
    final int rankingOffset = showRankingShortcut ? 1 : 0;
    final int baseItemCount = showFallback
        ? 1
        : sakes.length + (showLoadingIndicator ? 1 : 0);
    final int itemCount = rankingOffset + baseItemCount;
    final bool shouldShowEnvyTutorial =
        isTimelineTabActive &&
        hasReadTimelineIntro &&
        feedType == TimelineFeedType.public &&
        sakes.isNotEmpty &&
        !showFallback;
    _scheduleEnvyCoachMark(shouldShowEnvyTutorial);

    Widget buildFallbackItem() {
      if (showInitialLoading) {
        return const Padding(
          padding: EdgeInsets.only(top: 80),
          child: Center(child: CircularProgressIndicator(color: Colors.white)),
        );
      }
      if (showErrorState) {
        return _TimelineMessageView(
          message: errorMessage == null
              ? context.l10n.dataFetchFailed
              : localizeLegacyMessage(context.l10n, errorMessage),
          actionLabel: context.l10n.reload,
          onPressed: () => notifier.fetchTimeline(isRefresh: false),
        );
      }
      return _TimelineMessageView(message: emptyMessage);
    }

    Widget buildCard(int index, {GlobalKey? envyCoachMarkKey}) {
      final sake = sakes[index];
      final normalizedName = sake.name?.trim().isNotEmpty == true
          ? sake.name!.trim()
          : context.l10n.unknownName;
      final envyKey = TimelinePageNotifier.envyKey(sake);
      final savedId = sake.savedId?.trim();
      final isSaved = savedList.any((item) {
        final hasSameId =
            item.savedId != null &&
            sake.savedId != null &&
            item.savedId == sake.savedId;
        if (hasSameId) {
          return true;
        }
        final itemName = item.name?.trim().isNotEmpty == true
            ? item.name!.trim()
            : context.l10n.unknownName;
        final itemType = item.type?.trim();
        final targetType = sake.type?.trim();
        return itemName == normalizedName && itemType == targetType;
      });
      final isFavorite = favoriteList.any(
        (item) => item.name.trim() == normalizedName && item.type == sake.type,
      );
      final isEnvied = envyKey.isNotEmpty && enviedIds.contains(envyKey);
      final isEnvyPending =
          envyKey.isNotEmpty && pendingEnvies.contains(envyKey);
      final envyCount = sake.envyCount;
      final isReportPending =
          savedId != null && pendingReports.contains(savedId);
      final bool canSendEnvy =
          feedType != TimelineFeedType.mine && envyKey.isNotEmpty;
      final bool canReport =
          feedType != TimelineFeedType.mine &&
          savedId != null &&
          savedId.isNotEmpty;

      return TimelineSakeCard(
        sake: sake,
        profileFuture: _tasteProfiles[sake.sakeId],
        onDelete: isMyPosts && savedId != null && savedId.isNotEmpty
            ? () => _deletePost(sake)
            : null,
        isDeleting: _deletingPostIds.contains(savedId),
        isSaved: isSaved,
        isFavorite: isFavorite,
        isEnvied: isEnvied,
        isEnvyPending: isEnvyPending,
        envyCoachMarkKey: envyCoachMarkKey,
        envyCount: envyCount,
        isReportPending: isReportPending,
        onOpenDetails: () async {
          AppAnalytics.instance.event('timeline', 'detail');
          if ((sake.sakeId ?? 0) <= 0) {
            await Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => Scaffold(
                  backgroundColor: const Color(0xFF1D3567),
                  appBar: PrimaryAppBar(title: context.uiText('日本酒検索')),
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: MasterSakeSearchPanel(initialQuery: normalizedName),
                  ),
                ),
              ),
            );
            return;
          }
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => SakeMasterDetailPage(
                venueSake: VenueSake(
                  sakeId: sake.sakeId,
                  name: normalizedName,
                  brewery: sake.brewery,
                  type: sake.type,
                  recordCount: 0,
                  primaryImageUrl: sake.primaryImageUrl,
                  thumbnailImageUrl: sake.thumbnailImageUrl,
                ),
              ),
            ),
          );
          if (context.mounted) await notifier.refresh();
        },
        onToggleSaved: () async {
          if (!await ensureLoggedIn()) {
            return;
          }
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

          final normalized = sake.copyWith(
            savedId: null,
            name: normalizedName,
            impression: null,
            userTags: null,
          );
          final shouldShowSavedToast = !isSaved;
          try {
            final changed = await savedNotifier.toggleSavedSake(normalized);
            if (!context.mounted) {
              return;
            }
            if (!changed) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.uiText('保存状態を変更できませんでした。もう一度お試しください。')),
                ),
              );
              return;
            }
            if (shouldShowSavedToast) {
              SnackBarUtils.showInfoSnackBar(
                context,
                message: context.l10n.savedToMyPage,
              );
            }
          } on SavedSakeGuestLimitReachedException {
            await GuestLimitDialog.showSavedSakeLimit(
              context,
              maxCount: SavedSakeNotifier.guestSavedLimit,
            );
          } on SavedSakeMemberLimitReachedException {
            SnackBarUtils.showWarningSnackBar(
              context,
              message: context.l10n.savedSakeLimit(
                SavedSakeNotifier.memberSavedLimit,
              ),
            );
          }
        },
        onToggleFavorite: () async {
          if (!await ensureLoggedIn()) {
            return;
          }
          final favoriteSake = FavoriteSake(
            sakeId: sake.sakeId,
            name: normalizedName,
            type: sake.type,
          );

          if (!isFavorite && favoriteNotifier.hasReachedGuestLimit) {
            await GuestLimitDialog.showFavoriteLimit(
              context,
              maxCount: FavoriteNotifier.guestFavoriteLimit,
            );
            return;
          }

          try {
            await favoriteNotifier.addOrRemoveFavorite(favoriteSake);
          } on FavoriteGuestLimitReachedException {
            await GuestLimitDialog.showFavoriteLimit(
              context,
              maxCount: FavoriteNotifier.guestFavoriteLimit,
            );
          }
        },
        onToggleEnvy: !canSendEnvy
            ? null
            : () async {
                final result = await notifier.incrementEnvy(sake);
                switch (result) {
                  case EnvyResult.success:
                    SnackBarUtils.showInfoSnackBar(
                      context,
                      message: context.l10n.envySent,
                    );
                    break;
                  case EnvyResult.failed:
                    SnackBarUtils.showWarningSnackBar(
                      context,
                      message: context.l10n.envySendFailed,
                    );
                    break;
                  case EnvyResult.already:
                    SnackBarUtils.showInfoSnackBar(
                      context,
                      message: context.l10n.envyAlready,
                    );
                    break;
                  case EnvyResult.pending:
                    break;
                }
              },
        onBlock: !canReport
            ? null
            : () async {
                if (!await ensureLoggedIn() || !context.mounted) return;
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(context.uiText('このユーザーをブロックしますか？')),
                    content: Text(
                      context.uiText('このユーザーの投稿が表示されなくなります。マイページの設定から解除できます。'),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(context.uiText('キャンセル')),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(context.uiText('ブロックする')),
                      ),
                    ],
                  ),
                );
                if (confirmed != true || !context.mounted) return;
                try {
                  await notifier.blockUser(sake);
                  if (context.mounted)
                    SnackBarUtils.showInfoSnackBar(
                      context,
                      message: context.uiText('ブロックしました。'),
                    );
                } catch (_) {
                  if (context.mounted)
                    SnackBarUtils.showWarningSnackBar(
                      context,
                      message: context.uiText('ブロックできませんでした。もう一度お試しください。'),
                    );
                }
              },
        onReport: !canReport
            ? null
            : () async {
                if (!await ensureLoggedIn()) {
                  return;
                }
                if (!context.mounted) {
                  return;
                }
                final confirmed = await _TimelineReportConfirmDialog.show(
                  context,
                );
                if (!confirmed || !context.mounted) {
                  return;
                }
                final result = await notifier.reportSavedSake(sake);
                if (!context.mounted) {
                  return;
                }
                switch (result) {
                  case ReportResult.success:
                    SnackBarUtils.showInfoSnackBar(
                      context,
                      message: context.l10n.reportAccepted,
                    );
                    break;
                  case ReportResult.already:
                    SnackBarUtils.showInfoSnackBar(
                      context,
                      message: context.l10n.reportAlready,
                    );
                    break;
                  case ReportResult.pending:
                    break;
                  case ReportResult.unauthenticated:
                    await ensureLoggedIn();
                    break;
                  case ReportResult.failed:
                    SnackBarUtils.showWarningSnackBar(
                      context,
                      message: context.l10n.reportFailed,
                    );
                    break;
                }
              },
      );
    }

    final listView = ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (showRankingShortcut && index == 0) {
          return _TimelineRankingShortcut(
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TimelineEnvyRankingPage.wrapped(),
                ),
              );
            },
          );
        }
        final dataIndex = index - rankingOffset;
        if (showFallback) {
          if (dataIndex == 0) {
            return buildFallbackItem();
          }
          return const SizedBox.shrink();
        }
        if (showLoadingIndicator && dataIndex >= sakes.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            ),
          );
        }
        final attachTutorialKey =
            feedType == TimelineFeedType.public && dataIndex == 0;
        return buildCard(
          dataIndex,
          envyCoachMarkKey: attachTutorialKey ? _envyCoachMarkKey : null,
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 16),
    );

    final scrollable = NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.axis == Axis.vertical &&
            (notification is ScrollUpdateNotification ||
                notification is OverscrollNotification)) {
          final bool shouldLoadMore =
              !showFallback &&
              hasMore &&
              !isLoading &&
              !isRefreshing &&
              !isLoadingMore &&
              notification.metrics.extentAfter < 200;
          if (shouldLoadMore) {
            notifier.loadMore();
          }
        }
        return false;
      },
      child: listView,
    );

    final bool showBackButton = feedType == TimelineFeedType.mine;
    final bool showShortcutButton = feedType == TimelineFeedType.public;
    final navigator = Navigator.of(context);

    Widget? leadingButton;
    double? leadingWidth;
    if (showShortcutButton) {
      leadingButton = _TimelineHeaderShortcutButton(
        icon: Icons.person_outline,
        label: context.l10n.myPosts,
        color: const Color(0xFFFFD54F),
        onTap: () async {
          if (!await ensureLoggedIn()) {
            return;
          }
          await Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => TimelinePage.myPosts()));
        },
      );
      // The public feed is reached from Home; keep a way back alongside My posts.
      final appState = Provider.of<AppPageState?>(context);
      if (appState?.currentIndex == 3) {
        leadingButton = Row(
          children: [
            IconButton(
              tooltip: context.l10n.navigationHome,
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => context.read<AppPageNotifier>().onTabTapped(0),
            ),
            Expanded(child: leadingButton),
          ],
        );
        leadingWidth = 138;
      } else {
        leadingWidth = 90;
      }
    } else if (showBackButton) {
      leadingButton = _TimelineHeaderShortcutButton(
        icon: Icons.arrow_back_ios_new,
        label: context.l10n.everyoneSake,
        color: const Color(0xFFFFD54F),
        onTap: () {
          if (navigator.canPop()) {
            navigator.pop();
          }
        },
      );
      leadingWidth = 90;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1D3567),
      appBar: PrimaryAppBar(
        title: title,
        automaticallyImplyLeading: leadingButton == null && showBackButton,
        leadingWidth: leadingWidth,
        leading: leadingButton,
        actions: [
          IconButton(
            tooltip: context.l10n.refresh,
            icon: isRefreshing || isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.refresh, color: Colors.white),
            onPressed: isRefreshing || isLoading ? null : _refreshTimeline,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          color: Colors.white,
          backgroundColor: const Color(0xFF1D3567),
          onRefresh: _refreshTimeline,
          child: scrollable,
        ),
      ),
    );
  }
}

class _TimelineHeaderShortcutButton extends StatelessWidget {
  const _TimelineHeaderShortcutButton({
    required this.onTap,
    required this.icon,
    required this.label,
    required this.color,
  });

  final VoidCallback onTap;
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          width: 72,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimelineRankingShortcut extends StatelessWidget {
  const _TimelineRankingShortcut({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFFFD54F).withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.emoji_events, color: Color(0xFFFFD54F)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.envyRankingTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.envyRankingSubtitle,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white70),
          ],
        ),
      ),
    );
  }
}

class TimelineSakeCard extends StatefulWidget {
  const TimelineSakeCard({
    super.key,
    required this.sake,
    required this.isSaved,
    required this.isFavorite,
    required this.envyCount,
    required this.isEnvied,
    required this.isEnvyPending,
    this.envyCoachMarkKey,
    this.isReportPending = false,
    required this.onToggleSaved,
    required this.onToggleFavorite,
    this.onToggleEnvy,
    this.onReport,
    this.onBlock,
    this.onOpenDetails,
    this.onDelete,
    this.isDeleting = false,
    this.profileFuture,
  });

  final Sake sake;
  final Future<SakeTasteProfileDetails?>? profileFuture;
  final bool isSaved;
  final bool isFavorite;
  final int envyCount;
  final bool isEnvied;
  final bool isEnvyPending;
  final GlobalKey? envyCoachMarkKey;
  final bool isReportPending;
  final VoidCallback onToggleSaved;
  final VoidCallback onToggleFavorite;
  final VoidCallback? onToggleEnvy;
  final VoidCallback? onReport;
  final VoidCallback? onBlock;
  final VoidCallback? onOpenDetails;
  final VoidCallback? onDelete;
  final bool isDeleting;

  @override
  State<TimelineSakeCard> createState() => _TimelineSakeCardState();
}

class _TimelineSakeCardState extends State<TimelineSakeCard> {
  bool _isTasteExpanded = false;

  @override
  Widget build(BuildContext context) {
    final sake = widget.sake;
    final imagePath = (sake.imagePaths?.isNotEmpty ?? false)
        ? sake.imagePaths!.first
        : null;
    final typeText = sake.type ?? (sake.types?.join(' / '));
    final tasteText = sake.description?.trim();
    final hasTaste = tasteText != null && tasteText.isNotEmpty;
    final timelineComment = sake.timelineComment?.trim();
    final hasTimelineComment = timelineComment?.isNotEmpty == true;
    const bodyStyle = TextStyle(color: Colors.white, fontSize: 13, height: 1.4);
    final displayedEnvyCount = widget.envyCount < 0 ? 0 : widget.envyCount;
    final isEnvied = widget.isEnvied;
    final isEnvyPending = widget.isEnvyPending;
    final bool isInteractable =
        widget.onToggleEnvy != null && !isEnvied && !isEnvyPending;
    final Color envyButtonColor;
    if (isEnvyPending) {
      envyButtonColor = Colors.black45;
    } else if (isEnvied) {
      envyButtonColor = Colors.pinkAccent;
    } else if (!isInteractable) {
      envyButtonColor = Colors.black26;
    } else {
      envyButtonColor = Colors.black.withOpacity(0.45);
    }
    final Color envyIconColor;
    if (isEnvyPending) {
      envyIconColor = Colors.white70;
    } else if (isEnvied) {
      envyIconColor = Colors.white;
    } else if (!isInteractable) {
      envyIconColor = Colors.white38;
    } else {
      envyIconColor = Colors.white70;
    }

    final userName = _resolveUserName(sake);
    final userIconUrl = sake.iconUrl?.trim();
    final hasUserIcon = userIconUrl != null && userIconUrl.isNotEmpty;
    final shouldShowUserInfo = userName.isNotEmpty || hasUserIcon;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onOpenDetails,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                GestureDetector(
                  onTap: widget.onOpenDetails,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AspectRatio(
                      aspectRatio: 3 / 2,
                      child: _buildImage(imagePath),
                    ),
                  ),
                ),
                if (widget.onDelete != null)
                  Positioned(
                    right: -6,
                    top: -8,
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      child: IconButton(
                        tooltip: context.uiText('タイムラインから削除'),
                        onPressed: widget.isDeleting ? null : widget.onDelete,
                        icon: widget.isDeleting
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                      ),
                    ),
                  ),
                if (widget.onReport != null)
                  Positioned(
                    right: -6,
                    top: -8,
                    child: _TimelineReportButton(
                      isPending: widget.isReportPending,
                      onPressed: widget.isReportPending
                          ? null
                          : () async {
                              final action = await showModalBottomSheet<String>(
                                context: context,
                                builder: (context) => SafeArea(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ListTile(
                                        leading: const Icon(
                                          Icons.flag_outlined,
                                        ),
                                        title: Text(context.uiText('投稿を通報する')),
                                        onTap: () =>
                                            Navigator.pop(context, 'report'),
                                      ),
                                      if (widget.onBlock != null)
                                        ListTile(
                                          leading: const Icon(Icons.block),
                                          title: Text(
                                            context.uiText('ユーザーをブロックする'),
                                          ),
                                          onTap: () =>
                                              Navigator.pop(context, 'block'),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                              if (!mounted) return;
                              if (action == 'report') widget.onReport?.call();
                              if (action == 'block') widget.onBlock?.call();
                            },
                    ),
                  ),
                if (shouldShowUserInfo)
                  Positioned(
                    left: -6,
                    top: -8,
                    child: _TimelineUserInfoBadge(
                      username: userName,
                      iconUrl: userIconUrl,
                    ),
                  ),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TimelineCircleIconButton(
                        icon: widget.isSaved
                            ? Icons.bookmark
                            : Icons.bookmark_outline,
                        isActive: widget.isSaved,
                        activeColor: Colors.amberAccent,
                        onTap: widget.onToggleSaved,
                      ),
                      const SizedBox(height: 10),
                      _TimelineCircleIconButton(
                        icon: widget.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        isActive: widget.isFavorite,
                        activeColor: Colors.pinkAccent,
                        onTap: widget.onToggleFavorite,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: isInteractable ? widget.onToggleEnvy : null,
                        child: AnimatedContainer(
                          key: widget.envyCoachMarkKey,
                          duration: const Duration(milliseconds: 180),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: envyButtonColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.25),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: isEnvyPending
                              ? const Padding(
                                  padding: EdgeInsets.all(11),
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white70,
                                    ),
                                    strokeWidth: 2.4,
                                  ),
                                )
                              : Icon(
                                  Icons.thumb_up_alt_rounded,
                                  color: envyIconColor,
                                  size: 22,
                                ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 44,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '$displayedEnvyCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    sake.name?.trim().isNotEmpty == true
                        ? sake.name!.trim()
                        : context.l10n.unknownName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (widget.profileFuture != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, top: 2),
                    child: SakeMatchBadge(
                      profileFuture: widget.profileFuture!,
                      fontSize: 16,
                    ),
                  ),
              ],
            ),
            if (typeText != null && typeText.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  typeText,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            if (sake.brewery != null && sake.brewery!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  sake.brewery!,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            if (hasTimelineComment)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  timelineComment!,
                  key: const Key('timeline-public-comment'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ),
            if (hasTaste)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final tasteContent = context.l10n.tasteLabel(tasteText);
                    final painter = TextPainter(
                      text: TextSpan(text: tasteContent, style: bodyStyle),
                      maxLines: 2,
                      textDirection: Directionality.of(context),
                    )..layout(maxWidth: constraints.maxWidth);
                    final shouldShowToggle = painter.didExceedMaxLines;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tasteContent,
                          maxLines: _isTasteExpanded ? null : 2,
                          overflow: _isTasteExpanded
                              ? TextOverflow.visible
                              : TextOverflow.ellipsis,
                          style: bodyStyle,
                        ),
                        if (shouldShowToggle)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  _isTasteExpanded = !_isTasteExpanded;
                                });
                              },
                              icon: Icon(
                                _isTasteExpanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: Colors.white,
                              ),
                              label: Text(
                                _isTasteExpanded
                                    ? context.l10n.close
                                    : context.l10n.readMore,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                minimumSize: const Size(0, 32),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _resolveUserName(Sake sake) {
    final username = sake.username?.trim();
    if (username != null && username.isNotEmpty) {
      return username;
    }
    final displayName = sake.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }
    return context.l10n.anonymousUser;
  }

  Widget _buildImage(String? path) {
    const backgroundColor = Colors.black;

    Widget buildFallbackIcon(IconData icon) {
      return Icon(icon, color: Colors.white38, size: 40);
    }

    if (path == null || path.isEmpty) {
      return Container(
        color: backgroundColor,
        alignment: Alignment.center,
        child: buildFallbackIcon(Icons.image_not_supported),
      );
    }

    if (_isRemotePath(path)) {
      return Container(
        color: backgroundColor,
        alignment: Alignment.center,
        child: Image.network(
          path,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, progress) {
            if (progress == null) {
              return child;
            }
            return const CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
            );
          },
          errorBuilder: (_, __, ___) => buildFallbackIcon(Icons.broken_image),
        ),
      );
    }

    final file = File(path);
    if (!file.existsSync()) {
      return Container(
        color: backgroundColor,
        alignment: Alignment.center,
        child: buildFallbackIcon(Icons.broken_image),
      );
    }

    return Container(
      color: backgroundColor,
      alignment: Alignment.center,
      child: Image.file(
        file,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.low,
      ),
    );
  }

  bool _isRemotePath(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }
}

class _TimelineCircleIconButton extends StatelessWidget {
  const _TimelineCircleIconButton({
    required this.icon,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  final IconData icon;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = isActive
        ? activeColor.withOpacity(0.28)
        : Colors.black.withOpacity(0.45);
    final Color borderColor = isActive
        ? activeColor.withOpacity(0.65)
        : Colors.white.withOpacity(0.2);
    final Color iconColor = isActive ? activeColor : Colors.white70;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
      ),
    );
  }
}

class _TimelineUserInfoBadge extends StatelessWidget {
  const _TimelineUserInfoBadge({required this.username, this.iconUrl});

  final String username;
  final String? iconUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TimelineUserAvatar(iconUrl: iconUrl),
          const SizedBox(width: 8),
          Text(
            username,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineUserAvatar extends StatelessWidget {
  const _TimelineUserAvatar({this.iconUrl});

  final String? iconUrl;

  @override
  Widget build(BuildContext context) {
    const double size = 28;
    final resolved = iconUrl?.trim();
    if (resolved != null && resolved.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          resolved,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholder(size),
          loadingBuilder: (context, child, progress) {
            if (progress == null) {
              return child;
            }
            return _placeholder(size);
          },
        ),
      );
    }
    return _placeholder(size);
  }

  Widget _placeholder(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFF9E9E9E),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.person, color: Colors.white, size: 18),
    );
  }
}

class _TimelineReportConfirmDialog {
  static Future<bool> show(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1D3567),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            context.l10n.reportPostTitle,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            context.l10n.reportPostDescription,
            style: const TextStyle(color: Colors.white70, height: 1.5),
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                context.l10n.no,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD54F),
                foregroundColor: const Color(0xFF1D3567),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                context.l10n.yes,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }
}

class _TimelineReportButton extends StatelessWidget {
  const _TimelineReportButton({required this.isPending, this.onPressed});

  final bool isPending;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = onPressed != null && !isPending;
    final Widget child;
    if (isPending) {
      child = const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
        ),
      );
    } else {
      child = const Icon(Icons.flag_outlined, color: Colors.white, size: 18);
    }

    return GestureDetector(
      onTap: isEnabled ? onPressed : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: isEnabled ? 1.0 : 0.7,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.7),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.redAccent.withOpacity(0.6)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

class _TimelineMessageView extends StatelessWidget {
  const _TimelineMessageView({
    required this.message,
    this.actionLabel,
    this.onPressed,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Icon(Icons.receipt_long, color: Colors.white54, size: 48),
        const SizedBox(height: 16),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        if (actionLabel != null && onPressed != null) ...[
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withOpacity(0.6)),
            ),
            child: Text(actionLabel!),
          ),
        ],
      ],
    );
  }
}
