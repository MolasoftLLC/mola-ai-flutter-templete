import '../../../common/localization/fixed_ui_localizations.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../sake_picks/picks_pages.dart';

/// Mounted only while an eligible account is viewing My Page.
class PicksInvitation extends StatefulWidget {
  const PicksInvitation({
    super.key,
    required this.ownerUid,
    required this.onRegister,
  });
  final String ownerUid;
  final VoidCallback onRegister;

  @override
  State<PicksInvitation> createState() => _PicksInvitationState();
}

class _PicksInvitationState extends State<PicksInvitation> {
  bool _checking = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == true && !_checking) {
      _checking = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _offer());
    }
  }

  Future<void> _offer() async {
    if (!mounted) return;
    final key = 'sake_picks_invitation_seen_v1_${widget.ownerUid}';
    final prefs = await SharedPreferences.getInstance();
    if (!mounted || prefs.getBool(key) == true) return;
    if (ModalRoute.of(context)?.isCurrent != true) {
      _checking = false;
      return;
    }
    final choice = showDialog<bool>(
      context: context,
      builder: (_) => const _InvitationDialog(),
    );
    await prefs.setBool(key, true);
    final register = await choice;
    if (mounted &&
        register == true &&
        ModalRoute.of(context)?.isCurrent == true) {
      widget.onRegister();
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _InvitationDialog extends StatelessWidget {
  const _InvitationDialog();

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: picksIndigo,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (Localizations.localeOf(context).languageCode == 'en')
            Text(
              context.uiText('私の推し7本'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            )
          else
            Image.asset(
              'assets/images/picks_invitation_heading.webp',
              semanticLabel: context.uiText('私の推し7本'),
              fit: BoxFit.contain,
              height: 88,
            ),
          const SizedBox(height: 8),
          Text(
            context.uiText('あなたの好きな日本酒top7をみんなに教えてあげよう！'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFFD44A),
                foregroundColor: picksIndigo,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.uiText('推しを登録する')),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(foregroundColor: Colors.white70),
            child: Text(context.uiText('閉じる')),
          ),
        ],
      ),
    ),
  );
}
