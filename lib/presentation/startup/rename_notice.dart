import '../../common/localization/fixed_ui_localizations.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/constants/storage_keys.dart';
import '../../infrastructure/local_database/shared_key.dart';
import '../../common/services/launcher_icon.dart';

const _pendingKey = 'sake_mikke_rename_pending_v1';

/// 初回のみ、分析SDKなどが新規端末にデータを書き込む前に旧版の利用を判定する。
Future<void> prepareRenameNotice() async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.containsKey(_pendingKey)) return;
  final existing =
      prefs.getBool(StorageKeys.onboardingCompleted) == true ||
      const [
        'usage_installation_v1',
        SAVED_SAKE_LIST,
        FAVORITE_SAKE_LIST,
        MENU_ANALYSIS_HISTORY,
        'favorites',
        'recent_viewed_sakes_v1',
      ].any(prefs.containsKey);
  await prefs.setBool(_pendingKey, existing);
}

/// ホームの起動時案内と重ねず、表示後の強制終了でも再掲しない。
Future<void> showRenameNoticeIfNeeded(
  BuildContext context,
  SharedPreferences prefs,
) async {
  if (prefs.getBool(_pendingKey) != true) return;
  await WidgetsBinding.instance.endOfFrame;
  if (!context.mounted) return;
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: AlertDialog(
        scrollable: true,
        title: Text(
          context.uiText('アプリ名変更のお知らせ！'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),

        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: _RenameIcon(
                    'assets/images/rename_sakepedia.png',
                    'SAKEPEDIA',
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xff243e63),
                  ),
                ),
                Flexible(
                  child: _RenameIcon(
                    'assets/images/rename_sake_mikke.png',
                    'SAKE MIKKE',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              context.uiText(
                'SAKEPEDIAは、SAKE MIKKEに名前が変わりました。これまでの記録はそのまま使えます。これからもよろしくお願いします。',
              ),
              style: const TextStyle(height: 1.6),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('OK'),
          ),
        ],
      ),
    ),
  );
  final dismissed = navigator.push(route);
  await prefs.setBool(_pendingKey, false);
  if (await dismissed == true) {
    await route.completed;
    if (context.mounted) await LauncherIcon.useSakeMikke(context);
  }
}

class _RenameIcon extends StatelessWidget {
  const _RenameIcon(this.asset, this.name);
  final String asset;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(
            asset,
            width: 76,
            height: 76,
            excludeFromSemantics: true,
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            name,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
