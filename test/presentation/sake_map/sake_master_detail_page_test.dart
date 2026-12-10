import 'dart:async';
import 'package:mola_gemini_flutter_template/domain/notifier/auth/auth_notifier.dart';
import 'dart:io';
import 'package:mola_gemini_flutter_template/domain/notifier/sake_stamp_store.dart';
import 'package:mola_gemini_flutter_template/presentation/new_home/widgets/sake_stamp_acquisition_demo.dart';

import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/sake_label_scan.dart';
import 'package:mola_gemini_flutter_template/domain/repository/place_map_repository.dart';
import 'package:mola_gemini_flutter_template/domain/repository/sake_menu_recognition_repository.dart';
import 'package:mola_gemini_flutter_template/domain/repository/sake_scan_repository.dart';
import 'package:mola_gemini_flutter_template/infrastructure/api_client/sake_menu_recognition_api_client.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_map/sake_master_detail_page.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/saved_sake/saved_sake_notifier.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/favorite/favorite_notifier.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/recent_sake_history.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/my_page/my_page_notifier.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/preferences/taste_preference_profile.dart';
import 'package:mola_gemini_flutter_template/domain/repository/auth_repository.dart';
import 'package:mola_gemini_flutter_template/domain/repository/saved_sake_sync_repository.dart';
import 'package:mola_gemini_flutter_template/infrastructure/api_client/api_client.dart';
import 'package:mola_gemini_flutter_template/common/logger.dart';
import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:mola_gemini_flutter_template/common/utils/sake_image_utils.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/sake_catalog_browse.dart';
import 'package:mola_gemini_flutter_template/presentation/new_home/japan_sake_page.dart';
import 'package:mola_gemini_flutter_template/presentation/new_home/widgets/japan_sake_map.dart';

void main() {
  setUpAll(loggerConfigure);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
    'English product display and locale changes preserve canonical saved data',
    (tester) async {
      final canonical = <String, dynamic>{
        'sakeId': 123,
        'name': 'テスト酒',
        'description': '原文の説明',
        'type': '純米',
        'riceVariety': '山田錦',
        'tasteProfile': {
          'fruity': .4,
          'sweetness': .3,
          'acidity': .6,
          'umami': .7,
          'kire': .8,
          'dryness': .6,
        },
      };
      final english = SakeOverview.fromJson({
        'sake': canonical,
        'locale': 'en',
        'brewery': {'name': 'テスト酒造株式会社'},
        'localizedSake': {
          ...canonical,
          'name': 'Test Sake Junmai',
          'brewery': 'Test Shuzo Co., Ltd.',
          'description': 'English product description',
          'riceVariety': 'Yamada Nishiki',
        },
        'translation': {'status': 'ready'},
      });
      final repository = _FakeSakeScanRepository(overview: english);
      final saved = SavedSakeNotifier()
        ..read = (<T>() => _GuestAuthRepository() as T);
      await _pumpCorrectionPage(
        tester,
        repository,
        saved,
        locale: const Locale('en'),
      );
      expect(find.text('Taste profile'), findsOneWidget);
      expect(find.text('English product description'), findsOneWidget);
      expect(find.text('Test Sake Junmai'), findsWidgets);
      expect(find.text('Test Shuzo Co., Ltd.'), findsWidgets);
      expect(english.sake.name, 'テスト酒');
      expect(english.brewery.name, 'テスト酒造株式会社');
      expect(find.text('原文の説明'), findsNothing);
      expect(find.text('Fruity'), findsOneWidget);
      expect(find.text('No reviews yet'), findsOneWidget);
      expect(find.text('まだ評価はありません'), findsNothing);
      expect(tester.takeException(), isNull);
      final calls = repository.fetchCalls;
      repository.overview = SakeOverview.fromJson({
        'sake': canonical,
        'locale': 'ja',
      });
      await _pumpCorrectionPage(
        tester,
        repository,
        saved,
        locale: const Locale('ja'),
      );
      expect(repository.fetchCalls, greaterThan(calls));
      expect(find.text('原文の説明'), findsOneWidget);
      expect(find.text('味わいプロフィール'), findsOneWidget);
      expect(english.sake.description, '原文の説明');
      expect(saved.savedSakes, isEmpty);
    },
  );

  testWidgets(
    'English description stays visible through a temporary Japanese-only polling result',
    (tester) async {
      final canonical = <String, dynamic>{
        'sakeId': 123,
        'name': 'テスト酒',
        'description': '原文の説明',
        'tasteProfile': {
          'fruity': .4,
          'sweetness': .3,
          'acidity': .6,
          'umami': .7,
          'kire': .8,
          'dryness': .6,
        },
      };
      final repository = _FakeSakeScanRepository(
        overview: SakeOverview.fromJson({
          'sake': canonical,
          'locale': 'en',
          'localizedSake': {'description': 'Existing English description'},
          'translation': {'status': 'pending'},
        }),
      );
      final saved = SavedSakeNotifier()
        ..read = (<T>() => _GuestAuthRepository() as T);
      await _pumpCorrectionPage(
        tester,
        repository,
        saved,
        locale: const Locale('en'),
        settle: false,
      );
      await tester.pump();
      expect(find.text('Existing English description'), findsOneWidget);
      repository.overview = SakeOverview.fromJson({
        'sake': canonical,
        'locale': 'en',
        'translation': {'status': 'pending'},
      });
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(find.text('Existing English description'), findsOneWidget);
      expect(find.text('原文の説明'), findsNothing);
      repository.overview = SakeOverview.fromJson({
        'sake': canonical,
        'locale': 'en',
        'localizedSake': {'description': 'Fresh English description'},
        'translation': {'status': 'ready'},
      });
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Fresh English description'), findsOneWidget);
      expect(find.text('Existing English description'), findsNothing);
      expect(saved.savedSakes, isEmpty);
    },
  );

  testWidgets(
    'English translation continues polling even when the six-axis profile is already ready',
    (tester) async {
      final canonical = <String, dynamic>{
        'sakeId': 123,
        'name': 'テスト酒',
        'description': '原文の説明',
        'tasteProfile': {
          'fruity': .4,
          'sweetness': .3,
          'acidity': .6,
          'umami': .7,
          'kire': .8,
          'dryness': .6,
        },
      };
      final repository = _FakeSakeScanRepository(
        overview: SakeOverview.fromJson({
          'sake': canonical,
          'locale': 'en',
          'translation': {'status': 'pending'},
        }),
      );
      final saved = SavedSakeNotifier()
        ..read = (<T>() => _GuestAuthRepository() as T);
      await _pumpCorrectionPage(
        tester,
        repository,
        saved,
        locale: const Locale('en'),
        settle: false,
      );
      await tester.pump();
      expect(
        find.text('Translating product information into English'),
        findsOneWidget,
      );
      expect(find.text('原文の説明'), findsNothing);
      repository.overview = SakeOverview.fromJson({
        'sake': canonical,
        'locale': 'en',
        'localizedSake': {
          ...canonical,
          'description': 'Translated description',
        },
        'translation': {'status': 'ready'},
      });
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(repository.fetchCalls, greaterThan(1));
      expect(find.text('Translated description'), findsOneWidget);
      expect(
        find.text('Translating product information into English'),
        findsNothing,
      );
    },
  );

  testWidgets('閲覧だけでは酒印を付与せず、自分のラベル解析からのみ付与する', (tester) async {
    final store = SakeStampStore(accountId: 'award-test');
    await store.ready;
    addTearDown(store.dispose);
    final saved = SavedSakeNotifier()
      ..read = (<T>() => _GuestAuthRepository() as T);
    addTearDown(saved.dispose);
    const data = SakeOverview(
      sake: Sake(
        sakeId: 123,
        brandId: 11,
        name: '出羽桜 純米酒',
        description: '商品固有の説明です。',
      ),
      analysisCompleted: true,
      brand: SakeBrandDetails(id: 11, name: '出羽桜'),
      brewery: SakeBreweryDetails(prefectureCode: '06'),
      master: SakeMasterDetails(
        tasteProfile: SakeTasteProfileDetails(
          fruity: .5,
          sweetness: .5,
          acidity: .5,
          umami: .5,
          kire: .5,
          dryness: .5,
        ),
      ),
    );
    await _pumpCorrectionPage(
      tester,
      _FakeSakeScanRepository(overview: data),
      saved,
      stampStore: store,
      catalog: _MapCatalogRepository(),
    );
    expect(find.byType(SakeStampAcquisitionDemo), findsNothing);
    expect(store.contains(11), false);
    expect(saved.savedSakes, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpCorrectionPage(
      tester,
      _FakeSakeScanRepository(overview: data),
      saved,
      stampStore: store,
      catalog: _MapCatalogRepository(),
      home: const SakeMasterDetailPage(
        stampScanSakeId: 123,
        venueSake: VenueSake(sakeId: 123, name: '出羽桜 純米酒', recordCount: 0),
      ),
    );
    expect(find.byType(SakeStampAcquisitionDemo), findsOneWidget);
    expect(store.contains(11), true);
    expect(saved.savedSakes, isEmpty);
    await tester.tap(find.byKey(const ValueKey('close-stamp-demo')));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpCorrectionPage(
      tester,
      _FakeSakeScanRepository(overview: data),
      saved,
      stampStore: store,
      catalog: _MapCatalogRepository(),
    );
    expect(find.byType(SakeStampAcquisitionDemo), findsNothing);
    expect(saved.savedSakes, isEmpty);
    expect(tester.takeException(), isNull);
  });
  for (final fromRecords in [false, true]) {
    for (final fail in [false, true]) {
      testWidgets(
        '地図の${fromRecords ? '県別記録' : '銘柄商品'}一覧から詳細を開き、${fail ? '失敗時は履歴を増やさない' : '取得できた商品を最近の履歴へ記録する'}',
        (tester) async {
          final repository = _FakeSakeScanRepository()..fail = fail;
          final saved = SavedSakeNotifier()
            ..read = (<T>() => _GuestAuthRepository() as T);
          addTearDown(saved.dispose);
          if (fromRecords) {
            await saved.addSavedSake(
              const Sake(sakeId: 123, name: '一覧での名前', impression: '個人のメモ'),
            );
          }
          final originalRecords = List.of(saved.state.savedSakeList);
          final history = RecentSakeHistory();
          await history.load();
          addTearDown(history.dispose);
          final prefecture = (await JapanSakeMapData.load()).firstWhere(
            (p) => p.code == 15,
          );
          await _pumpCorrectionPage(
            tester,
            repository,
            saved,
            history: history,
            catalog: _MapCatalogRepository(),
            home: fromRecords
                ? JapanSakeRecordsPage(prefecture: prefecture)
                : const JapanSakeBrandProductsPage(
                    brand: SakeBrandSummary(
                      brandId: 11,
                      name: '一覧の銘柄',
                      brewery: '酒造',
                      productCount: 1,
                    ),
                  ),
          );
          expect(history.merge([]), isEmpty);
          await tester.tap(
            find.byKey(
              ValueKey(fromRecords ? 'japan-record-123' : 'japan-product-123'),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(SakeMasterDetailPage), findsOneWidget);
          expect(repository.lastTrackView, isTrue);
          if (fail) {
            expect(history.merge([]), isEmpty);
          } else {
            final recent = history.merge([]).single;
            expect(recent.sakeId, 123);
            expect(recent.name, 'マスター純米酒');
            expect(recent.impression, isNull);
            expect(recent.savedId, isNull);
            // Reloading a new history object verifies the existing persistent store.
            final reloaded = RecentSakeHistory();
            addTearDown(reloaded.dispose);
            await reloaded.load();
            expect(reloaded.merge([]).single.sakeId, 123);
          }
          expect(saved.state.savedSakeList.length, originalRecords.length);
          if (fromRecords) {
            expect(saved.state.savedSakeList.single.impression, '個人のメモ');
            expect(
              saved.state.savedSakeList.single.savedId,
              originalRecords.single.savedId,
            );
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  for (final isSaved in [false, true]) {
    testWidgets(
      isSaved ? '保存済みなら同銘柄の続きの商品へ記録を保って付け替える' : '自分の保存記録がない商品には同銘柄の選び直しを表示しない',
      (tester) async {
        final repository = _RelatedSelectionRepository();
        final saved = SavedSakeNotifier()
          ..read = (<T>() => _GuestAuthRepository() as T);
        addTearDown(saved.dispose);
        if (isSaved) {
          await saved.addSavedSake(
            const Sake(
              sakeId: 123,
              name: 'KURAMOTO 元の商品',
              impression: '残しておくメモ',
              userTags: ['食事と一緒に'],
              personalTasteRatings: {'fruity': 4},
              isBookmarked: false,
            ),
          );
        }
        final original = saved.state.savedSakeList.firstOrNull;
        await _pumpCorrectionPage(tester, repository, saved);
        if (!isSaved) {
          final previousRequests = repository.requests.length;
          final menu = find.byKey(const Key('sake-product-correction-menu'));
          await tester.ensureVisible(menu);
          await tester.pumpAndSettle();
          await tester.tap(menu);
          await tester.pumpAndSettle();
          expect(find.text('同じ銘柄から選び直す'), findsNothing);
          expect(find.text('全く違うので再解析'), findsNothing);
          expect(find.text('この名前でブラウザで検索'), findsOneWidget);
          expect(repository.requests.length, previousRequests);
          expect(saved.state.savedSakeList, isEmpty);
          expect(tester.takeException(), isNull);
          return;
        }
        await _openSameBrandSelection(tester);
        expect(find.text('同じ銘柄の商品から再選択'), findsOneWidget);
        expect(find.text('KURAMOTO 続きの商品'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.text('KURAMOTO 元の商品'),
          ),
          findsNothing,
        );
        expect(repository.requests, contains((123, 122)));
        expect(
          find.text(
            isSaved ? '選択後、写真・場所・評価・メモはその商品へ移管されます。' : '選んだ商品の詳細を表示します。',
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('KURAMOTO 続きの商品'));
        await tester.pumpAndSettle();
        expect(find.text('KURAMOTO 続きの商品'), findsWidgets);
        if (isSaved) {
          final record = saved.state.savedSakeList.single;
          expect(record.sakeId, 120);
          expect(record.savedId, original!.savedId);
          expect(record.impression, original.impression);
          expect(record.userTags, original.userTags);
          expect(record.personalTasteRatings, original.personalTasteRatings);
          expect(record.isBookmarked, original.isBookmarked);
          expect(find.text('写真・場所・評価・メモを選択した商品へ移管しました。'), findsOneWidget);
        } else {
          expect(saved.state.savedSakeList, isEmpty);
          expect(find.text('このお酒を保存する'), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('同銘柄候補の取得失敗を候補なしとせず、再操作で取得し直す', (tester) async {
    final repository = _RelatedSelectionRepository();
    final saved = SavedSakeNotifier()
      ..read = (<T>() => _GuestAuthRepository() as T);
    addTearDown(saved.dispose);
    await saved.addSavedSake(const Sake(sakeId: 123, name: 'KURAMOTO 元の商品'));
    await _pumpCorrectionPage(tester, repository, saved);
    repository.failRelated = true;
    await _openSameBrandSelection(tester);
    expect(find.text('同じ銘柄の商品を取得できませんでした。もう一度お試しください。'), findsOneWidget);
    expect(find.text('同じ銘柄に選び直せる登録商品がありません。'), findsNothing);
    repository.failRelated = false;
    await _openSameBrandSelection(tester);
    expect(find.text('KURAMOTO 続きの商品'), findsOneWidget);
    expect(saved.state.savedSakeList.single.sakeId, 123);
  });

  testWidgets('同じ銘柄のほかの商品がない場合は案内し記録を作らない', (tester) async {
    final repository = _RelatedSelectionRepository();
    final saved = SavedSakeNotifier()
      ..read = (<T>() => _GuestAuthRepository() as T);
    addTearDown(saved.dispose);
    await saved.addSavedSake(const Sake(sakeId: 123, name: 'KURAMOTO 元の商品'));
    await _pumpCorrectionPage(tester, repository, saved);
    repository.emptyRelated = true;
    await _openSameBrandSelection(tester);
    expect(find.text('同じ銘柄に選び直せる登録商品がありません。'), findsOneWidget);
    expect(find.text('同じ銘柄の商品から再選択'), findsNothing);
    expect(saved.state.savedSakeList.single.sakeId, 123);
  });
  testWidgets('日本酒名の全文を長押しコピーし、同じ名前で外部検索する', (tester) async {
    final launcher = _FakeUrlLauncher();
    final previous = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = previous);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    const name = '楽器正宗 FUZZY GREEN 本醸造 とても長い日本酒の商品名';
    await _pumpLensPage(
      tester,
      _FakeSakeScanRepository(
        overview: const SakeOverview(
          sake: Sake(sakeId: 123, name: name),
          analysisCompleted: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('sake-product-correction-menu')),
    );
    await tester.pumpAndSettle();
    await tester.longPress(find.text(name).last);
    await tester.pump();
    expect(copied, name);
    expect(find.text('日本酒名をコピーしました'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sake-product-correction-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('この名前でブラウザで検索'));
    await tester.pumpAndSettle();
    expect(Uri.parse(launcher.openedUrl!).queryParameters['q'], name);
    expect(launcher.mode, PreferredLaunchMode.externalApplication);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    copied = null;
    await tester.longPress(
      find.descendant(
        of: find.byKey(const Key('compact-sake-header')),
        matching: find.byType(Text),
      ),
    );
    await tester.pump();
    expect(copied, name);
  });

  testWidgets('Lens情報を先に表示し、完了時に名前と購入情報を更新する', (tester) async {
    final repository = _LensDetailsRepository();
    await _pumpLensPage(tester, repository);
    await tester.pump();
    await tester.pump();
    expect(repository.starts, 1);
    expect(find.text('詳細情報を取得中'), findsOneWidget);
    expect(find.text('Lensで見つかった日本酒'), findsWidgets);
    repository.done = true;
    repository.completion.complete('completed');
    await tester.pumpAndSettle();
    expect(find.text('解析完了'), findsOneWidget);
    expect(find.text('詳細情報を取得中'), findsNothing);
    expect(find.text('解析後の日本酒'), findsWidgets);
    expect(find.textContaining('3,456'), findsWidgets);
    expect(repository.starts, 1);
  });

  testWidgets('ラベル詳細解析中に回答し、完了しても下書きを保持する', (tester) async {
    final repository = _LensDetailsRepository();
    await _pumpLensPage(tester, repository, offerScanQuestions: true);
    await tester.pump();
    await tester.pump();
    await tester.scrollUntilVisible(find.text('YES →'), 180);
    await tester.tap(find.text('YES →'));
    await tester.pump();
    expect(find.text('好きな味だった？'), findsOneWidget);
    repository.done = true;
    repository.completion.complete('completed');
    await tester.pumpAndSettle();
    expect(find.text('飲んだ'), findsOneWidget);
    expect(find.text('回答を確認して記録する'), findsOneWidget);
    expect(find.text('好きな味だった？'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Lens解析失敗は情報を残し再試行できる', (tester) async {
    final repository = _LensDetailsRepository();
    await _pumpLensPage(tester, repository);
    await tester.pump();
    repository.completion.complete('failed');
    await tester.pumpAndSettle();
    expect(find.text('詳細情報を取得できませんでした'), findsOneWidget);
    expect(find.text('詳細情報を取得中'), findsNothing);
    expect(find.text('Lensで見つかった日本酒'), findsWidgets);
    repository.completion = Completer<String>();
    await tester.tap(find.text('再試行'));
    await tester.pump();
    expect(repository.starts, 2);
    expect(repository.retried, isTrue);
    repository.done = true;
    repository.completion.complete('completed');
    await tester.pumpAndSettle();
    expect(find.text('解析完了'), findsOneWidget);
  });

  testWidgets('閉じたLens詳細画面へ完了通知や取得を行わない', (tester) async {
    final repository = _LensDetailsRepository();
    await _pumpLensPage(tester, repository);
    await tester.pump();
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('ja'),
        home: Text('閉じた画面'),
      ),
    );
    repository.done = true;
    repository.completion.complete('completed');
    await tester.pumpAndSettle();
    expect(repository.overviews, 1);
    expect(find.text('解析完了'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('検索候補は詳細用とサムネイル用のURLを分けて保持する', () {
    final result = SakeMapSearchResult.fromJson({
      'sakeId': 26,
      'name': '鍋島',
      'source': 'master',
      'primaryImageUrl': 'https://example.com/600.jpg',
      'thumbnailImageUrl': 'https://example.com/146.jpg',
    });
    expect(result.primaryImageUrl, 'https://example.com/600.jpg');
    expect(result.thumbnailImageUrl, 'https://example.com/146.jpg');
    final legacy = SakeMapSearchResult.fromJson({
      'name': '鍋島',
      'imageUrl': 'https://example.com/old.jpg',
    });
    expect(legacy.primaryImageUrl, 'https://example.com/old.jpg');
    expect(legacy.thumbnailImageUrl, isNull);
  });

  test('保存した写真がある場合はYahoo商品画像を詳細へ混在させない', () {
    const fallback = VenueSake(
      sakeId: 123,
      name: '冩樂 純米吟醸',
      recordCount: 0,
      primaryImageUrl: 'https://images.example/yahoo.jpg',
    );
    final paths = detailImagePaths(
      personalRecord: const Sake(
        imagePaths: [
          '/local/front-bottle.jpg',
          'https://images.example/memory.jpg',
        ],
      ),
      overviewSake: const Sake(
        primaryImageUrl: 'https://images.example/yahoo.jpg',
      ),
      fallback: fallback,
    );

    expect(paths, [
      '/local/front-bottle.jpg',
      'https://images.example/memory.jpg',
    ]);
  });

  test('保存した写真がない場合だけYahooの600px商品画像を表示する', () {
    const fallback = VenueSake(
      sakeId: 123,
      name: '冩樂 純米吟醸',
      recordCount: 0,
      primaryImageUrl: 'https://images.example/list-fallback-600.jpg',
    );
    final paths = detailImagePaths(
      personalRecord: const Sake(imagePaths: []),
      overviewSake: const Sake(
        primaryImageUrl: 'https://images.example/yahoo-600.jpg',
      ),
      fallback: fallback,
    );

    expect(paths, ['https://images.example/yahoo-600.jpg']);
  });

  test('保存した写真があっても過去ユーザーの公開ラベル画像をすべて表示する', () {
    const fallback = VenueSake(sakeId: 123, name: '冩樂 純米吟醸', recordCount: 0);
    final paths = detailImagePaths(
      personalRecord: const Sake(
        imagePaths: ['https://images.example/my-label.jpg'],
      ),
      overviewSake: const Sake(),
      fallback: fallback,
      communityImagePaths: const [
        'https://images.example/my-label.jpg',
        'https://images.example/previous-user-front.jpg',
        'https://images.example/previous-user-back.jpg',
      ],
    );

    expect(paths, [
      'https://images.example/my-label.jpg',
      'https://images.example/previous-user-front.jpg',
      'https://images.example/previous-user-back.jpg',
    ]);
  });

  test('NoImageは除外し公開ユーザー画像を詳細の先頭にする', () {
    const fallback = VenueSake(
      sakeId: 123,
      name: '冩樂 純米吟醸',
      recordCount: 0,
      primaryImageUrl: sakeNoImageUrl,
    );
    final paths = detailImagePaths(
      personalRecord: null,
      overviewSake: const Sake(primaryImageUrl: sakeNoImageUrl),
      fallback: fallback,
      communityImagePaths: const ['https://images.example/community.jpg'],
    );

    expect(paths, ['https://images.example/community.jpg']);
  });

  test('実在するマスター画像は公開ユーザー画像より先にする', () {
    const fallback = VenueSake(
      sakeId: 123,
      name: '冩樂 純米吟醸',
      recordCount: 0,
      primaryImageUrl: sakeNoImageUrl,
    );
    final paths = detailImagePaths(
      personalRecord: null,
      overviewSake: const Sake(
        primaryImageUrl: 'https://images.example/master.jpg',
      ),
      fallback: fallback,
      communityImagePaths: const ['https://images.example/community.jpg'],
    );

    expect(paths, [
      'https://images.example/master.jpg',
      'https://images.example/community.jpg',
    ]);
  });

  test('味わいプロフィールの一致度は30〜100%で算出する', () {
    expect(
      calculateTastePreferenceMatchPercent(
        sakeValues: const [.7, .5, .4, .6, .8, .3],
        preferenceValues: const [.7, .5, .4, .6, .8, .3],
      ),
      100,
    );
    expect(
      calculateTastePreferenceMatchPercent(
        sakeValues: const [0, 0, 0, 0, 0, 0],
        preferenceValues: const [1, 1, 1, 1, 1, 1],
      ),
      30,
    );
    expect(
      calculateTastePreferenceMatchPercent(
        sakeValues: const [.5, .5, .5, .5, .5, .5],
        preferenceValues: const [.5, .5, .5, .5, .5, .5],
      ),
      100,
    );
    expect(
      calculateTastePreferenceMatchPercent(
        sakeValues: const [.6, .6, .6, .6, .6, .6],
        preferenceValues: const [.5, .5, .5, .5, .5, .5],
      ),
      78,
    );
  });

  test('一覧と詳細で共通の味わいマッチ度を使用する', () {
    const profile = SakeTasteProfileDetails(
      fruity: .7,
      sweetness: .5,
      acidity: .4,
      umami: .6,
      kire: .8,
      dryness: .3,
    );
    const preference = TastePreferenceProfile(
      fruity: .7,
      sweetness: .5,
      acidity: .4,
      umami: .6,
      kire: .8,
      spiciness: .3,
    );
    expect(
      calculateSakeTastePreferenceMatchPercent(
        profile: profile,
        preference: preference,
      ),
      100,
    );
  });

  test('あなたが感じた味わいの5段階評価を保存用JSONに保持する', () {
    const sake = Sake(
      personalTasteRatings: {
        'fruity': 5,
        'sweetness': 3,
        'acidity': 2,
        'umami': 4,
        'kire': 1,
        'spiciness': 2,
      },
    );

    expect(Sake.fromJson(sake.toJson()).personalTasteRatings, {
      'fruity': 5,
      'sweetness': 3,
      'acidity': 2,
      'umami': 4,
      'kire': 1,
      'spiciness': 2,
    });
  });

  testWidgets('sake_masterから取得した詳細を表示する', (tester) async {
    final launcher = _FakeUrlLauncher();
    final previousLauncher = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = previousLauncher);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = _FakeSakeScanRepository();
    await tester.pumpWidget(
      Provider<SakeScanRepository>.value(
        value: repository,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('ja'),
          home: SakeMasterDetailPage(
            venueSake: VenueSake(sakeId: 123, name: '一覧の名称', recordCount: 2),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.lastTrackView, isTrue);
    expect(find.byKey(const Key('detail-obi-divider')), findsWidgets);
    expect(find.byType(Divider), findsNothing);
    expect(find.text('ログインすると、あなたにおすすめかどうかが分かります！'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('マスター純米酒'), findsWidgets);
    expect(find.text('サンプル酒造'), findsWidgets);
    expect(find.text('やわらかな香りとすっきりした後味。'), findsOneWidget);
    expect(find.text('近くで飲める場所を探す'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
    expect(find.byKey(const Key('compact-sake-header')), findsOneWidget);
    await tester.scrollUntilVisible(find.text('基本スペック'), 300);
    expect(find.byKey(const Key('sake-taste-radar-chart')), findsOneWidget);
    await tester.scrollUntilVisible(find.text('この食事に合うかも！'), 300);
    expect(find.text('ぶり大根・魚の煮付け'), findsOneWidget);
    expect(
      find.byKey(const Key('pairing-assets/images/pairings/simmered_fish.jpg')),
      findsOneWidget,
    );
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('+2.5'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('容量と参考価格'), 300);
    expect(find.text('720 ml'), findsOneWidget);
    expect(find.text('¥2,300（税込）'), findsOneWidget);
    expect(find.text('¥2,150'), findsOneWidget);
    expect(find.byKey(const Key('shop-price-link-Yahoo!')), findsOneWidget);
    expect(find.text('¥2,096'), findsOneWidget);
    await tester.tap(find.byKey(const Key('shop-price-link-楽天市場')));
    await tester.pumpAndSettle();
    expect(
      launcher.openedUrl,
      'https://hb.afl.rakuten.co.jp/hgc/test/?pc=item',
    );
    expect(launcher.mode, PreferredLaunchMode.externalApplication);
    expect(find.text('¥2,180'), findsNothing);
    expect(find.text('¥2,080'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('みんなの平均評価と横スライドの評価カードを表示する', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = _FakeSakeScanRepository(
      overview: SakeOverview(
        sake: const Sake(sakeId: 123, name: '来福'),
        analysisCompleted: true,
        community: SakeCommunitySummary(
          averageRating: 4.2,
          reviewCount: 12,
          reviews: <SakeCommunityReview>[
            SakeCommunityReview(
              reviewId: 9,
              sakeId: 123,
              overallRating: 5,
              username: '酒好き',
              imageUrl: 'https://example.com/review.jpg',
              comment: '華やかでおいしい',
              tasteRatings: const {
                'fruity': 5,
                'sweetness': 4,
                'acidity': 3,
                'umami': 4,
                'kire': 5,
                'spiciness': 2,
              },
              createdAt: DateTime(2026, 9, 14),
              updatedAt: DateTime(2026, 9, 14),
            ),
            SakeCommunityReview(
              reviewId: 10,
              sakeId: 123,
              overallRating: 3,
              username: '辛口好き',
              tasteRatings: const {'acidity': 3},
              createdAt: DateTime(2026, 9, 14),
              updatedAt: DateTime(2026, 9, 14),
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(
      Provider<SakeScanRepository>.value(
        value: repository,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('ja'),
          home: SakeMasterDetailPage(
            venueSake: VenueSake(sakeId: 123, name: '来福', recordCount: 0),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('4.2'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('4.2 (12件)'), findsOneWidget);
    expect(find.text('華やかでおいしい'), findsOneWidget);
    final photo = tester.getRect(find.byKey(const Key('review-photo-9')));
    final chart = tester.getRect(find.byKey(const Key('review-taste-radar-9')));
    final chartPanel = tester.getRect(
      find.byKey(const Key('review-chart-panel-9')),
    );
    final comment = tester.getRect(find.text('華やかでおいしい'));
    expect(photo.height, greaterThanOrEqualTo(180));
    expect(photo.right, lessThan(chart.left));
    expect(chart.top - chartPanel.top, greaterThanOrEqualTo(30));
    expect(comment.top, greaterThan(photo.bottom));
    expect(comment.top, greaterThan(chart.bottom));
    expect(find.byKey(const Key('review-taste-radar-9')), findsOneWidget);
    expect(find.text('このお酒を評価'), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('community-review-carousel')).first,
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('酸味 3'), findsOneWidget);
    expect(find.byKey(const Key('review-taste-radar-10')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('評価カードは写真だけ・チャートだけならメディア領域を全幅で使う', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final longComment = List.filled(8, '華やかな香りと余韻を楽しめる一本です。').join();
    await tester.pumpWidget(
      Provider<SakeScanRepository>.value(
        value: _FakeSakeScanRepository(
          overview: SakeOverview(
            sake: const Sake(sakeId: 123, name: '来福'),
            analysisCompleted: true,
            community: SakeCommunitySummary(
              reviews: <SakeCommunityReview>[
                SakeCommunityReview(
                  reviewId: 11,
                  sakeId: 123,
                  overallRating: 5,
                  username: '写真だけ',
                  imageUrl: 'https://example.com/photo.jpg',
                  comment: longComment,
                  createdAt: DateTime(2026, 9, 14),
                  updatedAt: DateTime(2026, 9, 14),
                ),
                SakeCommunityReview(
                  reviewId: 12,
                  sakeId: 123,
                  overallRating: 4,
                  username: 'チャートだけ',
                  tasteRatings: const {
                    'fruity': 5,
                    'sweetness': 4,
                    'acidity': 3,
                    'umami': 4,
                    'kire': 5,
                    'spiciness': 2,
                  },
                  createdAt: DateTime(2026, 9, 14),
                  updatedAt: DateTime(2026, 9, 14),
                ),
              ],
            ),
          ),
        ),
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('ja'),
          home: SakeMasterDetailPage(
            venueSake: VenueSake(sakeId: 123, name: '来福', recordCount: 0),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    final photo = tester.getRect(find.byKey(const Key('review-photo-11')));
    expect(photo.width, greaterThan(250));
    final commentScroll = find.byKey(const Key('review-comment-scroll-11'));
    expect(tester.getSize(commentScroll).height, lessThanOrEqualTo(59));
    final commentTop = tester.getTopLeft(find.text(longComment)).dy;
    await tester.drag(commentScroll, const Offset(0, -70));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text(longComment)).dy, lessThan(commentTop));
    await tester.drag(
      find.byKey(const Key('community-review-carousel')).first,
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    final chartPanel = tester.getRect(
      find.byKey(const Key('review-chart-panel-12')),
    );
    expect(chartPanel.width, greaterThan(250));
    expect(find.byKey(const Key('review-photo-12')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('みんなの評価がないとき、マッチ度は全幅で左揃えにする', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      Provider<MyPageState?>.value(
        value: const MyPageState(
          tasteProfile: TastePreferenceProfile(
            fruity: .7,
            sweetness: .5,
            acidity: .4,
            umami: .6,
            kire: .8,
            spiciness: .3,
          ),
        ),
        child: Provider<SakeScanRepository>.value(
          value: _FakeSakeScanRepository(
            overview: const SakeOverview(
              sake: Sake(sakeId: 123, name: '来福'),
              analysisCompleted: true,
              master: SakeMasterDetails(
                tasteProfile: SakeTasteProfileDetails(
                  fruity: .7,
                  sweetness: .5,
                  acidity: .4,
                  umami: .6,
                  kire: .8,
                  dryness: .3,
                ),
              ),
            ),
          ),
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('ja'),
            home: SakeMasterDetailPage(
              venueSake: VenueSake(sakeId: 123, name: '来福', recordCount: 0),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final summary = tester.getRect(find.byKey(const Key('sake-score-summary')));
    final title = tester.getRect(find.text('あなたの好みマッチ度'));
    final percent = tester.getRect(find.text('100%'));
    final gauge = tester.getRect(find.byKey(const Key('sake-match-gauge')));
    expect((title.left - percent.left).abs(), lessThan(2));
    expect((title.left - gauge.left).abs(), lessThan(2));
    expect(gauge.width, greaterThan(summary.width * .8));
    expect(tester.takeException(), isNull);
  });

  testWidgets('マッチ度とみんなの評価を中央に揃え、画像との間隔を確保する', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = _FakeSakeScanRepository(
      overview: const SakeOverview(
        sake: Sake(sakeId: 123, name: '来福'),
        analysisCompleted: true,
        master: SakeMasterDetails(
          tasteProfile: SakeTasteProfileDetails(
            fruity: .7,
            sweetness: .5,
            acidity: .4,
            umami: .6,
            kire: .8,
            dryness: .3,
          ),
        ),
        community: SakeCommunitySummary(averageRating: 4.2, reviewCount: 12),
      ),
    );
    await tester.pumpWidget(
      Provider<MyPageState?>.value(
        value: const MyPageState(
          tasteProfile: TastePreferenceProfile(
            fruity: .7,
            sweetness: .5,
            acidity: .4,
            umami: .6,
            kire: .8,
            spiciness: .3,
          ),
        ),
        child: Provider<SakeScanRepository>.value(
          value: repository,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('ja'),
            home: SakeMasterDetailPage(
              venueSake: VenueSake(sakeId: 123, name: '来福', recordCount: 0),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final summary = tester.getRect(find.byKey(const Key('sake-score-summary')));
    final image = tester.getRect(find.byKey(const Key('sake-hero-image')));
    expect(image.top - summary.bottom, greaterThanOrEqualTo(16));
    final title = tester.getCenter(find.text('あなたの好みマッチ度'));
    final percent = tester.getCenter(find.text('100%'));
    final gauge = tester.getCenter(find.byKey(const Key('sake-match-gauge')));
    expect((title.dx - percent.dx).abs(), lessThan(2));
    expect((title.dx - gauge.dx).abs(), lessThan(2));
    final ratingTitle = tester.getCenter(find.text('みんなの評価').first);
    final ratingLine = tester.getCenter(
      find.byKey(const Key('sake-community-rating-line')),
    );
    expect((ratingTitle.dx - ratingLine.dx).abs(), lessThan(2));
    await tester.binding.setSurfaceSize(const Size(320, 844));
    await tester.pumpAndSettle();
    final narrowSummary = tester.getRect(
      find.byKey(const Key('sake-score-summary')),
    );
    final narrowImage = tester.getRect(
      find.byKey(const Key('sake-hero-image')),
    );
    expect(narrowImage.top - narrowSummary.bottom, greaterThanOrEqualTo(16));
    expect(tester.takeException(), isNull);
  });

  testWidgets('評価がない場合の余白と近くで飲める場所のCTAを表示する', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      Provider<SakeScanRepository>.value(
        value: _FakeSakeScanRepository(),
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('ja'),
          home: SakeMasterDetailPage(
            venueSake: VenueSake(sakeId: 123, name: '来福', recordCount: 0),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('まだ評価はありません'), 300);
    final emptyText = tester.widget<Text>(find.text('まだ評価はありません'));
    expect(emptyText.style?.fontSize, 12);
    final emptyRect = tester.getRect(find.text('まだ評価はありません'));
    final reviewRect = tester.getRect(find.text('このお酒を評価'));
    expect(reviewRect.left - emptyRect.right, greaterThanOrEqualTo(12));
    await tester.scrollUntilVisible(find.text('近くで飲める場所を探す'), 300);
    expect(
      find.ancestor(
        of: find.text('近くで飲める場所を探す'),
        matching: find.byType(FilledButton),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('解析回答は確認フォームに引き継ぎ、明示保存まで記録を変更しない', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final saved = SavedSakeNotifier()
      ..read = (<T>() => _GuestAuthRepository() as T);
    addTearDown(saved.dispose);
    await tester.pump();
    await saved.addSavedSake(
      const Sake(
        sakeId: 123,
        name: '日本酒',
        impression: '元のメモ',
        userTags: ['フルーティ'],
      ),
    );
    final original = saved.savedSakes.single;
    await tester.pumpWidget(
      Provider<AuthState>.value(
        value: const AuthState(),
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ja'),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showSakeRecordEditorSheet(
                  context,
                  notifier: saved,
                  sake: original,
                  draftMemo: '飲んだ\n好きな味だった',
                  draftPlace: const DrinkingPlace(displayName: '選んだお店'),
                ),
                child: const Text('確認'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('確認'));
    await tester.pumpAndSettle();
    final fields = tester
        .widgetList<TextField>(find.byType(TextField))
        .toList();
    expect(
      fields.any((f) => f.controller?.text == '元のメモ\n飲んだ\n好きな味だった'),
      isTrue,
    );
    expect(find.text('選んだお店'), findsOneWidget);
    expect(saved.savedSakes.single.impression, '元のメモ');
    expect(saved.savedSakes.single.drinkingPlace, isNull);
    await tester.scrollUntilVisible(
      find.text('記録を保存'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('記録を保存'));
    await tester.pumpAndSettle();
    expect(saved.savedSakes.single.impression, '元のメモ\n飲んだ\n好きな味だった');
    expect(saved.savedSakes.single.place, '選んだお店');
    expect(saved.savedSakes.single.userTags, ['フルーティ']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('あなたの記録の編集中に余白をタップするとフォーカスが外れる', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final saved = SavedSakeNotifier()
      ..read = (<T>() => _GuestAuthRepository() as T);
    addTearDown(saved.dispose);
    await saved.addSavedSake(const Sake(sakeId: 123, name: 'マスター純米酒'));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<SakeScanRepository>.value(value: _FakeSakeScanRepository()),
          Provider<SavedSakeNotifier>.value(value: saved),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('ja'),
          home: SakeMasterDetailPage(
            venueSake: VenueSake(sakeId: 123, name: 'マスター純米酒', recordCount: 0),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('編集'), 300);
    await tester.tap(find.text('編集'));
    await tester.pumpAndSettle();
    final memo = find.byType(TextField).first;
    await tester.tap(memo);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.text('あなたの記録を編集'));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('公開評価の感想入力中に別の項目をタップするとキーボードを閉じる', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthRepository>.value(value: _SignedInAuthRepository()),
          Provider<SakeScanRepository>.value(value: _FakeSakeScanRepository()),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('ja'),
          home: SakeMasterDetailPage(
            venueSake: VenueSake(sakeId: 123, name: '来福', recordCount: 0),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('このお酒を評価'), 300);
    await tester.tap(find.byKey(const Key('sake-community-review-button')));
    await tester.pumpAndSettle();
    final comment = find.byType(TextField);
    expect(tester.widget<TextField>(comment).maxLines, 3);
    await tester.ensureVisible(comment);
    await tester.tap(comment);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.text('辛さ').last);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
  });

  test('詳細APIの文字列数値と分類・スタイルを保持する', () {
    final overview = SakeOverview.fromJson({
      'sake': {
        'sakeId': 123,
        'name': '純米吟醸',
        'primaryImageUrl': 'https://example.com/detail.jpg',
        'thumbnailImageUrl': 'https://example.com/card.jpg',
        'polishingRatio': '50.0',
        'category': '純米吟醸',
        'imageProductUrl':
            'https://store.shopping.yahoo.co.jp/example/sake.html',
        'imagePrice': '2150',
        'imageCurrency': 'JPY',
        'detailViewCount': '8',
        'styles': [
          {'code': 'nama', 'name': '生酒'},
        ],
        'variants': [
          {'volumeMl': 720, 'suggestedPrice': '2300', 'taxIncluded': true},
        ],
      },
      'brewery': {'name': 'サンプル酒造'},
    });
    expect(overview.master.polishingRatio, 50);
    expect(overview.master.category, '純米吟醸');
    expect(overview.master.imagePrice, 2150);
    expect(overview.master.imageCurrency, 'JPY');
    expect(overview.master.detailViewCount, 8);
    expect(overview.sake.primaryImageUrl, 'https://example.com/detail.jpg');
    expect(overview.sake.thumbnailImageUrl, 'https://example.com/card.jpg');
    expect(overview.master.styles.single.name, '生酒');
    expect(overview.master.variants.single.suggestedPrice, 2300);
    expect(overview.sake.brewery, 'サンプル酒造');
  });

  testWidgets('取得失敗時は一覧情報を残して再試行できる', (tester) async {
    final repository = _FakeSakeScanRepository()..fail = true;
    await tester.pumpWidget(
      Provider<SakeScanRepository>.value(
        value: repository,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('ja'),
          home: SakeMasterDetailPage(
            venueSake: VenueSake(sakeId: 123, name: '一覧の名称', recordCount: 0),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ログインすると、あなたにおすすめかどうかが分かります！'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('一覧の名称'), findsWidgets);
    expect(find.text('詳細情報を取得できませんでした。'), findsOneWidget);
    repository.fail = false;
    await tester.tap(find.text('再試行'));
    await tester.pumpAndSettle();
    expect(find.text('マスター純米酒'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AI検索候補は詳細ページ内で情報を取得して表示する', (tester) async {
    final repository = _FakeSakeMenuRecognitionRepository();
    await tester.pumpWidget(
      Provider<SakeMenuRecognitionRepository>.value(
        value: repository,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('ja'),
          home: SakeMasterDetailPage(
            venueSake: VenueSake(
              searchToken: 'candidate:12',
              name: '鍋島 純米吟醸 山田錦 生酒',
              brewery: '富久千代酒造',
              type: '純米吟醸',
              recordCount: 0,
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    expect(find.text('詳細情報を取得中'), findsOneWidget);
    expect(find.text('鍋島 純米吟醸 山田錦 生酒'), findsWidgets);
    expect(repository.requestedToken, 'candidate:12');

    repository.complete();
    await tester.pumpAndSettle();
    expect(find.text('詳細情報を取得中'), findsNothing);
    expect(find.text('鍋島 純米吟醸'), findsWidgets);
    expect(find.text('鍋島 純米吟醸 山田錦 生酒'), findsNothing);
    expect(find.textContaining('未検証'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('AI解析済みの味わい説明'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('AI解析済みの味わい説明'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AI候補と詳細が不一致なら元の商品名を保ち選び直しを案内する', (tester) async {
    final repository = _FakeSakeMenuRecognitionRepository();
    await tester.pumpWidget(
      Provider<SakeMenuRecognitionRepository>.value(
        value: repository,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('ja'),
          home: SakeMasterDetailPage(
            venueSake: VenueSake(
              searchToken: 'candidate:12',
              name: '鍋島 純米吟醸 雄町 生酒',
              brewery: '富久千代酒造',
              type: '純米吟醸',
              recordCount: 0,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    repository.failIdentity();
    await tester.pumpAndSettle();
    expect(find.text('鍋島 純米吟醸 雄町 生酒'), findsWidgets);
    expect(find.textContaining('選択した商品と取得情報が一致しません'), findsOneWidget);
    expect(find.text('候補を選び直す'), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_outline), findsNothing);
    expect(find.byIcon(Icons.favorite_border), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AI候補の解決後は取得済みのIDと画像で保存・お気に入りを操作できる', (tester) async {
    final repository = _FakeSakeMenuRecognitionRepository();
    final saved = SavedSakeNotifier()
      ..read = (<T>() => _GuestAuthRepository() as T);
    final favorite = FavoriteNotifier()
      ..read = (<T>() => _GuestAuthRepository() as T);
    addTearDown(saved.dispose);
    addTearDown(favorite.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<SakeMenuRecognitionRepository>.value(value: repository),
          Provider<SavedSakeNotifier>.value(value: saved),
          Provider<FavoriteNotifier>.value(value: favorite),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('ja'),
          home: SakeMasterDetailPage(
            venueSake: VenueSake(
              searchToken: 'candidate:12',
              name: '鍋島',
              type: '純米吟醸',
              recordCount: 0,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byIcon(Icons.bookmark_outline), findsNothing);
    expect(find.byIcon(Icons.favorite_border), findsNothing);
    repository.complete();
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.bookmark_outline), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    await tester.tap(find.byIcon(Icons.bookmark_outline));
    await tester.pumpAndSettle();
    expect(saved.state.savedSakeList.single.sakeId, 456);
    expect(saved.state.savedSakeList.single.name, '鍋島 純米吟醸');
    expect(
      saved.state.savedSakeList.single.primaryImageUrl,
      'https://example.com/600.jpg',
    );
    expect(saved.state.savedSakeList.single.description, 'AI解析済みの味わい説明');
    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pumpAndSettle();
    expect(favorite.state.myFavoriteList.single.name, '鍋島 純米吟醸');
    await tester.tap(find.byIcon(Icons.bookmark));
    await tester.pumpAndSettle();
    expect(saved.state.savedSakeList, isEmpty);
    await tester.tap(find.byIcon(Icons.favorite));
    await tester.pumpAndSettle();
    expect(favorite.state.myFavoriteList, isEmpty);
    expect(repository.calls, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('未ログインでは詳細からのタイムライン共有を開始しない', (tester) async {
    final auth = _GuestAuthRepository();
    final saved = SavedSakeNotifier()..read = (<T>() => auth as T);
    addTearDown(saved.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthRepository>.value(value: auth),
          Provider<SavedSakeNotifier>.value(value: saved),
          Provider<SakeScanRepository>.value(value: _FakeSakeScanRepository()),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('ja'),
          home: SakeMasterDetailPage(
            venueSake: VenueSake(sakeId: 123, name: '来福', recordCount: 0),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sake-timeline-share-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('共有にはログインが必要です'), findsOneWidget);
    expect(saved.state.savedSakeList, isEmpty);
  });

  testWidgets('未保存酒を同期して確認後に公開し、編集・停止・失敗を重複なしで扱う', (tester) async {
    final auth = _SignedInAuthRepository();
    final sync = _FakeSavedSakeSyncRepository();
    final saved = SavedSakeNotifier()
      ..read = (<T>() {
        if (T == AuthRepository) return auth as T;
        if (T == SavedSakeSyncRepository) return sync as T;
        throw StateError('unexpected dependency $T');
      });
    addTearDown(saved.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthRepository>.value(value: auth),
          Provider<SavedSakeNotifier>.value(value: saved),
          Provider<SakeScanRepository>.value(value: _FakeSakeScanRepository()),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('ja'),
          home: SakeMasterDetailPage(
            venueSake: VenueSake(sakeId: 123, name: '来福', recordCount: 0),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sake-timeline-share-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(sync.syncCalls, 2);
    expect(sync.visibilityCalls, isEmpty);
    expect(find.text('公開内容を確認'), findsOneWidget);
    expect(find.text('公開名: テストユーザー'), findsOneWidget);
    expect(find.textContaining('感想メモ、個人タグ'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('timeline-share-comment')),
      '公開用コメント',
    );
    final confirmButton = find.byKey(const Key('timeline-share-confirm'));
    await tester.ensureVisible(confirmButton);
    await tester.pump();
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();
    expect(sync.visibilityCalls, [(isPublic: true, comment: '公開用コメント')]);
    expect(saved.state.savedSakeList.single.isPublic, isTrue);
    expect(saved.state.savedSakeList.single.timelineComment, '公開用コメント');

    await tester.tap(find.byKey(const Key('sake-timeline-share-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('タイムライン投稿を編集'), findsOneWidget);
    final stopButton = find.byKey(const Key('timeline-share-stop'));
    await tester.ensureVisible(stopButton);
    await tester.pump();
    await tester.tap(stopButton);
    await tester.pumpAndSettle();
    expect(saved.state.savedSakeList.single.isPublic, isFalse);

    sync.visibilitySuccess = false;
    await tester.tap(find.byKey(const Key('sake-timeline-share-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(confirmButton);
    await tester.pump();
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();
    expect(saved.state.savedSakeList.single.isPublic, isFalse);
    expect(saved.state.savedSakeList, hasLength(1));
  });
}

Future<void> _pumpCorrectionPage(
  WidgetTester tester,
  SakeScanRepository repository,
  SavedSakeNotifier saved, {
  Widget? home,
  Locale locale = const Locale('ja'),
  bool settle = true,
  RecentSakeHistory? history,
  PlaceMapRepository? catalog,
  SakeStampStore? stampStore,
}) async {
  final visibilityController = VisibilityDetectorController.instance;
  final previousInterval = visibilityController.updateInterval;
  visibilityController.updateInterval = Duration.zero;
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    visibilityController.updateInterval = previousInterval;
  });
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        if (stampStore != null) ChangeNotifierProvider.value(value: stampStore),
        Provider<SakeScanRepository>.value(value: repository),
        Provider<SavedSakeNotifier>.value(value: saved),
        if (history != null)
          ChangeNotifierProvider.value(value: history)
        else
          ChangeNotifierProvider(create: (_) => RecentSakeHistory()),
        Provider<SavedSakeState>.value(value: saved.state),
        if (catalog != null) Provider<PlaceMapRepository>.value(value: catalog),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home:
            home ??
            const SakeMasterDetailPage(
              venueSake: VenueSake(
                sakeId: 123,
                name: 'KURAMOTO 元の商品',
                recordCount: 0,
              ),
            ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

Future<void> _openSameBrandSelection(WidgetTester tester) async {
  final menu = find.byKey(const Key('sake-product-correction-menu'));
  await tester.ensureVisible(menu);
  await tester.pumpAndSettle();
  await tester.tap(menu);
  await tester.pumpAndSettle();
  await tester.tap(find.text('同じ銘柄から選び直す'));
  await tester.pumpAndSettle();
}

class _MapCatalogRepository extends PlaceMapRepository {
  _MapCatalogRepository() : super(_UnusedApiClient());
  @override
  Future<SakeCatalogPage<SakeMapSearchResult>> fetchBrandProducts(
    int brandId, {
    int? beforeId,
  }) async => const SakeCatalogPage(
    items: [SakeMapSearchResult(sakeId: 123, name: '一覧での名前', isMaster: true)],
  );
  @override
  Future<List<SakeProductOrigin>> fetchSakeOrigins(List<int> ids) async => [
    for (final id in ids)
      SakeProductOrigin(
        sakeId: id,
        canonicalSakeId: id,
        brandId: 11,
        prefectureCode: 15,
      ),
  ];
}

class _RelatedSelectionRepository extends _FakeSakeScanRepository
    implements RelatedSakeProductsRepository {
  final requests = <(int, int?)>[];
  bool failRelated = false;
  bool emptyRelated = false;

  @override
  Future<SakeOverview> fetchOverview(
    int sakeId, {
    bool trackView = false,
  }) async => SakeOverview(
    sake: Sake(
      sakeId: sakeId,
      brandId: 3942,
      name: sakeId == 123 ? 'KURAMOTO 元の商品' : 'KURAMOTO 続きの商品',
    ),
    analysisCompleted: true,
    brand: const SakeBrandDetails(id: 3942, name: 'KURAMOTO'),
    brewery: const SakeBreweryDetails(name: '倉本酒造株式会社'),
    // The overview intentionally has no embedded products: the selection must
    // use the same paginated catalog as the related-products section.
  );

  @override
  Future<RelatedSakeProductsPage> fetchRelatedProducts(
    int sakeId, {
    int? beforeId,
  }) async {
    requests.add((sakeId, beforeId));
    if (failRelated) throw StateError('test network error');
    if (emptyRelated || sakeId != 123) {
      return const RelatedSakeProductsPage(sakes: []);
    }
    if (beforeId == null) {
      return const RelatedSakeProductsPage(
        sakes: [
          Sake(sakeId: 123, name: 'KURAMOTO 元の商品'),
          Sake(sakeId: 122, name: 'KURAMOTO 別の商品'),
        ],
        nextCursor: 122,
      );
    }
    return const RelatedSakeProductsPage(
      sakes: [Sake(sakeId: 120, name: 'KURAMOTO 続きの商品')],
    );
  }
}

class _GuestAuthRepository implements AuthRepository {
  @override
  get currentUser => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SignedInAuthRepository implements AuthRepository {
  @override
  User? get currentUser => _FakeUser();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUser implements User {
  @override
  String get uid => 'user-72';
  @override
  String? get displayName => 'テストユーザー';
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedApiClient implements ApiClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSavedSakeSyncRepository extends SavedSakeSyncRepository {
  _FakeSavedSakeSyncRepository() : super(_UnusedApiClient());

  int syncCalls = 0;
  bool visibilitySuccess = true;
  final List<({bool isPublic, String? comment})> visibilityCalls = [];

  @override
  Future<bool> syncSavedSake({
    required SavedSakeSyncStage stage,
    required String userId,
    required Sake sake,
    File? imageFile,
    bool? isPublic,
    bool publicLabelContribution = false,
  }) async {
    syncCalls++;
    return true;
  }

  @override
  Future<List<Sake>> fetchSavedSakes(String userId) async => const [];

  @override
  Future<bool> updateSavedSakeVisibility({
    required String userId,
    required String savedId,
    required bool isPublic,
    String? timelineComment,
  }) async {
    visibilityCalls.add((isPublic: isPublic, comment: timelineComment));
    return visibilitySuccess;
  }
}

class _FakeUrlLauncher extends UrlLauncherPlatform {
  @override
  get linkDelegate => null;
  String? openedUrl;
  PreferredLaunchMode? mode;
  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    openedUrl = url;
    mode = options.mode;
    return true;
  }
}

class _UnusedSakeMenuRecognitionApiClient
    implements SakeMenuRecognitionApiClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSakeMenuRecognitionRepository extends SakeMenuRecognitionRepository {
  _FakeSakeMenuRecognitionRepository()
    : super(_UnusedSakeMenuRecognitionApiClient());

  final _completer = Completer<SakeOverview?>();
  String? requestedToken;
  int calls = 0;

  @override
  Future<SakeOverview?> resolveSakeCandidateOverview(String searchToken) {
    requestedToken = searchToken;
    calls++;
    return _completer.future;
  }

  void complete() {
    _completer.complete(
      const SakeOverview(
        sake: Sake(
          sakeId: 456,
          primaryImageUrl: 'https://example.com/600.jpg',
          thumbnailImageUrl: 'https://example.com/146.jpg',
          name: '鍋島 純米吟醸',
          brewery: '富久千代酒造',
          type: '純米吟醸',
          description: 'AI解析済みの味わい説明',
        ),
        analysisCompleted: true,
      ),
    );
  }

  void failIdentity() {
    _completer.completeError(
      const SakeCandidateResolutionException(
        '選択した商品と取得情報が一致しません。元の候補を保持したまま再検索してください。',
      ),
    );
  }
}

class _FakeSakeScanRepository implements SakeScanRepository {
  @override
  Future<SakeScanResult> startBackLabelFallback() async => const SakeScanResult(
    status: SakeScanApiStatus.needBackLabel,
    scanSessionId: 'scan_fallback',
  );

  _FakeSakeScanRepository({this.overview});

  SakeOverview? overview;
  int fetchCalls = 0;
  bool fail = false;
  bool? lastTrackView;

  @override
  Future<Map<int, SakeTasteProfileDetails>> fetchTasteProfiles(
    List<int> sakeIds,
  ) async => <int, SakeTasteProfileDetails>{};

  @override
  Future<SakeOverview> fetchOverview(
    int sakeId, {
    bool trackView = false,
  }) async {
    fetchCalls++;
    lastTrackView = trackView;
    if (fail) throw Exception('test failure');
    return overview ??
        const SakeOverview(
          sake: Sake(
            sakeId: 123,
            name: 'マスター純米酒',
            brewery: 'サンプル酒造',
            type: '純米酒',
            description: 'やわらかな香りとすっきりした後味。',
          ),
          analysisCompleted: true,
          master: SakeMasterDetails(
            imageSource: 'yahoo_shopping',
            imageProductUrl:
                'https://store.shopping.yahoo.co.jp/example/sake.html',
            imagePrice: 2150,
            imageCurrency: 'JPY',
            rakutenOffer: SakeShopOffer(
              price: 2096,
              affiliateUrl: 'https://hb.afl.rakuten.co.jp/hgc/test/?pc=item',
            ),
            category: '純米',
            polishingRatio: 50,
            sakeMeterValue: 2.5,
            tasteProfile: SakeTasteProfileDetails(
              fruity: .72,
              sweetness: .54,
              acidity: .48,
              umami: .7,
              kire: .64,
              dryness: .52,
              aroma: .72,
              body: .66,
            ),
            variants: [
              SakeProductVariant(
                volumeMl: 720,
                suggestedPrice: 2300,
                taxIncluded: true,
                currency: 'JPY',
              ),
            ],
          ),
        );
  }

  @override
  Future<SakeScanResult> scanFront(File image) => throw UnimplementedError();

  @override
  Future<SakeScanResult> scanBack(String scanSessionId, File image) =>
      throw UnimplementedError();

  @override
  Future<SakeScanConfirmation> confirm(String scanSessionId, int sakeId) =>
      throw UnimplementedError();

  @override
  Future<void> rejectCandidates(String scanSessionId, List<int> sakeIds) =>
      throw UnimplementedError();
}

Future<void> _pumpLensPage(
  WidgetTester tester,
  SakeScanRepository repository, {
  bool offerScanQuestions = false,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    Provider<SakeScanRepository>.value(
      value: repository,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ja'),
        home: SakeMasterDetailPage(
          offerScanQuestions: offerScanQuestions,
          venueSake: const VenueSake(
            sakeId: 123,
            name: '取得済みの名前',
            recordCount: 0,
          ),
        ),
      ),
    ),
  );
}

class _LensDetailsRepository extends _FakeSakeScanRepository
    implements LensDetailAnalysisRepository {
  Completer<String> completion = Completer<String>();
  bool done = false;
  bool retried = false;
  int starts = 0;
  int overviews = 0;
  @override
  Future<String> startLensDetailAnalysis(int sakeId, {bool retry = false}) {
    starts++;
    retried = retry;
    return completion.future;
  }

  @override
  Future<String> fetchLensDetailAnalysisStatus(int sakeId) => completion.future;
  @override
  Future<SakeOverview> fetchOverview(
    int sakeId, {
    bool trackView = false,
  }) async {
    overviews++;
    return SakeOverview(
      sake: Sake(
        sakeId: sakeId,
        name: done ? '解析後の日本酒' : 'Lensで見つかった日本酒',
        description: done ? '解析後の説明' : '取得済みLens情報',
      ),
      analysisCompleted: done,
      isProvisional: true,
      lensDetailAnalysisStatus: done ? 'completed' : 'idle',
      master: SakeMasterDetails(
        imagePrice: done ? 3456 : 1234,
        imageCurrency: 'JPY',
        imageProductUrl: 'https://example.com/item',
      ),
    );
  }
}
