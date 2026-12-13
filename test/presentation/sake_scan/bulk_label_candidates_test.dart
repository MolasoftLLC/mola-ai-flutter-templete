import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/sake_label_scan.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_scan/bulk_label_candidates.dart';

void main() {
  for (final english in [false, true]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets(
        'candidate action below bottle is readable and tappable $english/$scale',
        (t) async {
          t.view.physicalSize = const Size(320, 700);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          SakeScanCandidate? selected;
          const c = SakeScanCandidate(
            sakeId: 1,
            name: 'KOHRYU GENERAL1000 長い商品名',
            type: '大吟醸',
          );
          await t.pumpWidget(
            MaterialApp(
              locale: Locale(english ? 'en' : 'ja'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: MediaQuery(
                data: MediaQueryData(
                  size: const Size(320, 700),
                  textScaler: TextScaler.linear(scale),
                ),
                child: Scaffold(
                  body: BulkLabelCandidates(
                    candidates: const [c],
                    enabled: true,
                    onSelected: (value) => selected = value,
                  ),
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          final button = find.byKey(const ValueKey('bulk-candidate-0'));
          final name = find.text(c.name);
          expect(
            t.getTopLeft(button).dy,
            greaterThan(t.getBottomLeft(name).dy),
          );
          final label = find.text(english ? 'Select and post' : '選択して投稿');
          final paragraph = t.renderObject<RenderParagraph>(label);
          expect(paragraph.didExceedMaxLines, isFalse);
          expect(t.takeException(), isNull);
          await t.tap(button);
          expect(selected, same(c));
        },
      );
    }
  }
}
