import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/auth/auth_notifier.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/my_page/my_page_notifier.dart';
import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:mola_gemini_flutter_template/presentation/my_page/account_settings_page.dart';

class _Auth extends Fake implements AuthNotifier {
  final pending = Completer<DeleteAccountResult>();
  String? password;
  @override
  Future<DeleteAccountResult> deleteAccount(
    String password, {
    Future<void> Function(String uid)? clearLocalAccount,
  }) {
    this.password = password;
    return pending.future;
  }
}

class _Page extends Fake implements MyPageNotifier {
  @override
  MyPageState get state => const MyPageState();
}

void main() {
  testWidgets(
    'unexpected deletion exception restores the button and shows localized retry error',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final auth = _Auth();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<AuthNotifier>.value(value: auth),
            Provider<AuthState>.value(value: const AuthState()),
            Provider<MyPageNotifier>.value(value: _Page()),
            Provider<MyPageState>.value(value: const MyPageState()),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AccountSettingsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Use the localized action rather than relying on placement in the page.
      final strings = AppLocalizations.of(
        tester.element(find.byType(AccountSettingsPage)),
      );
      final button = find.widgetWithText(
        OutlinedButton,
        strings.deleteAccountAction,
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, ' password ');
      await tester.tap(find.widgetWithText(TextButton, strings.deleteAction));
      await tester.pump();
      expect(auth.password, ' password ');
      expect(
        tester
            .widget<OutlinedButton>(find.byType(OutlinedButton).last)
            .onPressed,
        isNull,
      );
      auth.pending.completeError(StateError('unexpected network failure'));
      await tester.pumpAndSettle();
      expect(find.text(strings.errorAccountDeletion), findsOneWidget);
      expect(tester.widget<OutlinedButton>(button).onPressed, isNotNull);
      expect(tester.takeException(), isNull);
    },
  );
}
