import 'package:mola_gemini_flutter_template/common/analytics/app_analytics.dart';
import 'dart:io';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import '../../domain/notifier/favorite/favorite_notifier.dart';
import '../../domain/notifier/auth/auth_notifier.dart';
import '../../domain/notifier/my_page/my_page_notifier.dart';
import '../../domain/notifier/saved_sake/saved_sake_notifier.dart';
import '../../domain/eintities/preferences/taste_preference_profile.dart';
import '../../common/assets.dart';
import '../../common/localization/app_locale_controller.dart';
import '../../common/localization/localization_extensions.dart';
import '../../common/utils/sake_image_utils.dart';
import '../common/help/my_page_feature_guide.dart';
import '../common/dialogs/sake_preferences_dialog.dart';
import '../common/widgets/primary_app_bar.dart';
import '../auth/email_link_auth_page.dart';
import '../timeline/timeline_page.dart';
import '../../domain/repository/place_map_repository.dart';
import '../../domain/repository/sake_scan_repository.dart';
import '../../domain/eintities/sake_label_scan.dart';
import '../sake_map/sake_master_detail_page.dart';
import '../sake_picks/picks_editor.dart';
import 'account_settings_page.dart';
import 'my_records_page.dart';
import 'widgets/blocked_users_dialog.dart';
import 'saved_sake_detail_page.dart';
import 'how_to_use/how_to_use_page.dart';
import 'widgets/menu_history_preview.dart';
import 'widgets/my_map_preview.dart';
import 'widgets/taste_profile_edit_dialog.dart';
import 'widgets/app_review_dialog.dart';

bool _isRemoteImagePath(String path) =>
    path.startsWith('http://') || path.startsWith('https://');

enum _SavedSakeOrder {
  newest('新しい順'),
  oldest('古い順'),
  match('マッチ度順');

  const _SavedSakeOrder(this.label);
  final String label;
}

class MyPage extends StatefulWidget {
  const MyPage._({Key? key, this.isTab = false, this.isActive = true})
    : super(key: key);

  final bool isTab;
  final bool isActive;

  static Widget wrapped({bool isTab = false, bool isActive = true}) {
    return MyPage._(isTab: isTab, isActive: isActive);
  }

  @override
  State<MyPage> createState() => _MyPageState();
}

class _MyPageState extends State<MyPage> {
  final _guide = MyPageFeatureGuide();
  _SavedSakeOrder _savedOrder = _SavedSakeOrder.newest;
  bool _isSorting = false;
  bool _reviewDialogOpen = false;
  bool _tasteProfileDialogOpen = false;
  bool _preferenceAnalysisOpen = false;
  final Map<int, SakeTasteProfileDetails> _sortProfiles = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.isActive) _guide.showIfNeeded(context);
    });
  }

  @override
  void didUpdateWidget(covariant MyPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.isActive) _guide.showIfNeeded(context);
      });
    }
  }

  @override
  void dispose() {
    _guide.dispose();
    super.dispose();
  }

  void _showToast(
    BuildContext context, {
    required String message,
    required IconData icon,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.amber.shade200, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1D3567).withOpacity(0.9),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _savePreferences(
    BuildContext context, {
    bool useAnalysis = false,
  }) async {
    final notifier = context.read<MyPageNotifier>();
    if (notifier.isSavingPreferences) return;
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    final saved = useAnalysis
        ? await notifier.saveSakePreferenceAsPreferences()
        : await notifier.savePreferences();
    if (!context.mounted) return;
    final message = saved
        ? context.l10n.preferencesSaved
        : Localizations.localeOf(context).languageCode == 'en'
        ? 'Could not save. Please try again.'
        : '保存できませんでした。もう一度お試しください。';
    if (saved && useAnalysis) Navigator.pop(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showAppReview() async {
    if (_reviewDialogOpen) return;
    _reviewDialogOpen = true;
    try {
      await showAppReviewDialog(context);
    } finally {
      _reviewDialogOpen = false;
    }
  }

  bool _isValidText(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<MyPageNotifier>();
    final authNotifier = context.read<AuthNotifier>();
    final isLoading = context.select((MyPageState state) => state.isLoading);
    final isSavingPreferences = context.select(
      (MyPageState state) => state.isSavingPreferences,
    );
    final geminiResponse = context.select(
      (MyPageState state) => state.geminiResponse,
    );
    final myFavoriteSakeList = context.select(
      (FavoriteState state) => state.myFavoriteList,
    );
    final favNotifier = context.watch<FavoriteNotifier>();
    final savedNotifier = context.watch<SavedSakeNotifier>();
    final savedSakeList = context.select(
      (SavedSakeState state) => state.bookmarkedSakes,
    );
    final isGridView = context.select(
      (SavedSakeState state) => state.isGridView,
    );
    final activeFilterTags = context.select(
      (SavedSakeState state) => state.activeFilterTags,
    );
    final allFilterTags =
        savedSakeList
            .expand((sake) => sake.userTags ?? const <String>[])
            .map((tag) => tag.trim())
            .where((tag) => tag.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final activeFilterTagSet = activeFilterTags.toSet();
    final filteredSakeList =
        (activeFilterTagSet.isEmpty
                ? savedSakeList
                : savedSakeList
                      .where(
                        (sake) => (sake.userTags ?? const <String>[])
                            .map((tag) => tag.trim())
                            .any(activeFilterTagSet.contains),
                      )
                      .toList())
            .toList();
    if (_savedOrder == _SavedSakeOrder.oldest) {
      filteredSakeList.setAll(0, filteredSakeList.reversed.toList());
    } else if (_savedOrder == _SavedSakeOrder.match) {
      final preference = context.watch<MyPageState>().tasteProfile;
      final positions = {
        for (var i = 0; i < filteredSakeList.length; i++)
          filteredSakeList[i]: i,
      };
      int score(Sake sake) {
        final profile = _sortProfiles[sake.sakeId];
        if (profile == null || preference == null) return -1;
        return calculateSakeTastePreferenceMatchPercent(
          profile: profile,
          preference: preference,
        );
      }

      final scores = {for (final sake in filteredSakeList) sake: score(sake)};
      filteredSakeList.sort((a, b) {
        final comparison = scores[b]!.compareTo(scores[a]!);
        return comparison != 0
            ? comparison
            : positions[a]!.compareTo(positions[b]!);
      });
    }
    final isFiltering = activeFilterTags.isNotEmpty;
    final preferences = context.select(
      (MyPageState state) => state.preferences,
    );
    final userName = context.select((MyPageState state) => state.userName);
    final userIconUrl = context.select(
      (MyPageState state) => state.userIconUrl,
    );
    final authUser = context.select((AuthState state) => state.user);
    final isLoggedIn = authUser != null;
    final achievementCounts = context.select(
      (MyPageState state) => state.achievementCounts,
    );
    final loginCount = achievementCounts['login'] ?? 0;
    final analyzedBottleCount = achievementCounts['analyzedBottle'] ?? 0;
    final menuAnalysisCount = achievementCounts['menuAnalysis'] ?? 0;
    final envyPointCount = achievementCounts['envyPoint'] ?? 0;
    final mapContributionPointCount =
        achievementCounts['mapContributionPoint'] ?? 0;

    // Notifierから取得したTextEditingControllerを使用
    final preferencesController = notifier.preferencesController;

    void openLogin() {
      authNotifier.clearMessages();
      FocusScope.of(context).unfocus();
      final navigator = Navigator.of(context);
      navigator
          .push<bool>(
            MaterialPageRoute(builder: (_) => const EmailLinkAuthPage()),
          )
          .then((result) {
            FocusScope.of(navigator.context).unfocus();
            if (!navigator.mounted) {
              return;
            }
            if (result == true) {
              _showToast(
                navigator.context,
                message: context.l10n.loginCompleted,
                icon: Icons.login,
              );
              notifier.fetchUserProfile();
            }
          });
    }

    Future<void> handleRefresh() async {
      await Future.wait([
        notifier.refreshPreferencesFromServer(),
        notifier.fetchUserProfile(),
        notifier.refreshTasteProfile(),
        notifier.loadAchievementStats(),
        savedNotifier.refreshFromServer(),
        favNotifier.refreshFromServer(),
      ]);
    }

    return GestureDetector(
      // キーボード外タップでキーボードを閉じる
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: PrimaryScrollController(
        automaticallyInheritForPlatforms: const <TargetPlatform>{},
        controller: _guide.scrollController,
        child: Scaffold(
          appBar: PrimaryAppBar(
            title: context.l10n.navigationMyPage,
            automaticallyImplyLeading: !widget.isTab,
            leadingWidth: widget.isTab ? 104 : 152,
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!widget.isTab) const BackButton(),
                Tooltip(
                  message: Localizations.localeOf(context).languageCode == 'en'
                      ? 'Rate the app / Feedback'
                      : 'アプリを評価・フィードバック',
                  child: TextButton.icon(
                    onPressed: _showAppReview,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFFFD54F),
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    icon: const Icon(Icons.star_outline_rounded, size: 24),
                    label: Text(
                      Localizations.localeOf(context).languageCode == 'en'
                          ? 'Review'
                          : 'レビュー',
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              PopupMenuButton<String>(
                tooltip: context.l10n.helpGuide,
                icon: const Icon(Icons.help_outline, color: Color(0xFFFFD54F)),
                onSelected: (value) {
                  if (value == 'tutorial') {
                    _guide.showIfNeeded(context, force: true);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'tutorial',
                    child: Text('もう一度チュートリアルを見る'),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                onPressed: () {
                  _showSettingsMenu(context);
                },
              ),
            ],
          ),
          body: Container(
            height: MediaQuery.of(context).size.height,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1D3567), Color(0xFF0A1428)],
              ),
            ),
            child: RefreshIndicator(
              color: Colors.white,
              backgroundColor: const Color(0xFF1D3567),
              onRefresh: handleRefresh,
              child: SingleChildScrollView(
                controller: _guide.scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                // キーボードが表示されたときにスクロール可能にする
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Padding(
                        key: _guide.accountKey,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        child: _AuthCard(
                          user: authUser,
                          userName: userName,
                          userIconUrl: userIconUrl,
                          envyPointCount: envyPointCount,
                          mapContributionPointCount: mapContributionPointCount,
                          badges: isLoggedIn
                              ? _AchievementsCard(
                                  loginCount: loginCount,
                                  analyzedBottleCount: analyzedBottleCount,
                                  menuAnalysisCount: menuAnalysisCount,
                                  envyPointCount: envyPointCount,
                                )
                              : null,
                          onAuthenticate: openLogin,
                          onOpenAccountSettings: () {
                            AppAnalytics.instance.event('my_page', 'profile');
                            authNotifier.clearMessages();
                            final navigator = Navigator.of(context);
                            FocusScope.of(context).unfocus();
                            navigator
                                .push<AccountSettingsResult?>(
                                  MaterialPageRoute(
                                    builder: (_) => const AccountSettingsPage(),
                                  ),
                                )
                                .then((result) {
                                  FocusScope.of(navigator.context).unfocus();
                                  if (!navigator.mounted || result == null) {
                                    return;
                                  }
                                  if (result ==
                                      AccountSettingsResult.loggedOut) {
                                    _showToast(
                                      navigator.context,
                                      message: context.l10n.logoutCompleted,
                                      icon: Icons.logout,
                                    );
                                  } else if (result ==
                                      AccountSettingsResult.accountDeleted) {
                                    _showToast(
                                      navigator.context,
                                      message: context.l10n.accountDeleted,
                                      icon: Icons.delete_forever,
                                    );
                                  } else if (result ==
                                      AccountSettingsResult.usernameUpdated) {
                                    _showToast(
                                      navigator.context,
                                      message: context.l10n.nicknameUpdated,
                                      icon: Icons.person,
                                    );
                                    notifier.fetchUserProfile();
                                  }
                                });
                          },
                        ),
                      ),
                      // 保存したお酒セクション
                      Container(
                        width: MediaQuery.of(context).size.width,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Padding(
                              key: _guide.savedKey,
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.bookmark,
                                    color: Colors.amber,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    context.l10n.savedSake,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton.icon(
                                    onPressed:
                                        savedSakeList.isEmpty || _isSorting
                                        ? null
                                        : () {
                                            _showSavedSortSheet(
                                              context,
                                              notifier: savedNotifier,
                                              sakes: savedSakeList,
                                              allTags: allFilterTags,
                                              selectedTags: activeFilterTags,
                                            );
                                          },
                                    icon: _isSorting
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Icon(
                                            Icons.sort,
                                            color: isFiltering
                                                ? Colors.amber
                                                : (savedSakeList.isEmpty
                                                      ? Colors.white30
                                                      : Colors.white),
                                          ),
                                    label: Text(
                                      context.l10n.sort,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: isFiltering
                                            ? Colors.amber
                                            : (savedSakeList.isEmpty
                                                  ? Colors.white30
                                                  : Colors.white),
                                        fontWeight: isFiltering
                                            ? FontWeight.bold
                                            : FontWeight.w600,
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      foregroundColor: isFiltering
                                          ? Colors.amber
                                          : Colors.white,
                                      disabledForegroundColor: Colors.white30,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      children: [
                                        IconButton(
                                          tooltip: context.l10n.gridView,
                                          splashRadius: 18,
                                          icon: Icon(
                                            Icons.grid_view,
                                            color: isGridView
                                                ? Colors.white
                                                : Colors.white54,
                                          ),
                                          onPressed: () {
                                            savedNotifier.setGridView(true);
                                          },
                                        ),
                                        IconButton(
                                          tooltip: context.l10n.listView,
                                          splashRadius: 18,
                                          icon: Icon(
                                            Icons.view_list,
                                            color: isGridView
                                                ? Colors.white54
                                                : Colors.white,
                                          ),
                                          onPressed: () {
                                            savedNotifier.setGridView(false);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (savedSakeList.isEmpty)
                              Container(
                                width: MediaQuery.of(context).size.width,
                                padding: const EdgeInsets.only(bottom: 24),
                                child: Center(
                                  child: Text(
                                    context.l10n.savedSakeEmptyHint,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            if (savedSakeList.isNotEmpty)
                              Container(
                                constraints: const BoxConstraints(
                                  maxHeight: 300,
                                ),
                                child: filteredSakeList.isEmpty
                                    ? _SavedSakeFilterEmptyView(
                                        onClear: savedNotifier.clearFilterTags,
                                      )
                                    : isGridView
                                    ? _SavedSakeGrid(
                                        savedSakeList: filteredSakeList,
                                        onTap: (sake) {
                                          AppAnalytics.instance.event(
                                            'my_page',
                                            'detail',
                                          );
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  SavedSakeDetailPage.forSake(
                                                    sake,
                                                  ),
                                            ),
                                          );
                                        },
                                        onRemove: (sake) async {
                                          final changed = await savedNotifier
                                              .toggleSavedSake(sake);
                                          if (!context.mounted) return;
                                          if (!changed) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  '保存解除できませんでした。もう一度お試しください。',
                                                ),
                                              ),
                                            );
                                            return;
                                          }
                                          _showToast(
                                            context,
                                            message: context.l10n
                                                .removedFromSaved(
                                                  sake.name ??
                                                      context.l10n.unknownName,
                                                ),
                                            icon: Icons.bookmark_remove,
                                          );
                                        },
                                      )
                                    : _SavedSakeList(
                                        savedSakeList: filteredSakeList,
                                        onTap: (sake) {
                                          AppAnalytics.instance.event(
                                            'my_page',
                                            'detail',
                                          );
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  SavedSakeDetailPage.forSake(
                                                    sake,
                                                  ),
                                            ),
                                          );
                                        },
                                        onRemove: (sake) async {
                                          final changed = await savedNotifier
                                              .toggleSavedSake(sake);
                                          if (!context.mounted) return;
                                          if (!changed) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  '保存解除できませんでした。もう一度お試しください。',
                                                ),
                                              ),
                                            );
                                            return;
                                          }
                                          _showToast(
                                            context,
                                            message: context.l10n
                                                .removedFromSaved(
                                                  sake.name ??
                                                      context.l10n.unknownName,
                                                ),
                                            icon: Icons.bookmark_remove,
                                          );
                                        },
                                      ),
                              ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),

                      KeyedSubtree(
                        key: _guide.historyKey,
                        child: MenuHistoryPreview.wrapped(
                          ownerKey: authUser?.uid,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (isLoggedIn) ...[
                        KeyedSubtree(
                          key: _guide.myMapKey,
                          child: MyMapPreview(
                            key: ValueKey('my-map-${authUser.uid}'),
                            isActive: widget.isActive,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Card(
                        color: Colors.white,
                        elevation: 0,
                        child: ListTile(
                          leading: const Icon(
                            Icons.bookmarks_outlined,
                            color: Color(0xFF173A60),
                          ),
                          title: const Text(
                            'わたしの推し7本',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF173A60),
                            ),
                          ),
                          subtitle: const Text('不動の3本・推し4本'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: isLoggedIn && !authUser.isAnonymous
                              ? () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        PicksEditor(ownerUid: authUser.uid),
                                  ),
                                )
                              : openLogin,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _MyTimelineEntryTile(
                        isLoggedIn: isLoggedIn,
                        onLoginRequested: openLogin,
                      ),
                      const SizedBox(height: 12),
                      const _MyRecordsEntryTile(),
                      const SizedBox(height: 8),

                      // お気に入りのお酒セクション
                      Container(
                        width: MediaQuery.of(context).size.width,
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Padding(
                              key: _guide.favoritesKey,
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.wine_bar,
                                    color: Colors.amber,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    context.l10n.favoriteSake,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Spacer(),
                                ],
                              ),
                            ),
                            if (myFavoriteSakeList.isEmpty)
                              Container(
                                width: MediaQuery.of(context).size.width,
                                padding: const EdgeInsets.only(bottom: 24),
                                child: Center(
                                  child: Text(
                                    context.l10n.favoriteEmpty,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            if (myFavoriteSakeList.isNotEmpty)
                              Container(
                                constraints: const BoxConstraints(
                                  maxHeight: 300,
                                ),
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  physics: const ClampingScrollPhysics(),
                                  itemCount: myFavoriteSakeList.length,
                                  itemBuilder: (context, index) {
                                    return Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: ListTile(
                                        onTap:
                                            (myFavoriteSakeList[index].sakeId ??
                                                    0) <=
                                                0
                                            ? null
                                            : () {
                                                final favorite =
                                                    myFavoriteSakeList[index];
                                                Navigator.of(context).push(
                                                  MaterialPageRoute<void>(
                                                    builder: (_) =>
                                                        SakeMasterDetailPage(
                                                          venueSake: VenueSake(
                                                            sakeId:
                                                                favorite.sakeId,
                                                            name: favorite.name,
                                                            type: favorite.type,
                                                            recordCount: 0,
                                                          ),
                                                        ),
                                                  ),
                                                );
                                              },
                                        title: Text(
                                          myFavoriteSakeList[index].name,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        trailing: IconButton(
                                          icon: const Icon(
                                            Icons.favorite,
                                            color: Colors.redAccent,
                                          ),
                                          onPressed: () async {
                                            final target =
                                                myFavoriteSakeList[index];
                                            await favNotifier
                                                .addOrRemoveFavorite(target);
                                            _showToast(
                                              context,
                                              message: context.l10n
                                                  .removedFromFavorites(
                                                    target.name,
                                                  ),
                                              icon: Icons.favorite_border,
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            SizedBox(height: 24),
                          ],
                        ),
                      ),

                      // 好きなお酒の傾向入力フォーム
                      Container(
                        width: MediaQuery.of(context).size.width,
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              key: _guide.preferencesKey,
                              children: [
                                const Icon(
                                  Icons.wine_bar,
                                  color: Colors.amber,
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  context.l10n.tastePreferences,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              context.l10n.tastePreferencesDescription,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // お酒診断ボタン
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              child: ElevatedButton.icon(
                                onPressed: isLoading || isSavingPreferences
                                    ? null
                                    : () async {
                                        if (_preferenceAnalysisOpen) return;
                                        // お気に入りの日本酒が2つ以上あるか確認
                                        if (myFavoriteSakeList.length >= 2) {
                                          if (!notifier.hasAnalysisQuota) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  context
                                                      .l10n
                                                      .diagnosisDailyLimit,
                                                ),
                                                duration: const Duration(
                                                  seconds: 2,
                                                ),
                                                behavior:
                                                    SnackBarBehavior.floating,
                                              ),
                                            );
                                            return;
                                          }
                                          // 2つ以上ある場合は診断を実行
                                          _showSakePreferenceAnalysisDialog(
                                            context,
                                            notifier,
                                          );
                                          notifier.analyzeSakePreference(
                                            myFavoriteSakeList,
                                          );
                                        } else {
                                          // 2つ未満の場合はトーストメッセージのみ表示
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                context.l10n.needMoreFavorites,
                                              ),
                                              duration: const Duration(
                                                seconds: 2,
                                              ),
                                              behavior:
                                                  SnackBarBehavior.floating,
                                            ),
                                          );
                                        }
                                      },
                                icon: const Icon(Icons.psychology),
                                label: Text(
                                  context.l10n.favoriteDiagnosis,
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.amber.shade700,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),

                            if (isLoggedIn)
                              _buildPreferenceChartPreview(
                                context,
                                context.select(
                                  (MyPageState state) => state.tasteProfile,
                                ),
                              )
                            else
                              _buildPreferenceChartLoginPrompt(
                                context,
                                openLogin,
                              ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: preferencesController,
                              readOnly: isSavingPreferences,
                              maxLength: 200,
                              maxLines: 3,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: context.l10n.tastePreferencesHint,
                                hintStyle: TextStyle(
                                  color: Colors.white.withOpacity(0.5),
                                ),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.1),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                counterStyle: const TextStyle(
                                  color: Colors.white70,
                                ),
                              ),
                              // onChangedは不要になりました（コントローラーのリスナーで処理）
                            ),
                            const SizedBox(height: 12),
                            Center(
                              child: ElevatedButton(
                                onPressed: isSavingPreferences
                                    ? null
                                    : () => _savePreferences(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1D3567),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: isSavingPreferences
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(context.l10n.saveAction),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // レビュー誘導セクション（ページ末尾）
                      // Container(
                      //   width: MediaQuery.of(context).size.width,
                      //   margin:
                      //       const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      //   padding: const EdgeInsets.all(16),
                      //   decoration: BoxDecoration(
                      //     color: Colors.white.withOpacity(0.12),
                      //     borderRadius: BorderRadius.circular(16),
                      //   ),
                      //   child: Column(
                      //     crossAxisAlignment: CrossAxisAlignment.start,
                      //     children: [
                      //       Row(
                      //         children: const [
                      //           Icon(
                      //             Icons.star_rounded,
                      //             color: Colors.amber,
                      //             size: 26,
                      //           ),
                      //           SizedBox(width: 12),
                      //           Expanded(
                      //             child: Text(
                      //               'レビューで応援してね',
                      //               style: TextStyle(
                      //                 color: Colors.white,
                      //                 fontSize: 18,
                      //                 fontWeight: FontWeight.bold,
                      //               ),
                      //             ),
                      //           ),
                      //         ],
                      //       ),
                      //       const SizedBox(height: 8),
                      //       const Text(
                      //         'SakePediaの使い心地はいかがですか？App Storeでレビューをいただけると、今後の改善の励みになります。',
                      //         style: TextStyle(
                      //           color: Colors.white70,
                      //           fontSize: 14,
                      //           height: 1.4,
                      //         ),
                      //       ),
                      //       const SizedBox(height: 12),
                      //       Align(
                      //         alignment: Alignment.centerRight,
                      //         child: FilledButton.icon(
                      //           style: FilledButton.styleFrom(
                      //             backgroundColor: const Color(0xFFFFD54F),
                      //             foregroundColor: const Color(0xFF1D3567),
                      //             padding: const EdgeInsets.symmetric(
                      //               horizontal: 20,
                      //               vertical: 12,
                      //             ),
                      //             shape: RoundedRectangleBorder(
                      //               borderRadius: BorderRadius.circular(24),
                      //             ),
                      //           ),
                      //           onPressed: () => _promptAppReview(context),
                      //           icon: const Icon(Icons.open_in_new, size: 18),
                      //           label: const Text(
                      //             'レビューを書く',
                      //             style: TextStyle(fontWeight: FontWeight.bold),
                      //           ),
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreferenceChartPreview(
    BuildContext context,
    TastePreferenceProfile? profile,
  ) {
    if (profile == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('好みはまだ設定されていません', style: TextStyle(color: Colors.white)),
            const SizedBox(height: 8),
            const Text(
              '甘口・辛口などを選ぶと、あなたの好みマッチ度を表示できます。',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
              icon: const Icon(Icons.tune),
              label: const Text('好みを選ぶ'),
              onPressed: () => showSakePreferencesSelectionDialog(
                context: context,
                myPageNotifier: context.read<MyPageNotifier>(),
              ),
            ),
          ],
        ),
      );
    }
    final effectiveProfile = profile;
    final axes = <_PreferenceAxisData>[
      _PreferenceAxisData(
        title: context.l10n.axisFruity,
        leftLabel: context.l10n.axisCalm,
        rightLabel: context.l10n.axisFruity,
        value: effectiveProfile.fruity,
      ),
      _PreferenceAxisData(
        title: context.l10n.axisSweetness,
        leftLabel: context.l10n.axisDry,
        rightLabel: context.l10n.axisSweet,
        value: effectiveProfile.sweetness,
      ),
      _PreferenceAxisData(
        title: context.l10n.axisAcidity,
        leftLabel: context.l10n.axisLowAcid,
        rightLabel: context.l10n.axisHighAcid,
        value: effectiveProfile.acidity,
      ),
      _PreferenceAxisData(
        title: context.l10n.axisUmami,
        leftLabel: context.l10n.axisLight,
        rightLabel: context.l10n.axisRich,
        value: effectiveProfile.umami,
      ),
      _PreferenceAxisData(
        title: context.l10n.axisFinish,
        leftLabel: context.l10n.axisMellow,
        rightLabel: context.l10n.axisSharp,
        value: effectiveProfile.kire,
      ),
      _PreferenceAxisData(
        title: context.l10n.axisSpiciness,
        leftLabel: context.l10n.axisGentle,
        rightLabel: context.l10n.axisKick,
        value: effectiveProfile.spiciness,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.tasteTrend,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.tasteTrendDescription,
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          Center(child: _PreferenceRadarChart(axes: axes)),
          const SizedBox(height: 16),
          Center(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54),
              ),
              icon: const Icon(Icons.tune, size: 18),
              label: Text(context.l10n.editTasteProfile),
              onPressed: () async {
                if (_tasteProfileDialogOpen) return;
                _tasteProfileDialogOpen = true;
                try {
                  final notifier = context.read<MyPageNotifier>();
                  final saved = await showDialog<bool>(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => TasteProfileEditDialog(
                      profile: effectiveProfile,
                      onSave: notifier.saveTasteProfile,
                    ),
                  );
                  if (saved == true && context.mounted) {
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.l10n.preferencesSaved)),
                    );
                  }
                } finally {
                  _tasteProfileDialogOpen = false;
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferenceChartLoginPrompt(
    BuildContext context,
    VoidCallback onAuthenticate,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.signedInUsersOnly,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.tasteChartLoginDescription,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onAuthenticate,
              icon: const Icon(Icons.login),
              label: Text(
                context.l10n.loginToViewChart,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD54F),
                foregroundColor: const Color(0xFF1D3567),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showSavedSortSheet(
    BuildContext context, {
    required SavedSakeNotifier notifier,
    required List<Sake> sakes,
    required List<String> allTags,
    required List<String> selectedTags,
  }) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                '保存酒の並び替え',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            for (final order in _SavedSakeOrder.values)
              ListTile(
                title: Text(order.label),
                trailing: _savedOrder == order
                    ? const Icon(Icons.check, color: Color(0xFF1D3567))
                    : null,
                onTap: () => Navigator.pop(sheetContext, order.name),
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.filter_list),
              title: Text(context.l10n.filterByTag),
              enabled: allTags.isNotEmpty,
              onTap: () => Navigator.pop(sheetContext, 'tags'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || !context.mounted || selected == null) return;
    if (selected == 'tags') {
      _showTagFilterSheet(
        context,
        notifier: notifier,
        allTags: allTags,
        selectedTags: selectedTags,
      );
      return;
    }
    final order = _SavedSakeOrder.values.byName(selected);
    if (order != _SavedSakeOrder.match) {
      setState(() => _savedOrder = order);
      return;
    }
    setState(() => _isSorting = true);
    try {
      final repository = context.read<SakeScanRepository>();
      final ids = sakes
          .map((sake) => sake.sakeId ?? 0)
          .where((id) => id > 0)
          .toSet()
          .toList();
      final profiles = <int, SakeTasteProfileDetails>{};
      for (var start = 0; start < ids.length; start += 50) {
        profiles.addAll(
          await repository.fetchTasteProfiles(
            ids.sublist(start, math.min(start + 50, ids.length)),
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        _sortProfiles.addAll(profiles);
        _savedOrder = order;
      });
    } catch (_) {
      if (context.mounted) {
        _showToast(
          context,
          message: 'マッチ度を取得できませんでした。もう一度お試しください。',
          icon: Icons.error_outline,
        );
      }
    } finally {
      if (mounted) setState(() => _isSorting = false);
    }
  }

  void _showTagFilterSheet(
    BuildContext context, {
    required SavedSakeNotifier notifier,
    required List<String> allTags,
    required List<String> selectedTags,
  }) {
    final sortedTags = List<String>.from(allTags)..sort();
    final tempSelected = List<String>.from(selectedTags);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            final hasTags = sortedTags.isNotEmpty;
            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFF0A1428),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          context.l10n.filterByTag,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white70),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (!hasTags)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          context.l10n.noAvailableTags,
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: sortedTags.map((tag) {
                          final isSelected = tempSelected.contains(tag);
                          return FilterChip(
                            label: Text(
                              tag,
                              style: const TextStyle(
                                color: Color(0xFF0A1428),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            selected: isSelected,
                            onSelected: (value) {
                              setState(() {
                                if (value) {
                                  tempSelected.add(tag);
                                } else {
                                  tempSelected.remove(tag);
                                }
                              });
                            },
                            backgroundColor: Colors.white.withOpacity(0.18),
                            selectedColor: Colors.amber,
                            checkmarkColor: const Color(0xFF0A1428),
                            shape: StadiumBorder(
                              side: BorderSide(
                                color: isSelected
                                    ? Colors.amber
                                    : Colors.white24,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        TextButton(
                          onPressed:
                              selectedTags.isEmpty && tempSelected.isEmpty
                              ? null
                              : () {
                                  notifier.clearFilterTags();
                                  Navigator.of(context).pop();
                                },
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white70,
                          ),
                          child: Text(context.l10n.clearFilters),
                        ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: hasTags
                              ? () {
                                  notifier.setFilterTags(tempSelected);
                                  Navigator.of(context).pop();
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: const Color(0xFF0A1428),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(context.l10n.apply),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 設定メニューを表示するメソッド
  void _showSettingsMenu(BuildContext context) {
    final pageContext = context;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final localeController = context.watch<AppLocaleController>();
        return SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 16),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.settings,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1D3567),
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(Icons.language, color: Color(0xFF1D3567)),
                  title: Text(context.l10n.language),
                  subtitle: Text(
                    _languageLabel(context, localeController.language),
                  ),
                  onTap: () => _showLanguageDialog(context),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.description,
                    color: Color(0xFF1D3567),
                  ),
                  title: Text(context.l10n.termsOfUse),
                  onTap: () async {
                    Navigator.pop(context); // 設定メニューを閉じる
                    await Navigator.of(context, rootNavigator: true).push<void>(
                      CupertinoPageRoute(builder: (_) => const HowToUse()),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.privacy_tip_outlined,
                    color: Color(0xFF1D3567),
                  ),
                  title: const Text('プライバシーポリシー'),
                  onTap: () => launchUrl(
                    Uri.parse(
                      'https://molasoft-ai-central.com/assets/sakepedia-privacy.html',
                    ),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.mail_outline,
                    color: Color(0xFF1D3567),
                  ),
                  title: const Text('お問い合わせ・通報について'),
                  onTap: () => launchUrl(
                    Uri.parse('https://molasoft.jp/contact/'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.block, color: Color(0xFF1D3567)),
                  title: const Text('ブロックしたユーザー'),
                  onTap: () async {
                    Navigator.pop(context);
                    await showDialog<void>(
                      context: pageContext,
                      builder: (_) => const BlockedUsersDialog(),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.article_outlined,
                    color: Color(0xFF1D3567),
                  ),
                  title: Text(context.l10n.licenseInformation),
                  onTap: () async {
                    Navigator.pop(context);
                    await _showLicenseInformation(pageContext);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.business, color: Color(0xFF1D3567)),
                  title: Text(context.l10n.developer),
                  onTap: () async {
                    Navigator.pop(context); // 設定メニューを閉じる
                    await launchUrl(Uri.parse('https://molasoft.jp'));
                  },
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // 設定メニューを閉じる
                  },
                  child: Text(
                    context.l10n.cancel,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showLicenseInformation(BuildContext context) async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (!context.mounted) return;
    showLicensePage(
      context: context,
      applicationName: context.l10n.appTitle,
      applicationVersion: packageInfo.version,
      applicationIcon: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Image.asset(
          'assets/images/sake_logo.png',
          width: 72,
          height: 72,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  String _languageLabel(BuildContext context, AppLanguage language) {
    return switch (language) {
      AppLanguage.system => context.l10n.languageSystem,
      AppLanguage.japanese => context.l10n.languageJapanese,
      AppLanguage.english => context.l10n.languageEnglish,
    };
  }

  Future<void> _showLanguageDialog(BuildContext context) async {
    final controller = context.read<AppLocaleController>();
    final selected = await showDialog<AppLanguage>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(dialogContext.l10n.language),
        children: AppLanguage.values
            .map(
              (language) => RadioListTile<AppLanguage>(
                value: language,
                groupValue: controller.language,
                title: Text(_languageLabel(dialogContext, language)),
                onChanged: (value) => Navigator.of(dialogContext).pop(value),
              ),
            )
            .toList(),
      ),
    );
    if (selected != null) {
      await controller.setLanguage(selected);
    }
  }

  // お酒診断結果ダイアログを表示するメソッド
  void _showSakePreferenceAnalysisDialog(
    BuildContext context,
    MyPageNotifier notifier,
  ) {
    if (_preferenceAnalysisOpen) return;
    _preferenceAnalysisOpen = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final isLoading = context.select(
              (MyPageState state) => state.isLoading,
            );
            final isSavingPreferences = context.select(
              (MyPageState state) => state.isSavingPreferences,
            );
            final sakePreferenceAnalysis = context.select(
              (MyPageState state) => state.sakePreferenceAnalysis,
            );
            final analysisError = context.select(
              (MyPageState state) => state.sakePreferenceAnalysisError,
            );
            final tasteProfile = context.select(
              (MyPageState state) => state.tasteProfile,
            );

            return AlertDialog(
              title: Text(
                context.l10n.sakeDiagnosisTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1D3567),
                ),
              ),
              content: Container(
                constraints: const BoxConstraints(maxHeight: 300),
                child: SingleChildScrollView(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : analysisError != null
                      ? Text(
                          analysisError,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        )
                      : sakePreferenceAnalysis != null
                      ? Text(
                          sakePreferenceAnalysis,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        )
                      : tasteProfile != null
                      ? Text(
                          context.l10n.tasteChartUpdated,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        )
                      : Text(
                          context.l10n.sakeDiagnosisFailed,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSavingPreferences
                      ? null
                      : () {
                          Navigator.pop(context);
                        },
                  child: Text(
                    context.l10n.close,
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
                if (analysisError == null &&
                    sakePreferenceAnalysis?.trim().isNotEmpty == true &&
                    !isLoading)
                  ElevatedButton(
                    onPressed: isSavingPreferences
                        ? null
                        : () => _savePreferences(context, useAnalysis: true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D3567),
                      foregroundColor: Colors.white,
                    ),
                    child: isSavingPreferences
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(context.l10n.savePreferenceAndClose),
                  ),
              ],
            );
          },
        );
      },
    ).whenComplete(() => _preferenceAnalysisOpen = false);
  }
}

class _PreferenceRadarChart extends StatefulWidget {
  const _PreferenceRadarChart({required this.axes});

  final List<_PreferenceAxisData> axes;

  @override
  State<_PreferenceRadarChart> createState() => _PreferenceRadarChartState();
}

class _PreferenceRadarChartState extends State<_PreferenceRadarChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  final UniqueKey _visibilityKey = UniqueKey();
  bool _hasAnimated = false;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, 280.0);
        final chartRadius = size / 2 * 0.72;
        final labelRadius = chartRadius + 30;
        final labelWidth = 68.0;

        return VisibilityDetector(
          key: _visibilityKey,
          onVisibilityChanged: (info) {
            _isVisible = info.visibleFraction > 0.35;
            if (!_hasAnimated && _isVisible) {
              _hasAnimated = true;
              _controller.forward();
            }
          },
          child: SizedBox(
            width: size,
            height: size + 40,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, _) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: Size(size, size),
                      painter: _PreferenceRadarPainter(
                        axes: widget.axes,
                        chartRadius: chartRadius,
                        progress: _animation.value,
                      ),
                    ),
                    for (var i = 0; i < widget.axes.length; i++)
                      _buildAxisLabel(
                        widget.axes[i].title,
                        size,
                        labelRadius,
                        labelWidth,
                        i,
                        widget.axes.length,
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  void didUpdateWidget(covariant _PreferenceRadarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_listEqualsAxis(oldWidget.axes, widget.axes)) {
      _hasAnimated = false;
      _controller.reset();
      if (_isVisible) {
        _hasAnimated = true;
        _controller.forward();
      }
    }
  }

  bool _listEqualsAxis(
    List<_PreferenceAxisData> a,
    List<_PreferenceAxisData> b,
  ) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      final left = a[i];
      final right = b[i];
      if (left.title != right.title ||
          (left.value - right.value).abs() > 0.0001) {
        return false;
      }
    }
    return true;
  }

  Widget _buildAxisLabel(
    String title,
    double size,
    double radius,
    double labelWidth,
    int index,
    int total,
  ) {
    final angle = -math.pi / 2 + (2 * math.pi * index) / total;
    final dx = math.cos(angle) * radius;
    final dy = math.sin(angle) * radius;

    final proposedLeft = size / 2 + dx - labelWidth / 2;
    final proposedTop = size / 2 + dy - 12;
    final safeLeft = (proposedLeft.clamp(0.0, size - labelWidth)) as double;
    final safeTop = (proposedTop.clamp(0.0, size - 30)) as double;

    return Positioned(
      left: safeLeft,
      top: safeTop,
      width: labelWidth,
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _PreferenceRadarPainter extends CustomPainter {
  _PreferenceRadarPainter({
    required this.axes,
    required this.chartRadius,
    required this.progress,
  });

  final List<_PreferenceAxisData> axes;
  final double chartRadius;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final angleStep = (2 * math.pi) / axes.length;
    const levelCount = 4;

    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final axisPaint = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final fillPaint = Paint()
      ..color = const Color(0xFFFFD54F).withOpacity(0.32)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (var level = 1; level <= levelCount; level++) {
      final factor = level / levelCount;
      final path = Path();
      for (var i = 0; i < axes.length; i++) {
        final angle = -math.pi / 2 + angleStep * i;
        final dx = center.dx + math.cos(angle) * chartRadius * factor;
        final dy = center.dy + math.sin(angle) * chartRadius * factor;
        if (i == 0) {
          path.moveTo(dx, dy);
        } else {
          path.lineTo(dx, dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    for (var i = 0; i < axes.length; i++) {
      final angle = -math.pi / 2 + angleStep * i;
      final dx = center.dx + math.cos(angle) * chartRadius;
      final dy = center.dy + math.sin(angle) * chartRadius;
      canvas.drawLine(center, Offset(dx, dy), axisPaint);
    }

    final animationValue = progress.clamp(0.0, 1.0).toDouble();

    final radarPath = Path();
    for (var i = 0; i < axes.length; i++) {
      final angle = -math.pi / 2 + angleStep * i;
      final baseValue = axes[i].value.clamp(0.0, 1.0);
      final value = baseValue * animationValue;
      final dx = center.dx + math.cos(angle) * chartRadius * value;
      final dy = center.dy + math.sin(angle) * chartRadius * value;
      if (i == 0) {
        radarPath.moveTo(dx, dy);
      } else {
        radarPath.lineTo(dx, dy);
      }
    }
    radarPath.close();

    canvas.drawPath(radarPath, fillPaint);
    canvas.drawPath(radarPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PreferenceAxisData {
  final String title;
  final String leftLabel;
  final String rightLabel;
  final double value;

  const _PreferenceAxisData({
    required this.title,
    required this.leftLabel,
    required this.rightLabel,
    required this.value,
  });
}

class _AchievementData {
  const _AchievementData({
    required this.id,
    required this.title,
    required this.description,
    required this.current,
    required this.target,
    required this.asset,
    required this.tier,
    required this.hasProgress,
  });

  final String id;
  final String title;
  final String description;
  final int current;
  final int target;
  final AssetImage asset;
  final _MedalTier tier;
  final bool hasProgress;

  double get progress =>
      target <= 0 ? 0 : (current / target).clamp(0, 1).toDouble();
  int get remaining => (target - current).clamp(0, 999);
  bool get isComplete => tier == _MedalTier.gold && current >= target;
}

class _AchievementDefinition {
  const _AchievementDefinition({
    required this.id,
    required this.asset,
    required this.thresholds,
  });

  final String id;
  final AssetImage asset;
  final List<int> thresholds;
}

const List<_AchievementDefinition> _achievementDefinitions = [
  _AchievementDefinition(
    id: 'login',
    asset: Assets.sakeLogoColor,
    thresholds: [1, 3, 7],
  ),
  _AchievementDefinition(
    id: 'analyzedBottle',
    asset: Assets.medalBin,
    thresholds: [1, 5, 15],
  ),
  _AchievementDefinition(
    id: 'envyPoint',
    asset: Assets.medalLike,
    thresholds: [3, 7, 15],
  ),
];

class _AchievementsCard extends StatefulWidget {
  const _AchievementsCard({
    required this.loginCount,
    required this.analyzedBottleCount,
    required this.menuAnalysisCount,
    required this.envyPointCount,
  });

  final int loginCount;
  final int analyzedBottleCount;
  final int menuAnalysisCount;
  final int envyPointCount;

  @override
  State<_AchievementsCard> createState() => _AchievementsCardState();
}

class _AchievementsCardState extends State<_AchievementsCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _shine;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _shine = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final achievements = _buildAchievements();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: achievements.map((achievement) {
        return Expanded(
          child: Semantics(
            button: true,
            label: '${achievement.title}、${_tierLabel(achievement.tier)}',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _showAchievementDetails(achievement),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      SizedBox.square(
                        dimension: 56,
                        child: FittedBox(
                          child: _MedalBadge(
                            animation: _shine,
                            asset: achievement.asset,
                            tier: achievement.tier,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        achievement.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  List<_AchievementData> _buildAchievements() {
    return _achievementDefinitions.map((definition) {
      final current = _countFor(definition.id);
      final thresholds = List<int>.from(definition.thresholds)..sort();
      final hasProgress = current > 0;
      final target = _nextThreshold(current, thresholds);
      final tier = _determineTier(current, thresholds);

      return _AchievementData(
        id: definition.id,
        title: _achievementTitle(definition.id),
        description: _achievementDescription(definition.id),
        current: current,
        target: target,
        asset: definition.asset,
        tier: tier,
        hasProgress: hasProgress,
      );
    }).toList();
  }

  String _achievementTitle(String id) {
    return switch (id) {
      'login' => context.l10n.achievementWelcomeTitle,
      'analyzedBottle' => context.l10n.achievementBottleTitle,
      'envyPoint' => context.l10n.achievementEnvyTitle,
      _ => '',
    };
  }

  String _achievementDescription(String id) {
    return switch (id) {
      'login' => context.l10n.achievementWelcomeDescription,
      'analyzedBottle' => context.l10n.achievementBottleDescription,
      'envyPoint' => context.l10n.achievementEnvyDescription,
      _ => '',
    };
  }

  int _countFor(String id) {
    switch (id) {
      case 'login':
        return widget.loginCount;
      case 'analyzedBottle':
        return widget.analyzedBottleCount;
      case 'menuAnalysis':
        return widget.menuAnalysisCount;
      case 'envyPoint':
        return widget.envyPointCount;
      default:
        return 0;
    }
  }

  int _nextThreshold(int current, List<int> thresholds) {
    if (thresholds.isEmpty) {
      return current > 0 ? current : 1;
    }
    for (final threshold in thresholds) {
      if (current < threshold) {
        return threshold;
      }
    }
    return thresholds.last;
  }

  _MedalTier _determineTier(int current, List<int> thresholds) {
    if (thresholds.isEmpty) {
      return current > 0 ? _MedalTier.gold : _MedalTier.none;
    }

    final sorted = List<int>.from(thresholds)..sort();

    if (sorted.length == 1) {
      return current >= sorted[0] ? _MedalTier.gold : _MedalTier.none;
    }
    if (sorted.length == 2) {
      if (current >= sorted[1]) {
        return _MedalTier.gold;
      }
      if (current >= sorted[0]) {
        return _MedalTier.bronze;
      }
      return _MedalTier.none;
    }

    if (current >= sorted[2]) {
      return _MedalTier.gold;
    }
    if (current >= sorted[1]) {
      return _MedalTier.silver;
    }
    if (current >= sorted[0]) {
      return _MedalTier.bronze;
    }
    return _MedalTier.none;
  }

  void _showAchievementDetails(_AchievementData achievement) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF253766),
        title: Text(
          achievement.title,
          style: const TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MedalBadge(
                animation: _shine,
                asset: achievement.asset,
                tier: achievement.tier,
              ),
              const SizedBox(height: 8),
              Text(
                _tierLabel(achievement.tier),
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16),
              Text(
                achievement.description,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              Text(
                '${math.min(achievement.current, achievement.target)}/${achievement.target}',
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                achievement.isComplete
                    ? context.l10n.badgeComplete
                    : achievement.hasProgress
                    ? context.l10n.badgeRemaining(achievement.remaining)
                    : context.l10n.badgeStart,
                style: const TextStyle(color: Colors.amberAccent),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.close),
          ),
        ],
      ),
    );
  }

  String _tierLabel(_MedalTier tier) {
    switch (tier) {
      case _MedalTier.gold:
        return context.l10n.goldBadge;
      case _MedalTier.silver:
        return context.l10n.silverBadge;
      case _MedalTier.bronze:
        return context.l10n.bronzeBadge;
      case _MedalTier.none:
        return context.l10n.badgeNotEarned;
    }
  }
}

enum _MedalTier { none, bronze, silver, gold }

class _MedalBadge extends StatelessWidget {
  const _MedalBadge({
    required this.animation,
    required this.asset,
    required this.tier,
  });

  final Animation<double> animation;
  final AssetImage asset;
  final _MedalTier tier;

  List<Color> _gradientForTier() {
    switch (tier) {
      case _MedalTier.gold:
        return const [Color(0xFFFFD54F), Color(0xFFF9A825)];
      case _MedalTier.silver:
        return const [Color(0xFFCFD8DC), Color(0xFF90A4AE)];
      case _MedalTier.bronze:
        return const [Color(0xFFBCAAA4), Color(0xFF8D6E63)];
      case _MedalTier.none:
        return const [Color(0xFF2F3344), Color(0xFF252A38)];
    }
  }

  Color _glowColor() {
    switch (tier) {
      case _MedalTier.gold:
        return Colors.amberAccent;
      case _MedalTier.silver:
        return const Color(0xFFCFD8DC);
      case _MedalTier.bronze:
        return const Color(0xFFBCAAA4);
      case _MedalTier.none:
        return Colors.white24;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final glow = tier == _MedalTier.none
            ? 0.03
            : 0.08 + (animation.value * 0.12);
        return Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: _glowColor().withOpacity(glow),
                blurRadius: tier == _MedalTier.none ? 8 : 14,
                spreadRadius: tier == _MedalTier.none ? 1 : 3,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: _gradientForTier(),
                  ),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.5),
                    width: 1.2,
                  ),
                ),
              ),
              _MedalShimmer(
                animationValue: animation.value,
                tier: tier,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.12),
                    border: Border.all(color: Colors.white.withOpacity(0.35)),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Image(
                    image: asset,
                    fit: BoxFit.contain,
                    color: tier == _MedalTier.none ? Colors.white54 : null,
                    colorBlendMode: tier == _MedalTier.none
                        ? BlendMode.srcIn
                        : null,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MedalShimmer extends StatelessWidget {
  const _MedalShimmer({
    required this.animationValue,
    required this.tier,
    required this.child,
  });

  final double animationValue;
  final _MedalTier tier;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final highlightOpacity = tier == _MedalTier.none ? 0.18 : 0.45;
    final gradient = LinearGradient(
      begin: Alignment(-1.0, -0.35),
      end: Alignment(1.0, 0.35),
      colors: [
        Colors.white.withOpacity(0.0),
        Colors.white.withOpacity(highlightOpacity),
        Colors.white.withOpacity(0.0),
      ],
      stops: const [0.3, 0.5, 0.7],
      transform: _SlidingGradientTransform(slidePercent: animationValue),
    );

    return ShaderMask(
      shaderCallback: (bounds) => gradient.createShader(bounds),
      blendMode: BlendMode.srcATop,
      child: child,
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform({required this.slidePercent});

  final double slidePercent;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final double translateX = bounds.width * (slidePercent * 2 - 1);
    return Matrix4.identity()
      ..translate(translateX)
      ..rotateZ(math.pi / 10);
  }
}

class _AuthCard extends StatelessWidget {
  const _AuthCard({
    required this.user,
    required this.userName,
    this.userIconUrl,
    this.envyPointCount = 0,
    this.mapContributionPointCount = 0,
    this.badges,
    required this.onAuthenticate,
    required this.onOpenAccountSettings,
  });

  final User? user;
  final String? userName;
  final String? userIconUrl;
  final int envyPointCount;
  final int mapContributionPointCount;
  final Widget? badges;
  final VoidCallback onAuthenticate;
  final VoidCallback onOpenAccountSettings;

  @override
  Widget build(BuildContext context) {
    final themeColor = Colors.white.withOpacity(0.1);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: themeColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: user == null
          ? _buildGuestView(context)
          : _buildSignedInView(context),
    );
  }

  Widget _buildGuestView(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.mail_outline, color: Color(0xFFFFD54F)),
            const SizedBox(width: 8),
            Text(
              context.l10n.loginBenefitsTitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.loginBenefitsDescription,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onAuthenticate,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD54F),
              foregroundColor: const Color(0xFF1D3567),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              context.l10n.loginOrRegisterWithEmail,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignedInView(BuildContext context) {
    final resolvedName = () {
      if (userName != null && userName!.trim().isNotEmpty) {
        return userName!.trim();
      }
      final displayName = user?.displayName;
      if (displayName != null && displayName.trim().isNotEmpty) {
        return displayName.trim();
      }
      final email = user?.email;
      if (email != null && email.isNotEmpty) {
        return email;
      }
      return context.l10n.userFallbackName;
    }();

    const double avatarSize = 48;

    Widget buildPlaceholder() {
      return Container(
        width: avatarSize,
        height: avatarSize,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24),
        ),
        alignment: Alignment.center,
        child: const Icon(Icons.person, color: Colors.white70, size: 24),
      );
    }

    String? resolvedIcon = userIconUrl?.trim();
    final userProvidedPhoto = user?.photoURL;
    if ((resolvedIcon == null || resolvedIcon.isEmpty) &&
        userProvidedPhoto != null &&
        userProvidedPhoto.trim().isNotEmpty) {
      resolvedIcon = userProvidedPhoto.trim();
    }

    final Widget avatarWidget;
    if (resolvedIcon != null && resolvedIcon.isNotEmpty) {
      avatarWidget = ClipOval(
        child: Image.network(
          resolvedIcon,
          width: avatarSize,
          height: avatarSize,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => buildPlaceholder(),
        ),
      );
    } else {
      avatarWidget = buildPlaceholder();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            avatarWidget,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.signedIn,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.helloUser(resolvedName),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onOpenAccountSettings,
              tooltip: context.l10n.accountSettings,
              icon: const Icon(
                size: 28,
                Icons.manage_accounts,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _EnvyPointHighlight(count: envyPointCount),
        const SizedBox(height: 6),
        _MapContributionPointHighlight(count: mapContributionPointCount),
        if (badges != null) ...[const SizedBox(height: 12), badges!],
      ],
    );
  }
}

class _MapContributionPointHighlight extends StatelessWidget {
  const _MapContributionPointHighlight({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => _CompactPointHighlight(
    headline: context.l10n.mapContributionPoints,
    detail: context.l10n.mapContributionHint,
    points: context.l10n.mapContributionPointCount(count),
    icon: Icons.add_location_alt_outlined,
    highlightColor: const Color(0xFF81D4FA),
    colors: [
      const Color(0xFF4FC3F7).withValues(alpha: 0.25),
      const Color(0xFF66BB6A).withValues(alpha: 0.25),
    ],
  );
}

class _EnvyPointHighlight extends StatelessWidget {
  const _EnvyPointHighlight({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final hasPoints = count > 0;
    return _CompactPointHighlight(
      headline: hasPoints
          ? context.l10n.totalEnvyPoints
          : context.l10n.collectEnvy,
      detail: hasPoints
          ? '${context.l10n.envyEarnedCount(count)}\n${context.l10n.everyonePraises}'
          : '${context.l10n.envyShareHint}\n${context.l10n.tryCollecting}',
      points: '$count pt',
      icon: hasPoints ? Icons.favorite : Icons.favorite_border,
      highlightColor: hasPoints ? Colors.pinkAccent : Colors.white54,
      colors: hasPoints
          ? [
              const Color(0xFFFF7EB3).withValues(alpha: 0.35),
              const Color(0xFFFFC371).withValues(alpha: 0.35),
            ]
          : [Colors.white10, Colors.white10],
    );
  }
}

class _CompactPointHighlight extends StatelessWidget {
  const _CompactPointHighlight({
    required this.headline,
    required this.detail,
    required this.points,
    required this.icon,
    required this.highlightColor,
    required this.colors,
  });

  final String headline;
  final String detail;
  final String points;
  final IconData icon;
  final Color highlightColor;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    borderRadius: BorderRadius.circular(12),
    clipBehavior: Clip.antiAlias,
    child: Ink(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        border: Border.all(color: highlightColor.withValues(alpha: 0.35)),
      ),
      child: InkWell(
        onTap: () => showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(headline),
            content: Text(detail),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(context.l10n.close),
              ),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: highlightColor.withValues(alpha: 0.18),
                ),
                child: Icon(icon, color: highlightColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  headline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                points,
                style: TextStyle(
                  color: highlightColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.info_outline, size: 14, color: Colors.white60),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SavedSakeList extends StatelessWidget {
  const _SavedSakeList({
    required this.savedSakeList,
    required this.onTap,
    required this.onRemove,
  });

  final List<Sake> savedSakeList;
  final ValueChanged<Sake> onTap;
  final ValueChanged<Sake> onRemove;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      itemCount: savedSakeList.length,
      itemBuilder: (context, index) {
        final sake = savedSakeList[index];
        final registeredShop =
            sake.drinkingPlace?.displayName.trim() ?? sake.place?.trim() ?? '';
        final hasPlace = registeredShop.isNotEmpty;
        final double recommendationScore = (sake.recommendationScore ?? 0)
            .toDouble();
        final bool isRecommended = recommendationScore >= 6;
        final bool isSuperRecommended = recommendationScore >= 8;
        final isLocalOnly = sake.syncStatus == SavedSakeSyncStatus.localOnly;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            onTap: () => onTap(sake),
            title: Text(
              sake.name ?? context.l10n.unknownName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isLocalOnly)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orangeAccent.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      context.l10n.notSynced,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                if (sake.type != null)
                  Text(
                    sake.type!,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                if (sake.brewery != null)
                  Text(
                    sake.brewery!,
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                if (isRecommended)
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.redAccent.withOpacity(0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.recommend,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isSuperRecommended
                              ? context.l10n.highlyRecommended
                              : context.l10n.recommended,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (hasPlace)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      context.l10n.registeredShop(registeredShop),
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ),
                if ((sake.userTags ?? []).isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: sake.userTags!
                          .map(
                            (tag) => Chip(
                              label: Text(tag),
                              backgroundColor: Colors.white.withOpacity(0.18),
                              labelStyle: const TextStyle(
                                color: Color(0xFF1D3567),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                            ),
                          )
                          .toList(),
                    ),
                  ),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.bookmark_remove, color: Colors.amber),
              onPressed: () => onRemove(sake),
            ),
          ),
        );
      },
    );
  }
}

class _SavedSakeFilterEmptyView extends StatelessWidget {
  const _SavedSakeFilterEmptyView({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off, color: Colors.white54, size: 36),
          const SizedBox(height: 12),
          Text(
            context.l10n.noMatchingTags,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onClear,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.amber,
              side: const BorderSide(color: Colors.amber),
            ),
            child: Text(context.l10n.clearFilters),
          ),
        ],
      ),
    );
  }
}

class _SavedSakeGrid extends StatelessWidget {
  const _SavedSakeGrid({
    required this.savedSakeList,
    required this.onTap,
    required this.onRemove,
  });

  final List<Sake> savedSakeList;
  final ValueChanged<Sake> onTap;
  final ValueChanged<Sake> onRemove;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 0,
        mainAxisSpacing: 0,
        childAspectRatio: 0.85,
      ),
      itemCount: savedSakeList.length,
      itemBuilder: (context, index) {
        final sake = savedSakeList[index];
        final imagePath = preferredSakeImagePath(
          personalImagePaths: sake.imagePaths,
          thumbnailImageUrl: sake.thumbnailImageUrl,
          primaryImageUrl: sake.primaryImageUrl,
        );
        final isLocalOnly = sake.syncStatus == SavedSakeSyncStatus.localOnly;
        Widget preview = Container(
          color: Colors.white.withOpacity(0.1),
          alignment: Alignment.center,
          child: const Icon(
            Icons.image_not_supported,
            color: Colors.white38,
            size: 36,
          ),
        );

        if (imagePath != null) {
          if (_isRemoteImagePath(imagePath)) {
            preview = Image.network(
              imagePath,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              },
              errorBuilder: (context, _, __) => Container(
                color: Colors.white10,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.broken_image,
                  color: Colors.white38,
                  size: 36,
                ),
              ),
            );
          } else {
            final file = File(imagePath);
            if (file.existsSync()) {
              preview = Image.file(
                file,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.low,
                cacheWidth: 600,
              );
            }
          }
        }

        final hasPlace = sake.place != null && sake.place!.trim().isNotEmpty;
        final double recommendationScore = (sake.recommendationScore ?? 0)
            .toDouble();
        final bool isRecommended = recommendationScore >= 6;
        final bool isSuperRecommended = recommendationScore >= 8;

        return GestureDetector(
          onTap: () => onTap(sake),
          child: Stack(
            children: [
              Positioned.fill(child: preview),
              if (isRecommended)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isSuperRecommended
                          ? context.l10n.highlyRecommended
                          : context.l10n.recommended,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () => onRemove(sake),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.45),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.bookmark_remove,
                      color: Colors.amber,
                      size: 20,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.0),
                        Colors.black.withOpacity(0.65),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isLocalOnly)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          margin: const EdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            color: Colors.orangeAccent.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            context.l10n.notSynced,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      Text(
                        sake.name ?? context.l10n.unknownName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (hasPlace)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            sake.place!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      if ((sake.userTags ?? []).isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: sake.userTags!
                                .take(3)
                                .map(
                                  (tag) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.45),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      tag,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MyTimelineEntryTile extends StatelessWidget {
  const _MyTimelineEntryTile({
    required this.isLoggedIn,
    required this.onLoginRequested,
  });

  final bool isLoggedIn;
  final VoidCallback onLoginRequested;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          tileColor: Colors.white.withOpacity(0.1),
          contentPadding: const EdgeInsets.all(16),
          leading: const Icon(
            Icons.person_pin_circle,
            color: Colors.amber,
            size: 26,
          ),
          title: Text(
            context.l10n.myPosts,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios,
            color: Colors.white,
            size: 16,
          ),
          onTap: () {
            AppAnalytics.instance.event('my_page', 'my_posts');
            if (!isLoggedIn) {
              onLoginRequested();
              return;
            }
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AnalyticsScreen(
                  name: 'timeline',
                  child: TimelinePage.myPosts(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MyRecordsEntryTile extends StatelessWidget {
  const _MyRecordsEntryTile();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Material(
      color: Colors.white.withOpacity(0.1),
      borderRadius: BorderRadius.circular(16),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.all(16),
        leading: const Icon(Icons.edit_note, color: Colors.amber, size: 26),
        title: const Text(
          'あなたの記録',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Colors.white,
          size: 16,
        ),
        onTap: () {
          AppAnalytics.instance.event('my_page', 'my_records');
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const MyRecordsPage()),
          );
        },
      ),
    ),
  );
}
