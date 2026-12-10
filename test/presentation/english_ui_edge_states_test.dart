import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mola_gemini_flutter_template/domain/repository/saved_sake_sync_repository.dart';
import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:mola_gemini_flutter_template/presentation/my_page/widgets/blocked_users_dialog.dart';
import 'package:mola_gemini_flutter_template/presentation/favorite_search/favorite_search_page.dart';

class BlockedUsersFake implements SavedSakeSyncRepository {
  bool fail = true;
  @override
  Future<List<Map<String, dynamic>>> blockedUsers() async {
    if (fail) throw Exception('offline');
    return [];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget localized(Locale locale, Widget child) => MaterialApp(
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: child),
);

void main() {
  for (final locale in [const Locale('en'), const Locale('ja')]) {
    final english = locale.languageCode == 'en';
    testWidgets('${locale.languageCode} blocked list error and retry', (
      t,
    ) async {
      final repository = BlockedUsersFake();
      await t.pumpWidget(
        Provider<SavedSakeSyncRepository>.value(
          value: repository,
          child: localized(locale, const BlockedUsersDialog()),
        ),
      );
      await t.pumpAndSettle();
      expect(
        find.text(english ? 'Could not load the list.' : '一覧を取得できませんでした。'),
        findsOneWidget,
      );
      repository.fail = false;
      await t.tap(find.text(english ? 'Retry' : '再試行'));
      await t.pumpAndSettle();
      expect(
        find.text(english ? "You haven't blocked anyone." : 'ブロックしたユーザーはいません。'),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    });
    testWidgets('${locale.languageCode} filter search action', (t) async {
      await t.pumpWidget(localized(locale, FavoriteSearchPage.wrapped()));
      await t.pumpAndSettle();
      expect(
        find.text(english ? 'Search with these filters' : 'この条件で検索'),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    });
  }
}
