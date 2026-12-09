import 'package:flutter_test/flutter_test.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/sake_label_scan.dart';

void main() {
  final canonical = <String, dynamic>{
    'sakeId': 51,
    'name': '日本酒 純米吟醸',
    'description': '日本語の説明',
    'polishingRatio': 55,
    'alcoholPercentage': 15,
    'tasteProfile': {
      'fruity': .4,
      'sweetness': .3,
      'acidity': .6,
      'umami': .7,
      'kire': .8,
      'dryness': .6,
    },
  };
  test(
    'English display data never replaces canonical fields used to save a record',
    () {
      final overview = SakeOverview.fromJson({
        'locale': 'en',
        'sake': canonical,
        'localizedSake': {
          ...canonical,
          'description': 'English description',
          'riceVariety': 'Yamada Nishiki',
        },
        'translation': {'status': 'ready'},
      });
      expect(overview.sake.description, '日本語の説明');
      expect(overview.displaySake.description, 'English description');
      expect(overview.displaySake.sakeId, overview.sake.sakeId);
      expect(
        overview.displayMaster.polishingRatio,
        overview.master.polishingRatio,
      );
      expect(
        overview.displayMaster.tasteProfile?.kire,
        overview.master.tasteProfile?.kire,
      );
    },
  );
  test(
    'legacy English analysis text wins for display while Japanese master wins for persistence',
    () {
      final overview = SakeOverview.fromJson({
        'locale': 'en',
        'sake': canonical,
        'analysis': {'description': 'A clean, dry sake.', 'polishingRatio': 20},
      });
      expect(overview.sake.description, '日本語の説明');
      expect(overview.displaySake.description, 'A clean, dry sake.');
      expect(overview.displayMaster.polishingRatio, 55);
    },
  );
  test(
    'Japanese and untranslated English results do not claim a localized payload',
    () {
      for (final locale in ['ja', 'en']) {
        final overview = SakeOverview.fromJson({
          'locale': locale,
          'sake': canonical,
          'analysis': {'description': '日本語の解析文'},
          'translation': {'status': 'pending'},
        });
        expect(overview.localizedSake, isNull);
        expect(overview.translationPending, isTrue);
        expect(overview.sake.description, '日本語の説明');
      }
    },
  );
}
