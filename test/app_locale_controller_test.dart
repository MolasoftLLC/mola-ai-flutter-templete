import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mola_gemini_flutter_template/common/localization/app_locale_controller.dart';
import 'package:mola_gemini_flutter_template/common/localization/app_locale_resolver.dart';
import 'package:mola_gemini_flutter_template/infrastructure/local_database/shared_key.dart';

void main() {
  test('locale-triggered requests see the newly persisted language', () async {
    SharedPreferences.setMockInitialValues({appLanguageKey: 'japanese'});
    final prefs = await SharedPreferences.getInstance();
    final controller = AppLocaleController();
    await controller.load();
    final notifiedLanguages = <String?>[];
    controller.addListener(
      () => notifiedLanguages.add(prefs.getString(appLanguageKey)),
    );
    await controller.setLanguage(AppLanguage.english);
    expect(notifiedLanguages, ['english']);
    expect(await resolveAppLocaleLanguageCode(), 'en');
    await controller.setLanguage(AppLanguage.japanese);
    expect(notifiedLanguages, ['english', 'japanese']);
    expect(await resolveAppLocaleLanguageCode(), 'ja');
    controller.dispose();
  });
  test('rapid changes do not notify an outdated locale', () async {
    SharedPreferences.setMockInitialValues({appLanguageKey: 'japanese'});
    final controller = AppLocaleController();
    await controller.load();
    final observed = <AppLanguage>[];
    controller.addListener(() => observed.add(controller.language));
    await Future.wait([
      controller.setLanguage(AppLanguage.english),
      controller.setLanguage(AppLanguage.japanese),
    ]);
    expect(controller.language, AppLanguage.japanese);
    expect(await resolveAppLocaleLanguageCode(), 'ja');
    expect(observed.every((v) => v == AppLanguage.japanese), isTrue);
    controller.dispose();
  });
}
