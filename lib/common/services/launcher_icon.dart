import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LauncherIcon {
  static const _channel = MethodChannel('sake_mikke/launcher_icon');

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  /// Returns the platform's icon state when icon switching is available.
  static Future<bool?> isUsingSakeMikke() async {
    if (!supported) return null;
    try {
      return await _channel.invokeMethod<bool>('isUsingSakeMikke');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  static Future<bool> useSakeMikke(BuildContext context) async {
    if (!supported) return false;
    try {
      await _channel.invokeMethod<void>('useSakeMikke');
      return true;
    } on PlatformException {
      if (context.mounted) _showFailure(context);
    } on MissingPluginException {
      if (context.mounted) _showFailure(context);
    }
    return false;
  }

  static void _showFailure(BuildContext context) {
    final japanese = Localizations.localeOf(context).languageCode == 'ja';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          japanese
              ? 'アプリアイコンを変更できませんでした。アカウント設定から再試行できます。'
              : 'Could not change the app icon. You can try again in Account Settings.',
        ),
      ),
    );
  }
}
