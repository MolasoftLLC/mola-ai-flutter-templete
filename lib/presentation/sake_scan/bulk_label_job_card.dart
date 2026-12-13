import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/services/bulk_label_analysis.dart';
import 'bulk_scan_style.dart';

String _t(BuildContext c, String ja, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : ja;

/// A compact result row. Paused work always has its action on the same row.
class BulkLabelJobCard extends StatelessWidget {
  const BulkLabelJobCard({
    super.key,
    required this.job,
    required this.index,
    required this.status,
    required this.running,
    required this.hasQueuedSelection,
    required this.onResume,
    required this.onRetry,
    required this.onSkip,
    required this.onOpenDetails,
    this.onReplacePhoto,
    this.candidateChoices,
  });
  final BulkLabelJob job;
  final int index;
  final String status;
  final bool running, hasQueuedSelection;
  final VoidCallback onResume, onRetry, onSkip, onOpenDetails;
  final VoidCallback? onReplacePhoto;
  final Widget? candidateChoices;
  @override
  Widget build(BuildContext context) {
    final finished = job.phase == BulkLabelPhase.done;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: BulkScanStyle.card,
        border: Border.all(color: BulkScanStyle.line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Material(
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(job.imagePath),
                  cacheWidth: 144,
                  width: 44,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.photo_outlined,
                    color: BulkScanStyle.muted,
                  ),
                ),
              ),
              title: Text(
                finished ? (job.sake?.name ?? status) : '${index + 1}. $status',
                maxLines: finished ? 2 : 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: finished
                  ? Text(
                      status,
                      style: const TextStyle(
                        color: BulkScanStyle.muted,
                        fontSize: 12,
                      ),
                    )
                  : null,
              trailing: finished
                  ? const Icon(Icons.chevron_right, color: BulkScanStyle.muted)
                  : null,
              onTap: finished && job.sake != null ? onOpenDetails : null,
            ),
            if (candidateChoices != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: candidateChoices,
              ),
            if (!running && job.phase == BulkLabelPhase.queued)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: FilledButton(
                  key: ValueKey('bulk-resume-${job.savedId}'),
                  style: BulkScanStyle.primary,
                  onPressed: onResume,
                  child: _CardLabel(
                    _t(
                      context,
                      hasQueuedSelection ? '投稿する' : '解析する',
                      hasQueuedSelection ? 'Post' : 'Analyze',
                    ),
                  ),
                ),
              ),
            if (!running && job.phase == BulkLabelPhase.failed)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: FilledButton.icon(
                  style: BulkScanStyle.primary,
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: _CardLabel(_t(context, '再試行', 'Retry')),
                ),
              ),
            if (onReplacePhoto != null)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: onReplacePhoto,
                child: Text(_t(context, '写真を変更', 'Change photo')),
              ),
            if (!running &&
                [
                  BulkLabelPhase.failed,
                  BulkLabelPhase.needsSelection,
                ].contains(job.phase))
              TextButton(
                onPressed: onSkip,
                child: Text(
                  _t(context, 'スキップ', 'Skip'),
                  style: const TextStyle(color: BulkScanStyle.muted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CardLabel extends StatelessWidget {
  const _CardLabel(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(label, maxLines: 1, softWrap: false),
  );
}
