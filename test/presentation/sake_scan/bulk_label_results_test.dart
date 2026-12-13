import 'dart:convert';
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
  testWidgets('an incomplete previous batch never replaces the fresh form', (
    t,
  ) async {
    final key =
        'bulk_label_batch_v1:${sha256.convert(utf8.encode('bulk-owner'))}';
    SharedPreferences.setMockInitialValues({
      key: jsonEncode({
        'ownerId': 'bulk-owner',
        'publishAgreed': true,
        'place': const DrinkingPlace(
          providerPlaceId: 'old',
          displayName: '以前の店',
        ).toJson(),
        'jobs': [
          BulkLabelJob(savedId: 'old-waiting', imagePath: '/old.jpg').toJson(),
        ],
      }),
    });
    final auth = Auth();
    Widget app() => MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: auth),
        Provider<AuthState>.value(value: AuthState(user: auth.user)),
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
    expect(find.textContaining('未完了'), findsNothing);
    expect(find.text('以前の店'), findsNothing);
    expect((await SharedPreferences.getInstance()).containsKey(key), isFalse);
    expect(t.takeException(), isNull);
    auth.user = TestUser('different-owner');
    await t.pumpWidget(app());
    await t.pumpAndSettle();
    expect(find.byType(BulkLabelRequirements), findsNothing);
    expect(find.text('アカウントが変わりました。画面を開き直してください。'), findsOneWidget);
  });
}
