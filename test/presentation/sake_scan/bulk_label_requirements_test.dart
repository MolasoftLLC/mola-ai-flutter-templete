import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:mola_gemini_flutter_template/presentation/menu_search/widgets/menu_photo_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_scan/bulk_label_page.dart';

void main() {
  for (final english in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'photos, common venue and publication agreement all required ${english ? 'en' : 'ja'} scale=$scale',
        (t) async {
          t.view.physicalSize = const Size(320, 844);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          var count = 0, calls = 0;
          DrinkingPlace? place;
          var agreed = false;
          await t.pumpWidget(
            MaterialApp(
              locale: Locale(english ? 'en' : 'ja'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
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
          await t.ensureVisible(find.byKey(const Key('bulk-pick-images')));
          await t.tap(find.byKey(const Key('bulk-pick-images')));
          await t.pumpAndSettle();
          expect(start().onPressed, isNull);
          await t.ensureVisible(find.byKey(const Key('bulk-common-place')));
          await t.tap(find.byKey(const Key('bulk-common-place')));
          await t.pumpAndSettle();
          expect(start().onPressed, isNull);
          await t.ensureVisible(
            find.byKey(const Key('bulk-publication-agreement')),
          );
          await t.tap(find.byKey(const Key('bulk-publication-agreement')));
          await t.pumpAndSettle();
          expect(start().onPressed, isNotNull);
          expect(
            start().style!.backgroundColor!.resolve({}),
            MenuPhotoStyle.yellow,
          );
          expect(
            start().style!.foregroundColor!.resolve({}),
            MenuPhotoStyle.ink,
          );
          await t.ensureVisible(find.byKey(const Key('bulk-start')));
          await t.tap(find.byKey(const Key('bulk-start')));
          expect(calls, 1);
          await t.ensureVisible(
            find.byKey(const Key('bulk-publication-agreement')),
          );
          await t.tap(find.byKey(const Key('bulk-publication-agreement')));
          await t.pumpAndSettle();
          expect(start().onPressed, isNull);
          for (final key in [
            'bulk-pick-images',
            'bulk-common-place',
            'bulk-start',
          ]) {
            final label = find
                .descendant(
                  of: find.byKey(Key(key)),
                  matching: find.byType(Text),
                )
                .last;
            expect(t.widget<Text>(label).maxLines, 1);
            expect(
              t.renderObject<RenderParagraph>(label).didExceedMaxLines,
              isFalse,
            );
          }
          expect(t.takeException(), isNull);
        },
      );
    }
  }
}
