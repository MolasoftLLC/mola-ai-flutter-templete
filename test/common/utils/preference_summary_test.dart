import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mola_gemini_flutter_template/common/utils/preference_summary.dart';

void main() {
  test(
    'generated English prose respects 200 characters at sentence or word boundary',
    () {
      const sentence =
          'You enjoy fruity sake with refreshing acidity, gentle sweetness, and a rich, clean finish. ';
      final result = limitGeneratedPreference(List.filled(4, sentence).join());
      expect(result.characters.length, lessThanOrEqualTo(200));
      expect(result, endsWith('.'));
      expect(result, contains('fruity sake'));
      expect(limitGeneratedPreference('x' * 200), 'x' * 200);
    },
  );
  test(
    'Japanese, emoji and older long AI responses fit without cutting graphemes',
    () {
      for (final value in [
        'あ' * 250,
        '👨‍👩‍👧‍👦' * 210,
        'You enjoy bright seasonal unfiltered and unpasteurized sake with a rich texture. ' *
            5,
      ]) {
        expect(
          limitGeneratedPreference(value).characters.length,
          lessThanOrEqualTo(200),
        );
      }
      expect(
        limitGeneratedPreference('  A short summary.  '),
        'A short summary.',
      );
    },
  );
}
