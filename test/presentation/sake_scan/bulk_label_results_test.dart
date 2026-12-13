import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mola_gemini_flutter_template/common/logger.dart';
import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/sake_label_scan.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/auth/auth_notifier.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/favorite/favorite_notifier.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/saved_sake/saved_sake_notifier.dart';
import 'package:mola_gemini_flutter_template/domain/repository/auth_repository.dart';
import 'package:mola_gemini_flutter_template/domain/repository/place_map_repository.dart';
import 'package:mola_gemini_flutter_template/domain/repository/sake_menu_recognition_repository.dart';
import 'package:mola_gemini_flutter_template/domain/repository/sake_scan_repository.dart';
import 'package:mola_gemini_flutter_template/domain/services/bulk_label_analysis.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_scan/bulk_label_page.dart';
import 'package:mola_gemini_flutter_template/presentation/menu_search/widgets/menu_history_sake_tile.dart';

class TestUser implements User {
  TestUser(this.uid);
  @override
  final String uid;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class Auth implements AuthRepository {
  User? user = TestUser('bulk-owner');
  @override
  User? get currentUser => user;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class Records implements SavedSakeNotifier {
  Records(this.sakes);
  final List<Sake> sakes;
  @override
  List<Sake> get savedSakes => sakes;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class Favorites implements FavoriteNotifier {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class Menus implements SakeMenuRecognitionRepository {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class Places implements PlaceMapRepository {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class Scans implements SakeScanRepository {
  @override
  Future<SakeOverview> fetchOverview(int id, {bool trackView = false}) async =>
      SakeOverview.fromJson({
        'sake': {
          'sakeId': id,
          'name': '結果のお酒',
          'description': '説明',
          'tasteProfile': {
            'fruity': .5,
            'sweetness': .5,
            'acidity': .5,
            'umami': .5,
            'kire': .5,
            'dryness': .5,
          },
        },
      });
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  setUpAll(loggerConfigure);
  testWidgets(
    'completed batch opens a fresh form without deleting saved sake or replaying awards',
    (t) async {
      const key = 'bulk-owner';
      final storage = 'bulk_label_batch_v1:${sha256.convert(utf8.encode(key))}';
      const sake = Sake(
        savedId: 'already-posted',
        sakeId: 42,
        name: '保存済み',
        isPublic: true,
      );
      SharedPreferences.setMockInitialValues({
        storage: jsonEncode({
          'ownerId': key,
          'publishAgreed': true,
          'place': const DrinkingPlace(
            providerPlaceId: 'place',
            displayName: '以前の店',
          ).toJson(),
          'jobs': [
            BulkLabelJob(
              savedId: 'already-posted',
              imagePath: '/unchanged-photo.jpg',
              sake: sake,
              phase: BulkLabelPhase.done,
              awardPresented: false,
            ).toJson(),
          ],
        }),
      });
      final records = Records([sake]);
      await t.pumpWidget(
        MultiProvider(
          providers: [
            Provider<AuthRepository>.value(value: Auth()),
            Provider<SavedSakeNotifier>.value(value: records),
          ],
          child: const MaterialApp(
            locale: Locale('ja'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: BulkLabelPage(),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.byType(BulkLabelRequirements), findsOneWidget);
      expect(find.text('以前の店'), findsNothing);
      expect(find.byKey(const Key('bulk-unfinished-notice')), findsNothing);
      expect(
        (await SharedPreferences.getInstance()).containsKey(storage),
        isFalse,
      );
      expect(records.savedSakes.single, same(sake));
      expect(t.takeException(), isNull);
    },
  );
  testWidgets(
    'unfinished batch is opt-in, reuses menu cards and hides on account change',
    (t) async {
      final dir = Directory.systemTemp.createTempSync('bulk-results');
      addTearDown(() => dir.deleteSync(recursive: true));
      final photo = File('${dir.path}/photo.png');
      photo.writeAsBytesSync(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVQIHWP4z8DwHwAFgAI/ScLbtAAAAABJRU5ErkJggg==',
        ),
      );
      const place = DrinkingPlace(
        providerPlaceId: 'same',
        displayName: '共通の飲んだ場所',
      );
      final sake = Sake(
        savedId: 'bulk-1',
        sakeId: 51,
        name: '結果のお酒',
        isPublic: true,
        place: place.displayName,
        drinkingPlace: place,
      );
      final job = BulkLabelJob(
        savedId: 'bulk-1',
        imagePath: photo.path,
        phase: BulkLabelPhase.done,
        sake: sake,
        awardPresented: true,
      );
      SharedPreferences.setMockInitialValues({
        'bulk_label_batch_v1:${sha256.convert(utf8.encode('bulk-owner'))}':
            jsonEncode({
              'ownerId': 'bulk-owner',
              'place': place.toJson(),
              'publishAgreed': true,
              'jobs': [
                job.toJson(),
                BulkLabelJob(savedId: 'bulk-2', imagePath: photo.path).toJson(),
              ],
            }),
      });
      final auth = Auth();
      Widget app() => MultiProvider(
        providers: [
          Provider<AuthRepository>.value(value: auth),
          Provider<AuthState>.value(value: AuthState(user: auth.user)),
          Provider<SavedSakeNotifier>.value(value: Records([sake])),
          Provider<SavedSakeState>.value(
            value: SavedSakeState(savedSakeList: [sake]),
          ),
          Provider<FavoriteNotifier>.value(value: Favorites()),
          Provider<FavoriteState>.value(value: const FavoriteState()),
          Provider<SakeScanRepository>.value(value: Scans()),
          Provider<SakeMenuRecognitionRepository>.value(value: Menus()),
          Provider<PlaceMapRepository>.value(value: Places()),
        ],
        child: const MaterialApp(
          locale: Locale('ja'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: BulkLabelPage(),
        ),
      );
      await t.pumpWidget(app());
      await t.pumpAndSettle();
      expect(find.byType(BulkLabelRequirements), findsOneWidget);
      expect(find.byType(MenuHistorySakeTile), findsNothing);
      await t.tap(find.text('前回の未完了を開く'));
      await t.pumpAndSettle();
      expect(find.text('共通の飲んだ場所'), findsOneWidget);
      expect(find.text('1 / 2件 投稿・場所登録済み'), findsOneWidget);
      expect(find.byType(MenuHistorySakeTile), findsOneWidget);
      expect(find.byType(BulkLabelRequirements), findsNothing);
      expect(t.takeException(), isNull);
      auth.user = TestUser('different-owner');
      await t.pumpWidget(app());
      await t.pumpAndSettle();
      expect(find.text('共通の飲んだ場所'), findsNothing);
      expect(find.text('アカウントが変わりました。画面を開き直してください。'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
