import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mola_gemini_flutter_template/common/localization/sake_detail_localizations.dart';
import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:mola_gemini_flutter_template/presentation/common/widgets/sake_taste_widgets.dart';

void main() {
  test(
    'all added English detail resources are free of Japanese script and preserve placeholders',
    () {
      final ja =
          jsonDecode(File('lib/l10n/app_ja.arb').readAsStringSync())
              as Map<String, dynamic>;
      final en =
          jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
              as Map<String, dynamic>;
      for (final key in ja.keys.where((key) => key.startsWith('sakeDetail'))) {
        expect(en[key], isA<String>(), reason: key);
        expect(
          RegExp(r'[\u3040-\u30ff\u3400-\u9fff]').hasMatch(en[key] as String),
          isFalse,
          reason: key,
        );
        expect(
          RegExp(
            r'\{\w+\}',
          ).allMatches(en[key] as String).map((m) => m[0]).toSet(),
          RegExp(
            r'\{\w+\}',
          ).allMatches(ja[key] as String).map((m) => m[0]).toSet(),
          reason: key,
        );
      }
    },
  );
  for (final language in ['en', 'ja']) {
    testWidgets(
      'taste labels and legends follow $language without changing values',
      (tester) async {
        const axes = [
          SakeTasteAxis('フルーティ', .7),
          SakeTasteAxis('甘み', .4),
          SakeTasteAxis('酸味', .6),
          SakeTasteAxis('コク', .8),
          SakeTasteAxis('キレ', .5),
          SakeTasteAxis('辛さ', .3),
        ];
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (context) => Column(
                  children: [
                    Text(context.sakeText('原料米')),
                    Text(context.sakeText('AI推定')),
                    const SakeTasteChartLegend(),
                    const SakeTasteRadarChart(axes: axes),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(language == 'en' ? 'Rice variety' : '原料米'),
          findsOneWidget,
        );
        expect(
          find.text(language == 'en' ? 'AI estimate' : 'AI推定'),
          findsOneWidget,
        );
        expect(
          find.text(
            language == 'en' ? 'Orange / purple: this sake' : '橙・紫：このお酒',
          ),
          findsOneWidget,
        );
        expect(axes.first.value, .7);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
