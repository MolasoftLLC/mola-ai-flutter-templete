import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

Future<void> _pumpSettings(
  WidgetTester tester,
  _Auth auth, {
  Locale locale = const Locale('en'),
  bool pushSettings = false,
}) async {
  tester.view.physicalSize = const Size(1000, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AuthNotifier>.value(value: auth),
        Provider<AuthState>.value(value: const AuthState()),
        Provider<MyPageNotifier>.value(value: _Page()),
        Provider<MyPageState>.value(value: const MyPageState()),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: pushSettings
            ? const Scaffold(body: Text('My page'))
            : const AccountSettingsPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final alreadyUsingSakeMikke in [false, true]) {
    testWidgets(
      'shows the app icon card above email only for the original icon '
      '(already using SAKE MIKKE: $alreadyUsingSakeMikke)',
      (tester) async {
        const channel = MethodChannel('sake_mikke/launcher_icon');
        final messenger = tester.binding.defaultBinaryMessenger;
        final calls = <String>[];
        messenger.setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          if (call.method == 'isUsingSakeMikke') return alreadyUsingSakeMikke;
          return null;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

        await _pumpSettings(tester, _Auth(), locale: const Locale('ja'));
        final card = find.widgetWithText(ListTile, 'アプリアイコン');
        expect(calls, ['isUsingSakeMikke']);
        if (alreadyUsingSakeMikke) {
          expect(card, findsNothing);
          return;
        }

        final strings = AppLocalizations.of(
          tester.element(find.byType(AccountSettingsPage)),
        );
        expect(
          tester.getBottomLeft(card).dy,
          lessThan(tester.getTopLeft(find.text(strings.emailAddress)).dy),
        );
        await tester.tap(card);
        await tester.pumpAndSettle();
        expect(calls, ['isUsingSakeMikke', 'useSakeMikke']);
        expect(card, findsNothing);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );
  }

  testWidgets(
    'unexpected deletion exception restores the button and shows localized retry error',
    (tester) async {
      final auth = _Auth();
      await _pumpSettings(tester, auth);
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

  for (final accepted in [false, true]) {
    testWidgets(
      'shows the withdrawal result after acknowledgement (accepted: $accepted)',
      (tester) async {
        final auth = _Auth();
        await _pumpSettings(
          tester,
          auth,
          locale: const Locale('ja'),
          pushSettings: true,
        );
        final navigator = Navigator.of(tester.element(find.text('My page')));
        final routeResult = navigator.push<AccountSettingsResult>(
          MaterialPageRoute(builder: (_) => const AccountSettingsPage()),
        );
        await tester.pumpAndSettle();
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
        await tester.enterText(find.byType(TextField).last, 'password');
        await tester.tap(find.widgetWithText(TextButton, strings.deleteAction));
        await tester.pump();
        expect(find.text(strings.accountDeleted), findsNothing);

        auth.pending.complete(
          accepted
              ? DeleteAccountResult.accepted()
              : DeleteAccountResult.success(strings.accountDeleted),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(
            accepted ? strings.withdrawalAccepted : strings.accountDeleted,
          ),
          findsOneWidget,
        );
        if (accepted) {
          expect(find.text(strings.accountDeleted), findsNothing);
          expect(
            find.textContaining(strings.withdrawalAcceptedNotice),
            findsOneWidget,
          );
        }
        expect(find.textContaining('アンインストールすると'), findsOneWidget);
        expect(find.textContaining('ログインせずに集めた酒印'), findsOneWidget);
        expect(find.textContaining('「写真」や「ギャラリー」'), findsOneWidget);
        expect(find.byType(AccountSettingsPage), findsOneWidget);

        await tester.tap(find.widgetWithText(FilledButton, strings.close));
        await tester.pumpAndSettle();
        expect(await routeResult, AccountSettingsResult.accountDeleted);
        expect(find.text('My page'), findsOneWidget);
      },
    );
  }
}
