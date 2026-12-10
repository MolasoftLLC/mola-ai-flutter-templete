import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:mola_gemini_flutter_template/presentation/common/help/home_feature_guide.dart';
import 'package:mola_gemini_flutter_template/presentation/common/help/my_page_feature_guide.dart';

void main() {
  for (final language in ['ja', 'en']) {
    for (final showMap in [true, false]) {
      testWidgets(
        'My Page tutorial includes all localized content: language=$language map=$showMap',
        (tester) async {
          SharedPreferences.setMockInitialValues({});
          final guide = MyPageFeatureGuide();
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) => Scaffold(
                  body: Column(
                    children: [
                      TextButton(
                        onPressed: () =>
                            guide.showIfNeeded(context, force: true),
                        child: const Text('Open guide'),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: guide.scrollController,
                          child: Column(
                            children: [
                              for (final key in [
                                guide.accountKey,
                                guide.savedKey,
                                guide.historyKey,
                                if (showMap) guide.myMapKey,
                                guide.favoritesKey,
                                guide.preferencesKey,
                              ])
                                SizedBox(key: key, height: 120, width: 300),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Open guide'));
          await tester.pumpAndSettle();
          void checkEnglish() {
            if (language != 'en') return;
            for (final text in tester.widgetList<Text>(
              find.descendant(
                of: find.byType(FeatureGuideOverlay),
                matching: find.byType(Text),
              ),
            )) {
              expect(
                RegExp(r'[ぁ-んァ-ヶ一-龠]').hasMatch(text.data ?? ''),
                isFalse,
                reason: text.data,
              );
            }
          }

          checkEnglish();
          expect(
            find.text(language == 'en' ? 'How to use My Page' : 'マイページの使い方'),
            findsOneWidget,
          );
          final count = showMap ? 6 : 5;
          for (var i = 0; i < count; i++) {
            await tester.tap(
              find.text(
                i == 0
                    ? (language == 'en' ? 'Take a tour' : '使い方を見る')
                    : (language == 'en' ? 'Next' : '次へ'),
              ),
            );
            await tester.pumpAndSettle();
            checkEnglish();
            if (i == 3)
              expect(
                find.text(
                  language == 'en'
                      ? (showMap ? 'Your map' : 'Favorite sake')
                      : (showMap ? 'あなたの地図' : 'お気に入りのお酒'),
                ),
                findsOneWidget,
              );
          }
          await tester.tap(
            find.text(language == 'en' ? 'Get started' : 'はじめる'),
          );
          await tester.pumpAndSettle();
          await tester.pumpWidget(const SizedBox());
          guide.dispose();
        },
      );
    }
  }
}
