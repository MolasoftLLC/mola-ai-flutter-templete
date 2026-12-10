import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_scan/bulk_label_page.dart';

void main() {
  for (final english in [false, true]) {
    testWidgets(
      'photos, common venue and publication agreement all required ${english ? 'en' : 'ja'}',
      (t) async {
        var count = 0, calls = 0;
        DrinkingPlace? place;
        var agreed = false;
        await t.pumpWidget(
          MaterialApp(
            locale: Locale(english ? 'en' : 'ja'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: SingleChildScrollView(
                child: StatefulBuilder(
                  builder: (context, set) => Padding(
                    padding: const EdgeInsets.all(20),
                    child: BulkLabelRequirements(
                      imageCount: count,
                      place: place,
                      agreed: agreed,
                      busy: false,
                      onPick: () => set(() => count = 10),
                      onPlace: () => set(
                        () => place = const DrinkingPlace(
                          providerPlaceId: 'same',
                          displayName: '共通の店',
                        ),
                      ),
                      onAgree: (v) => set(() => agreed = v),
                      onStart: () => calls++,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        FilledButton start() =>
            t.widget<FilledButton>(find.byKey(const Key('bulk-start')));
        expect(start().onPressed, isNull);
        await t.tap(find.byKey(const Key('bulk-pick-images')));
        await t.pumpAndSettle();
        expect(start().onPressed, isNull);
        await t.tap(find.byKey(const Key('bulk-common-place')));
        await t.pumpAndSettle();
        expect(start().onPressed, isNull);
        await t.tap(find.byKey(const Key('bulk-publication-agreement')));
        await t.pumpAndSettle();
        expect(start().onPressed, isNotNull);
        await t.tap(find.byKey(const Key('bulk-start')));
        expect(calls, 1);
        await t.tap(find.byKey(const Key('bulk-publication-agreement')));
        await t.pumpAndSettle();
        expect(start().onPressed, isNull);
        expect(t.takeException(), isNull);
      },
    );
  }
}
