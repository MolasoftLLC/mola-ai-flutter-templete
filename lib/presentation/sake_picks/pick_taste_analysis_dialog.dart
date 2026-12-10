import '../../common/localization/fixed_ui_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/notifier/auth/auth_notifier.dart';
import '../../domain/repository/sake_picks_repository.dart';
import '../common/widgets/preference_radar_chart.dart';
import 'picks_pages.dart' show picksIndigo;

class PickTasteAnalysisDialog extends StatefulWidget {
  const PickTasteAnalysisDialog({
    super.key,
    required this.ownerUid,
    required this.analyze,
    required this.register,
  });
  final String ownerUid;
  final Future<PickTasteAnalysis> Function() analyze;
  final Future<void> Function(PickTasteAnalysis) register;
  @override
  State<PickTasteAnalysisDialog> createState() =>
      _PickTasteAnalysisDialogState();
}

class _PickTasteAnalysisDialogState extends State<PickTasteAnalysisDialog> {
  late final Future<PickTasteAnalysis> preview;
  bool saving = false;
  String? saveError;
  @override
  void initState() {
    super.initState();
    preview = widget.analyze();
  }

  Future<void> save(PickTasteAnalysis result) async {
    if (saving) return;
    setState(() {
      saving = true;
      saveError = null;
    });
    try {
      await widget.register(result);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted)
        setState(() {
          saving = false;
          saveError = e is PicksException
              ? e.message
              : '登録できませんでした。もう一度お試しください。';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final owner =
        context.select((AuthState s) => s.user?.uid) == widget.ownerUid;
    return FutureBuilder<PickTasteAnalysis>(
      future: preview,
      builder: (context, snap) {
        final result = owner ? snap.data : null;
        final error = snap.error;
        return PopScope(
          canPop: !saving,
          child: AlertDialog(
            scrollable: true,
            title: Text(
              context.uiText('推しから見たあなたの好み'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1D3567),
              ),
            ),
            content: SizedBox(
              width: 320,
              child: !owner
                  ? Text(context.uiText('ログイン状態が変わりました。'))
                  : result != null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: picksIndigo,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: SizedBox(
                            height: 204,
                            child: PreferenceRadarChart(
                              profile: result.profile,
                              maxSize: 228,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          result.preference,
                          style: const TextStyle(fontSize: 16, height: 1.55),
                        ),
                        if (saveError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              context.uiText(saveError!),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                      ],
                    )
                  : snap.hasError
                  ? Text(
                      error is PicksException
                          ? context.uiText(error.message)
                          : context.uiText('好みを解析できませんでした。時間をおいてお試しください。'),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 12),
                        Text(context.uiText('推しのお酒から好みを解析しています…')),
                      ],
                    ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(context),
                child: Text(context.uiText('閉じる')),
              ),
              if (result != null)
                FilledButton(
                  onPressed: saving ? null : () => save(result),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1D3567),
                  ),
                  child: Text(
                    saving ? context.uiText('登録中…') : context.uiText('好みに登録する'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
