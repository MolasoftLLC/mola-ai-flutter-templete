import 'package:flutter/material.dart';

import '../../infrastructure/local_database/shared_preference.dart';
import '../../infrastructure/local_database/shared_key.dart';

enum AppLanguage { system, japanese, english }

class AppLocaleController extends ChangeNotifier {
  AppLanguage _language = AppLanguage.system;

  AppLanguage get language => _language;

  Locale? get locale => switch (_language) {
    AppLanguage.system => null,
    AppLanguage.japanese => const Locale('ja'),
    AppLanguage.english => const Locale('en'),
  };

  Future<void> load() async {
    final savedValue = await SharedPreference.staticGetString(
      key: appLanguageKey,
      defaultValue: AppLanguage.system.name,
    );
    _language = AppLanguage.values.firstWhere(
      (language) => language.name == savedValue,
      orElse: () => AppLanguage.system,
    );
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (_language == language) {
      return;
    }
    final previous = _language;
    _language = language;
    try {
      // Requests resolve their language from persisted preferences. Persist first
      // so a locale-triggered refetch cannot still request the previous language.
      await SharedPreference.staticSetString(
        key: appLanguageKey,
        value: language.name,
      );
    } catch (_) {
      if (_language == language) _language = previous;
      rethrow;
    }
    if (_language == language) notifyListeners();
  }
}
