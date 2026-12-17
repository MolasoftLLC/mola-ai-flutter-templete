import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/menu_sake_resolution.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:mola_gemini_flutter_template/presentation/menu_search/widgets/sake_result_tile.dart';

void main() {
  test('discovery eligibility is explicit and defaults to false', () {
    expect(
      MenuSakeResolution.fromJson({
        'inputName': '酒',
        'status': 'unresolved',
      }).canDiscover,
      false,
    );
    expect(
      MenuSakeResolution.fromJson({
        'inputName': '酒',
        'status': 'unresolved',
        'canDiscover': true,
      }).canDiscover,
      true,
    );
  });
  testWidgets('未確定行のカメラ操作は解析中も後も使える', (tester) async {
    var scans = 0;
    Widget app(bool loading) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('ja'),
      home: Scaffold(
        body: SakeResultTile(
          dark: true,
          sake: const Sake(name: '秋鹿', type: '純米 しぼりたて 無濾過生'),
          detailedSake: null,
          hasDetails: false,
          isItemLoading: loading,
          hasFailed: !loading,
          isFavorited: false,
          isSaved: false,
          matchPercent: null,
          isUnverified: false,
          candidates: const [],
          onCandidateSelected: (_) {},
          onOpenDetails: null,
          onScanLabel: () => scans++,
          onSearchByName: () {},
          onToggleFavorite: () async {},
          onSave: () async => false,
          buildInfoRow: (_, value, _) => Text(value),
          buildTypesRow: (types) => Text(types.join(',')),
        ),
      ),
    );
    await tester.pumpWidget(app(true));
    await tester.tap(find.text('ラベルを撮影して確認'));
    expect(scans, 1);
    await tester.pumpWidget(app(false));
    await tester.tap(find.text('ラベルを撮影して確認'));
    expect(scans, 2);
    expect(find.byIcon(Icons.error_outline).hitTestable(), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'researched product and master both offer details without discovery jargon',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var discovered = 0;

      var opened = 0;
      Widget app({bool master = false, bool discover = true}) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ja'),
        home: Scaffold(
          body: SingleChildScrollView(
            child: SakeResultTile(
              sake: const Sake(name: '川中島', type: '特純'),
              detailedSake: Sake(name: '川中島 特別純米', sakeId: master ? 12 : null),
              hasDetails: true,
              isItemLoading: false,
              hasFailed: false,
              isFavorited: false,
              isSaved: false,
              matchPercent: null,
              isUnverified: !master,
              candidates: const [],
              dark: true,
              onCandidateSelected: (_) {},
              onOpenDetails: master ? () => opened++ : null,
              onDiscover: discover ? () => discovered++ : null,
              onScanLabel: () {},
              onToggleFavorite: () async {},
              onSave: () async => false,
              buildInfoRow: (_, value, _) => Text(value),
              buildTypesRow: (types) => Text(types.join(',')),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('詳細を見る'), findsOneWidget);
      expect(find.text('新発見のお酒を確認'), findsNothing);
      expect(find.text('AIが追加候補を見つけました'), findsNothing);
      await tester.tap(find.text('詳細を見る'));
      expect(discovered, 1);
      await tester.pumpWidget(app(master: true));
      await tester.pumpAndSettle();
      expect(find.text('詳細を見る'), findsOneWidget);
      expect(find.text('新発見のお酒を確認'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
