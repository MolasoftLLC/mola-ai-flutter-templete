import 'package:flutter/material.dart';
import 'package:mola_gemini_flutter_template/common/logger.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/menu_analysis_history.dart';
import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_map/map_registration_age.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_map/venue_menu_carousel.dart';

Widget app(Locale locale, Widget child) => MaterialApp(
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: child),
);

void main() {
  setUpAll(loggerConfigure);
  test(
    'registration age respects exact 7, 14 and 30-day boundaries and time zones',
    () {
      final now = DateTime.utc(2026, 12, 10, 10);
      final cases = <Duration, MapRegistrationAge>{
        const Duration(days: -1): MapRegistrationAge.week,
        Duration.zero: MapRegistrationAge.week,
        const Duration(days: 7): MapRegistrationAge.week,
        const Duration(days: 7, seconds: 1): MapRegistrationAge.fortnight,
        const Duration(days: 14): MapRegistrationAge.fortnight,
        const Duration(days: 14, seconds: 1): MapRegistrationAge.month,
        const Duration(days: 30): MapRegistrationAge.month,
        const Duration(days: 30, seconds: 1): MapRegistrationAge.older,
      };
      for (final entry in cases.entries) {
        expect(
          MapRegistrationAge.from(now.subtract(entry.key), now),
          entry.value,
        );
      }
      expect(
        MapRegistrationAge.from(
          DateTime.parse('2026-12-03T19:00:00+09:00'),
          now,
        ),
        MapRegistrationAge.week,
      );
    },
  );

  for (final english in [false, true]) {
    testWidgets(
      'map menu registration age and stock notice ${english ? 'en' : 'ja'}',
      (t) async {
        final now = DateTime.now();
        await t.pumpWidget(
          app(
            Locale(english ? 'en' : 'ja'),
            Column(
              children: [
                VenueMenuCarousel(
                  menus: [
                    for (final days in [1, 10, 20, 40])
                      MenuAnalysisHistoryItem(
                        id: 'menu-$days',
                        date: now.subtract(Duration(days: days)),
                        sakes: [],
                        base64Image:
                            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVQIHWP4z8DwHwAFgAI/ScLbtAAAAABJRU5ErkJggg==',
                      ),
                  ],
                ),
                const MapStockDisclaimer(),
              ],
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(
          find.text(english ? 'Added within 1 week' : '登録から1週間以内'),
          findsOneWidget,
        );
        expect(
          find.text(english ? 'Added within 2 weeks' : '登録から2週間以内'),
          findsOneWidget,
        );
        expect(
          find.text(
            english
                ? 'Listings do not guarantee current stock.'
                : '登録情報は、現在の在庫を保証するものではありません。',
          ),
          findsOneWidget,
        );
        await t.drag(find.byType(ListView), const Offset(-600, 0));
        await t.pumpAndSettle();
        expect(
          find.text(english ? 'Added within 1 month' : '登録から1か月以内'),
          findsOneWidget,
        );
        expect(
          find.text(english ? 'Added over 1 month ago' : '登録から1か月以上前'),
          findsOneWidget,
        );
        for (final widget in t.widgetList<Text>(find.byType(Text))) {
          expect(
            RegExp(r'\d{4}/\d{1,2}/\d{1,2}').hasMatch(widget.data ?? ''),
            isFalse,
          );
        }
        expect(t.takeException(), isNull);
      },
    );
  }
}
