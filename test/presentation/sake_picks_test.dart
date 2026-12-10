import 'package:mola_gemini_flutter_template/presentation/common/widgets/preference_radar_chart.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/saved_sake/saved_sake_notifier.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_picks/picks_sake_picker.dart';
import 'package:mola_gemini_flutter_template/presentation/my_page/widgets/my_picks_preview.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/my_page/my_page_notifier.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/preferences/taste_preference_profile.dart';
import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:chopper/chopper.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/auth/auth_notifier.dart';
import 'package:mola_gemini_flutter_template/domain/repository/place_map_repository.dart';
import 'package:mola_gemini_flutter_template/domain/repository/sake_picks_repository.dart';
import 'package:mola_gemini_flutter_template/infrastructure/api_client/api_client.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_picks/picks_editor.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_picks/picks_pages.dart';

class _Preferences extends Fake implements MyPageNotifier {
  TastePreferenceProfile? result;
  String? description;
  @override
  Future<void> applyRegisteredPickAnalysis(
    String uid,
    TastePreferenceProfile profile,
    String text,
  ) async {
    expect(uid, 'me');
    result = profile;
    description = text;
  }
}

class _User extends Fake implements User {
  @override
  String get uid => 'me';
  @override
  bool get isAnonymous => false;
}

class _Place extends Fake implements PlaceMapRepository {
  @override
  Future<List<SakeMapSearchResult>> searchSakeMasters(String query) async => [
    const SakeMapSearchResult(sakeId: 22, name: '庭のうぐいす', isMaster: true),
  ];
}

Map<String, dynamic> pick(int slot, int id, String name, String note) => {
  'slot': slot,
  'sakeId': id,
  'name': name,
  'note': note,
  'available': true,
};
void main() {
  testWidgets('マイページで7枠を同じ行に表示し、変更とログアウトを反映する', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    var count = 7;
    var requests = 0;
    var taps = 0;
    var fail = false;
    final repo = SakePicksRepository(
      ApiClient.create(
        ChopperClient(
          baseUrl: Uri.parse('https://test.invalid/api'),
          converter: const JsonConverter(),
          client: MockClient((req) async {
            expect(req.url.path, '/api/sake-picks/me');
            requests++;
            if (fail) return http.Response('', 503);
            return http.Response.bytes(
              utf8.encode(
                jsonEncode({
                  'username': 'さくら',
                  'picks': [
                    for (var i = 0; i < count; i++) pick(i, i + 1, '推し$i', ''),
                  ],
                }),
              ),
              200,
              headers: {'content-type': 'application/json'},
            );
          }),
        ),
      ),
    );
    Widget view(String? uid) => ChangeNotifierProvider.value(
      value: repo,
      child: MaterialApp(
        locale: const Locale('ja'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MyPicksPreview(
            ownerUid: uid,
            offerRegistration: true,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await t.pumpWidget(view('me'));
    await t.pumpAndSettle();
    final photos = find.byType(PickPhoto);
    expect(photos, findsNWidgets(7));
    expect(t.getTopLeft(photos.first).dy, t.getTopLeft(photos.last).dy);
    expect(t.getBottomRight(photos.last).dx, lessThanOrEqualTo(304));
    await t.tap(photos.last);
    expect(taps, 1);
    count = 2;
    repo.refresh();
    await t.pumpAndSettle();
    expect(photos, findsNWidgets(2));
    expect(find.byIcon(Icons.add), findsNWidgets(5));
    await t.pumpWidget(view(null));
    await t.pumpAndSettle();
    expect(photos, findsNothing);
    expect(find.byIcon(Icons.add), findsNWidgets(7));
    expect(requests, 2);
    fail = true;
    await t.pumpWidget(view('other'));
    await t.pumpAndSettle();
    expect(find.text('写真を読み込み直す'), findsOneWidget);
    fail = false;
    await t.tap(find.text('写真を読み込み直す'));
    await t.pumpAndSettle();
    expect(photos, findsNWidgets(2));
  });

  testWidgets('登録案内はマイページを開いた未登録者に一度だけ表示する', (t) async {
    SharedPreferences.setMockInitialValues({});
    var revision = 0;
    var registrations = 0;
    final repo = SakePicksRepository(
      ApiClient.create(
        ChopperClient(
          baseUrl: Uri.parse('https://test.invalid/api'),
          converter: const JsonConverter(),
          client: MockClient(
            (_) async => http.Response.bytes(
              utf8.encode(
                jsonEncode({
                  'username': 'テスト',
                  'revision': revision,
                  'picks': [],
                }),
              ),
              200,
              headers: {'content-type': 'application/json'},
            ),
          ),
        ),
      ),
    );
    Future<void> visit(String? uid, {bool active = true}) async {
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: repo,
          child: MaterialApp(
            locale: const Locale('ja'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: MyPicksPreview(
                ownerUid: uid,
                offerRegistration: active,
                onTap: () => registrations++,
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    final action = find.text('推しを登録する');
    await visit(null);
    expect(action, findsNothing);
    await visit('alice', active: false);
    expect(action, findsNothing);
    await visit('alice');
    expect(action, findsOneWidget);
    await t.tap(find.text('閉じる'));
    await t.pumpAndSettle();
    expect(registrations, 0);
    await t.pumpWidget(const SizedBox());
    await visit('alice');
    expect(action, findsNothing);
    await visit('bob');
    expect(action, findsOneWidget);
    await t.tap(action);
    await t.pumpAndSettle();
    expect(registrations, 1);
    await visit('bob', active: false);
    await visit('bob');
    expect(action, findsNothing);
    revision = 2;
    await visit('past-owner');
    expect(action, findsNothing);
  });

  testWidgets('ホームともっとみるから公開プロフィールの2グループを読める', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final collection = {
      'id': 7,
      'username': 'さくら',
      'picks': [
        pick(0, 21, '黒龍', '食事の始めに。\n冷やして。\n三口目も楽しめる。'),
        pick(1, 23, '七田', '燗で飲みたい'),
        pick(2, 24, '仙禽', '夏の定番'),
        pick(3, 22, '庭のうぐいす', 'ゆっくり飲みたい一本'),
        pick(4, 25, '山本', ''),
      ],
    };
    final paths = <String>[];
    final repo = SakePicksRepository(
      ApiClient.create(
        ChopperClient(
          baseUrl: Uri.parse('https://test.invalid/api'),
          converter: const JsonConverter(),
          client: MockClient((req) async {
            paths.add(
              req.url.hasQuery
                  ? '${req.url.path}?${req.url.query}'
                  : req.url.path,
            );
            final detail =
                req.url.path.endsWith('/7') || req.url.path.endsWith('/me');
            return http.Response.bytes(
              utf8.encode(
                jsonEncode(
                  detail
                      ? collection
                      : {
                          'lists': [
                            collection,
                            {
                              'id': 8,
                              'username': 'はる',
                              'picks': [pick(3, 26, '春鹿', '公開コメント')],
                            },
                          ],
                          'nextCursor': null,
                        },
                ),
              ),
              200,
              headers: {'content-type': 'application/json'},
            );
          }),
        ),
      ),
    );
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: repo),
          Provider.value(value: AuthState(user: _User())),
        ],
        child: const MaterialApp(
          locale: const Locale('ja'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: PicksFeed()),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('黒龍、七田、仙禽、庭のうぐいす ほか').hitTestable(), findsOneWidget);
    expect(find.text('春鹿'), findsOneWidget);
    expect(find.text('公開コメント'), findsNothing);
    await t.tap(find.text('もっとみる'));
    await t.pumpAndSettle();
    expect(t.getCenter(find.byType(SegmentedButton<bool>)).dx, closeTo(195, 1));
    await t.tap(find.text('推しを登録'));
    await t.pumpAndSettle();
    expect(find.byType(PicksEditor), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tap(find.text('好みが近い順'));
    await t.pumpAndSettle();
    expect(paths.last, '/api/sake-picks?sort=similar');
    await t.tap(find.text('新着順'));
    await t.pumpAndSettle();
    expect(paths.last, '/api/sake-picks');
    await t.tap(find.text('さくら'));
    await t.pumpAndSettle();
    expect(find.text('さくらさんの推し'), findsOneWidget);
    expect(find.bySemanticsLabel('不動の3本'), findsOneWidget);
    expect(find.text('至高の7本'), findsOneWidget);
    final heights = [
      for (final name in ['黒龍', '七田', '仙禽'])
        t
            .getSize(
              find
                  .ancestor(of: find.text(name), matching: find.byType(InkWell))
                  .first,
            )
            .height,
    ];
    expect(heights.toSet(), hasLength(1));
    final gallery = find.ancestor(
      of: find.text('仙禽'),
      matching: find.byType(SingleChildScrollView),
    );
    await t.drag(gallery, const Offset(-600, 0));
    await t.pumpAndSettle();
    expect(find.text('仙禽').hitTestable(), findsOneWidget);
    expect(find.text('夏の定番').hitTestable(), findsOneWidget);
    expect(find.bySemanticsLabel('推し4本'), findsOneWidget);
    expect(find.text('ゆっくり飲みたい一本'), findsOneWidget);
    expect(paths.last, '/api/sake-picks/7?include=related');
  });

  testWidgets('公開プロフィールの軸が中央に揃い、本人は編集でき、関連先は別人になる', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final peer = {
      'id': 8,
      'username': 'はる',
      'picks': [pick(3, 21, '春鹿', '')],
    };
    final mine = {
      'id': 7,
      'username': 'さくら',
      'isOwner': true,
      'sharesTaste': true,
      'tasteProfile': {
        for (final key in [
          'fruity',
          'sweetness',
          'acidity',
          'umami',
          'kire',
          'spiciness',
        ])
          key: .5,
      },
      'picks': [pick(3, 22, '七田', '')],
      'related': [peer],
    };
    final repo = SakePicksRepository(
      ApiClient.create(
        ChopperClient(
          baseUrl: Uri.parse('https://test.invalid/api'),
          converter: const JsonConverter(),
          client: MockClient(
            (req) async => http.Response.bytes(
              utf8.encode(
                jsonEncode(req.url.path.endsWith('/8') ? peer : mine),
              ),
              200,
              headers: {'content-type': 'application/json'},
            ),
          ),
        ),
      ),
    );
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: repo),
          Provider.value(value: AuthState(user: _User())),
        ],
        child: const MaterialApp(
          locale: Locale('ja'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,

          home: PickProfilePage(id: 7),
        ),
      ),
    );
    await t.pumpAndSettle();
    final radar = find.byType(PreferenceRadarChart);
    final plot = find
        .descendant(of: radar, matching: find.byType(CustomPaint))
        .first;
    final center = t.getCenter(plot);
    final labels = AppLocalizations.of(t.element(radar));
    Offset label(String value) => t.getCenter(find.text(value));
    expect(center.dx, closeTo(195, 1));
    expect(t.getSize(plot).width, lessThan(250));
    expect(label(labels.axisFruity).dx, closeTo(center.dx, 1));
    expect(label(labels.axisUmami).dx, closeTo(center.dx, 1));
    expect(
      label(labels.axisSweetness).dy,
      closeTo(label(labels.axisSpiciness).dy, 1),
    );
    expect(
      label(labels.axisAcidity).dy,
      closeTo(label(labels.axisFinish).dy, 1),
    );
    expect(label(labels.axisSweetness).dx, greaterThan(center.dx));
    await t.tap(find.text('編集'));
    await t.pumpAndSettle();
    expect(find.byType(PicksEditor), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('はるさんの推し'));
    await t.tap(find.text('はるさんの推し'));
    await t.pumpAndSettle();
    expect(find.text('編集'), findsNothing);
    expect(find.text('はるさんの推し'), findsOneWidget);
    expect(find.text('この人と好みが近い人の推し7本'), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('保存酒が空でも検索でき、未紐付けの酒は名前で候補を確認できる', (t) async {
    Widget picker(List<Sake> saved) => MultiProvider(
      providers: [
        Provider.value(value: AuthState(user: _User())),
        Provider.value(value: SavedSakeState(savedSakeList: saved)),
        Provider<PlaceMapRepository>.value(value: _Place()),
      ],
      child: const MaterialApp(
        locale: const Locale('ja'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PicksSakePicker(ownerUid: 'me', usedIds: {21}),
        ),
      ),
    );
    await t.pumpWidget(picker([]));
    expect(find.text('保存酒はまだありません。'), findsOneWidget);
    await t.tap(find.text('すべてのお酒から探す'));
    await t.pumpAndSettle();
    expect(find.textContaining('このメニュー'), findsNothing);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.pumpWidget(
      picker([const Sake(name: 'うぐいす'), const Sake(name: '黒龍', sakeId: 21)]),
    );
    await t.pumpAndSettle();
    expect(find.text('選択済み'), findsOneWidget);
    await t.tap(find.text('うぐいす'));
    await t.pumpAndSettle();
    expect(
      t.widget<TextField>(find.byType(TextField)).controller!.text,
      'うぐいす',
    );
    expect(find.text('庭のうぐいす'), findsOneWidget);
  });

  testWidgets('マスターを追加し、ひとことと枠を入れ替えて保存し、削除できる', (t) async {
    t.view.physicalSize = const Size(900, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final preferences = _Preferences();
    var registrations = 0;
    const summary = 'すっきりした後口と、やさしい甘みが好みのようです。';
    final result = {
      'token': 'preview-token',
      'preference': summary,
      'profile': {
        'fruity': .56,
        'sweetness': .43,
        'acidity': .52,
        'umami': .48,
        'kire': .6,
        'spiciness': .32,
      },
    };
    final initial = pick(0, 21, '黒龍', '食事の始めに');
    var values = <Map<String, dynamic>>[initial];
    var revision = 1;
    final repo = SakePicksRepository(
      ApiClient.create(
        ChopperClient(
          baseUrl: Uri.parse('https://test.invalid/api'),
          converter: const JsonConverter(),
          client: MockClient((req) async {
            if (req.url.path.endsWith('/me/analysis')) {
              final body = jsonDecode(req.body);
              expect(body['revision'], revision);
              expect(body['ownerUid'], 'me');
              if (req.method == 'PUT') {
                registrations++;
                expect(body['token'], result['token']);
              } else {
                expect(req.method, 'POST');
              }
              return http.Response.bytes(
                utf8.encode(jsonEncode(result)),
                200,
                headers: {'content-type': 'application/json'},
              );
            }
            if (req.method == 'PUT') {
              final body = jsonDecode(req.body);
              expect(body['revision'], revision);
              expect(body['ownerUid'], 'me');
              expect(body['shareTaste'], (body['picks'] as List).isNotEmpty);
              revision++;
              values = [
                for (final p in body['picks'])
                  pick(
                    p['slot'],
                    p['sakeId'],
                    p['sakeId'] == 21 ? '黒龍' : '庭のうぐいす',
                    p['note'],
                  ),
              ];
            }
            return http.Response.bytes(
              utf8.encode(
                jsonEncode({
                  'id': 7,
                  'username': 'さくら',
                  'revision': revision,
                  'sharesTaste': revision > 1,
                  'picks': values,
                }),
              ),
              200,
              headers: {'content-type': 'application/json'},
            );
          }),
        ),
      ),
    );
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: repo),
          Provider.value(value: AuthState(user: _User())),
          Provider.value(
            value: const SavedSakeState(
              savedSakeList: [
                Sake(sakeId: 22, name: '庭のうぐいす'),
                Sake(sakeId: 22, name: '同じ商品の別記録'),
                Sake(sakeId: 24, name: '保存を外した記録', isBookmarked: false),
              ],
            ),
          ),
          Provider<PlaceMapRepository>.value(value: _Place()),

          Provider<MyPageNotifier>.value(value: preferences),
        ],
        child: const MaterialApp(
          locale: Locale('ja'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,

          home: PicksEditor(ownerUid: 'me'),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('不動の3本'), findsOneWidget);
    expect(find.bySemanticsLabel('推し4本'), findsOneWidget);
    expect(find.textContaining('マイページのチャート'), findsOneWidget);
    // An existing list can consent without changing any picks.
    await t.tap(find.text('公開して保存'));
    await t.pumpAndSettle();
    expect(revision, 2);
    expect(find.text('公開して保存'), findsNothing);
    final top = t.getRect(find.bySemanticsLabel('不動の3本・2本目を選ぶ'));
    final topRight = t.getRect(find.bySemanticsLabel('不動の3本・3本目を選ぶ'));
    expect(top.top, topRight.top);
    expect(top.size, topRight.size);
    final lower = List.generate(
      4,
      (i) => t.getRect(find.bySemanticsLabel('推し4本・${i + 1}本目を選ぶ')),
    );
    expect(lower[0].top, lower[1].top);
    expect(lower[0].left, lower[2].left);
    expect(lower[2].top, lower[3].top);
    expect(lower[2].top, greaterThan(lower[0].bottom));
    await t.tap(find.bySemanticsLabel('推し4本・1本目を選ぶ'));
    await t.pumpAndSettle();
    expect(find.text('保存酒から選ぶ'), findsOneWidget);
    expect(find.text('同じ商品の別記録'), findsNothing);
    expect(find.text('保存を外した記録'), findsNothing);
    expect(t.testTextInput.isVisible, isFalse);
    await t.tap(find.text('庭のうぐいす'));
    await t.pumpAndSettle();
    final analysisButton = t.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, '推しから好みを解析'),
    );
    expect(analysisButton.onPressed, isNull);
    const disabled = {WidgetState.disabled};
    final style = analysisButton.style!;
    final background = style.backgroundColor!.resolve(disabled)!;
    for (final color in [style.foregroundColor, style.iconColor]) {
      final foreground = color!.resolve(disabled)!;
      final contrast =
          (foreground.computeLuminance() + 0.05) /
          (background.computeLuminance() + 0.05);
      expect(contrast, greaterThanOrEqualTo(4.5));
    }
    await t.tap(find.byTooltip('推しを編集').last);
    await t.pumpAndSettle();
    await t.tap(find.text('ひとことを編集'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), '春に飲みたい');
    await t.tap(find.text('決定'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('推しを編集').first);
    await t.pumpAndSettle();
    await t.tap(find.text('順番・枠を入れ替える'));
    await t.pumpAndSettle();
    await t.tap(find.text('推し4本 · 1本目'));
    await t.pumpAndSettle();
    await t.tap(find.text('公開して保存'));
    await t.pumpAndSettle();
    expect(values.map((p) => [p['slot'], p['sakeId'], p['note']]), [
      [0, 22, '春に飲みたい'],
      [3, 21, '食事の始めに'],
    ]);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await t.tap(find.text('推しから好みを解析'));
    await t.pumpAndSettle();
    expect(find.byType(PreferenceRadarChart), findsOneWidget);
    expect(
      t.getRect(find.byType(PreferenceRadarChart)).bottom,
      lessThan(t.getRect(find.text(summary)).top),
    );
    await t.tap(find.text('閉じる'));
    await t.pumpAndSettle();
    expect(registrations, 0);
    expect(preferences.result, isNull);
    await t.tap(find.text('推しから好みを解析'));
    await t.pumpAndSettle();
    await t.tap(find.text('好みに登録する'));
    await t.pumpAndSettle();
    expect(registrations, 1);
    expect(preferences.result?.spiciness, .32);
    expect(preferences.description, summary);
    await t.tap(find.byTooltip('推しを編集').last);
    await t.pumpAndSettle();
    await t.tap(find.text('この枠から外す'));
    await t.pumpAndSettle();
    await t.tap(find.text('公開して保存'));
    await t.pumpAndSettle();
    expect(values.single['sakeId'], 22);
  });
}
