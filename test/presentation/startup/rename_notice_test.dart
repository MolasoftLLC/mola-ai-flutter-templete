import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mola_gemini_flutter_template/presentation/startup/rename_notice.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const title = 'アプリ名変更のお知らせ！';
  const message =
      'SAKEPEDIAは、SAKE MIKKEに名前が変わりました。これまでの記録はそのまま使えます。これからもよろしくお願いします。';

  Future<void> launch(WidgetTester tester) async {
    await prepareRenameNotice();
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ja'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        key: UniqueKey(),
        home: const Scaffold(),
      ),
    );
    final context = tester.element(find.byType(Scaffold));
    if (!context.mounted) return;
    final result = showRenameNoticeIfNeeded(context, prefs);
    await tester.pumpAndSettle();
    if (find.text(title).evaluate().isEmpty) await result;
  }

  TestWidgetsFlutterBinding.ensureInitialized();
  const iconChannel = MethodChannel('sake_mikke/launcher_icon');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final iconCalls = <String>[];

  setUp(() {
    iconCalls.clear();
    messenger.setMockMethodCallHandler(iconChannel, (call) async {
      iconCalls.add(call.method);
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(iconChannel, null);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('$platform 旧版からの更新時のみ確定文面を表示し、OKで閉じる', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      try {
        SharedPreferences.setMockInitialValues({'onboarding_completed': true});
        await launch(tester);
        expect(find.text(title), findsOneWidget);
        expect(find.text(message), findsOneWidget);
        expect(find.byType(Image), findsNWidgets(2));
        final arrow = tester
            .getCenter(find.byIcon(Icons.arrow_forward_rounded))
            .dx;
        expect(tester.getCenter(find.text('SAKEPEDIA')).dx, lessThan(arrow));
        expect(
          tester.getCenter(find.text('SAKE MIKKE')).dx,
          greaterThan(arrow),
        );
        await tester.tapAt(const Offset(5, 5));
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget);
        expect(iconCalls, isEmpty);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(find.text(title), findsNothing);
        expect(iconCalls, ['useSakeMikke']);
        await launch(tester);
        expect(find.text(title), findsNothing);
        expect(iconCalls, ['useSakeMikke']);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }

  testWidgets('切り替え失敗時はアカウント設定からの再試行を案内する', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      messenger.setMockMethodCallHandler(iconChannel, (_) async {
        throw PlatformException(code: 'ICON_CHANGE_FAILED');
      });
      SharedPreferences.setMockInitialValues({'onboarding_completed': true});
      await launch(tester);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.textContaining('アカウント設定から再試行'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('新規は初期設定や分析の記録が作られた後も表示しない', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await launch(tester);
    expect(find.text(title), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('usage_installation_v1', 'new');
    await prefs.setBool('onboarding_completed', true);
    await launch(tester);
    expect(find.text(title), findsNothing);
  });

  testWidgets('古い保存酒データを維持し、案内中に終了しても再掲しない', (tester) async {
    SharedPreferences.setMockInitialValues({
      'savedSakeList': <String>['record'],
    });
    await launch(tester);
    expect(find.text(title), findsOneWidget);
    await launch(tester);
    expect(find.text(title), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('savedSakeList'), ['record']);
  });

  for (final marker in [
    'usage_installation_v1',
    'sakeList',
    'menuAnalysisHistory',
    'favorites',
    'recent_viewed_sakes_v1',
  ]) {
    testWidgets('旧版の利用履歴 $marker だけでも一度案内する', (tester) async {
      SharedPreferences.setMockInitialValues({marker: 'existing'});
      await launch(tester);
      expect(find.text(title), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await launch(tester);
      expect(find.text(title), findsNothing);
    });
  }

  testWidgets('案内は小さい画面と大きな文字でも操作できる', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    await launch(tester);
    expect(find.text(title), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text(title), findsNothing);
  });
}
