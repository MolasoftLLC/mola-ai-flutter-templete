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
    'romanized names remain display-only and survive unchanged refreshes',
    () {
      final source = {...canonical, 'brewery': 'テスト酒造'};
      final english = SakeOverview.fromJson({
        'locale': 'en',
        'sake': source,
        'localizedSake': {
          'name': 'Test Sake Junmai Ginjo',
          'brewery': 'Test Shuzo',
        },
      });
      final refreshed = SakeOverview.fromJson({
        'locale': 'en',
        'sake': source,
      }).retainEnglishDisplayFrom(english, 'en');
      expect(refreshed.displaySake.name, 'Test Sake Junmai Ginjo');
      expect(refreshed.displaySake.brewery, 'Test Shuzo');
      expect(refreshed.sake.name, canonical['name']);
      expect(refreshed.sake.brewery, 'テスト酒造');
      final changed = SakeOverview.fromJson({
        'locale': 'en',
        'sake': {...source, 'name': '別の商品'},
      }).retainEnglishDisplayFrom(english, 'en');
      expect(changed.displaySake.name, '別の商品');
      final ja = SakeOverview.fromJson({
        'locale': 'ja',
        'sake': source,
      }).retainEnglishDisplayFrom(english, 'ja');
      expect(ja.displaySake.name, canonical['name']);
    },
  );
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
  test(
    'English survives a cache miss while latest canonical data and profile still refresh',
    () {
      final old = SakeOverview.fromJson({
        'locale': 'en',
        'sake': {...canonical, 'riceVariety': '山田錦'},
        'localizedSake': {
          ...canonical,
          'description': 'English description',
          'riceVariety': 'Yamada Nishiki',
        },
      });
      final refreshed = SakeOverview.fromJson({
        'locale': 'en',
        'sake': {...canonical, 'riceVariety': '山田錦', 'alcoholPercentage': 16},
        'translation': {'status': 'pending'},
      }).retainEnglishDisplayFrom(old, 'en');
      expect(refreshed.displaySake.description, 'English description');
      expect(refreshed.displayMaster.riceVariety, 'Yamada Nishiki');
      expect(refreshed.master.alcoholPercentage, 16);
      expect(refreshed.displayMaster.alcoholPercentage, 16);
      expect(refreshed.sake.description, '日本語の説明');
      expect(refreshed.translationPending, isTrue);
    },
  );
  test(
    'English from another product or changed source never leaks into the result',
    () {
      final old = SakeOverview.fromJson({
        'locale': 'en',
        'sake': canonical,
        'localizedSake': {'description': 'Old English description'},
      });
      final changed = SakeOverview.fromJson({
        'locale': 'en',
        'sake': {...canonical, 'description': '変更された説明'},
      });
      expect(changed.retainEnglishDisplayFrom(old, 'en').localizedSake, isNull);
      final other = SakeOverview.fromJson({
        'locale': 'en',
        'sake': {...canonical, 'sakeId': 52},
      });
      expect(other.retainEnglishDisplayFrom(old, 'en').localizedSake, isNull);
      final japanese = SakeOverview.fromJson({
        'locale': 'ja',
        'sake': canonical,
      });
      expect(
        japanese.retainEnglishDisplayFrom(old, 'ja').displaySake.description,
        '日本語の説明',
      );
    },
  );
  test(
    'fresh English replaces older English without changing the stored source',
    () {
      final old = SakeOverview.fromJson({
        'locale': 'en',
        'sake': canonical,
        'localizedSake': {'description': 'Old English description'},
      });
      final fresh = SakeOverview.fromJson({
        'locale': 'en',
        'sake': canonical,
        'localizedSake': {'description': 'New English description'},
      }).retainEnglishDisplayFrom(old, 'en');
      expect(fresh.displaySake.description, 'New English description');
      expect(fresh.sake.description, '日本語の説明');
    },
  );
  test(
    'keeping a prior description does not replace newly received English specs',
    () {
      final source = {...canonical, 'riceVariety': '山田錦'};
      final old = SakeOverview.fromJson({
        'locale': 'en',
        'sake': source,
        'localizedSake': {
          'description': 'Kept English description',
          'riceVariety': 'Old rice translation',
        },
      });
      final fresh = SakeOverview.fromJson({
        'locale': 'en',
        'sake': source,
        'localizedSake': {'riceVariety': 'Fresh rice translation'},
        'translation': {'status': 'pending'},
      }).retainEnglishDisplayFrom(old, 'en');
      expect(fresh.displaySake.description, 'Kept English description');
      expect(fresh.displayMaster.riceVariety, 'Fresh rice translation');
      expect(fresh.master.riceVariety, '山田錦');
    },
  );
}
