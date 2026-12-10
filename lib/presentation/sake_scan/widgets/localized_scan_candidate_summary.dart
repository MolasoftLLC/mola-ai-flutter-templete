import '../../../common/localization/localization_extensions.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../common/localization/fixed_ui_localizations.dart';
import '../../../domain/eintities/sake_label_scan.dart';
import '../../../domain/repository/sake_scan_repository.dart';
import 'sake_scan_candidate_origin.dart';

/// Display-only English projection. Candidate identity/confirmation stay canonical.
class LocalizedScanCandidateSummary extends StatefulWidget {
  const LocalizedScanCandidateSummary({super.key, required this.candidate});
  final SakeScanCandidate candidate;
  @override
  State<LocalizedScanCandidateSummary> createState() => _SummaryState();
}

class _SummaryState extends State<LocalizedScanCandidateSummary> {
  SakeOverview? _overview;
  Timer? _timer;
  int _generation = 0, _attempts = 0;
  String? _locale;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context).languageCode;
    if (locale != _locale) {
      _locale = locale;
      _restart();
    }
  }

  @override
  void didUpdateWidget(covariant LocalizedScanCandidateSummary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.candidate.sakeId != widget.candidate.sakeId ||
        oldWidget.candidate.name != widget.candidate.name) {
      _restart();
    }
  }

  void _restart() {
    _timer?.cancel();
    _overview = null;
    _attempts = 0;
    final generation = ++_generation;
    if (_locale == 'en' && widget.candidate.isRegisteredProduct) {
      unawaited(_load(generation));
    }
  }

  Future<void> _load(int generation) async {
    if (!mounted || generation != _generation) {
      return;
    }
    _attempts++;
    try {
      final value = await context.read<SakeScanRepository>().fetchOverview(
        widget.candidate.sakeId,
      );
      if (!mounted || generation != _generation) {
        return;
      }
      setState(
        () => _overview = value.retainEnglishDisplayFrom(_overview, 'en'),
      );
      if (value.translationPending && _attempts < 30) {
        _timer = Timer(
          const Duration(seconds: 2),
          () => unawaited(_load(generation)),
        );
      }
    } catch (_) {
      /* Existing candidate stays selectable even without translation. */
    }
  }

  @override
  void dispose() {
    _generation++;
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final candidate = widget.candidate;
    final display = _locale == 'en' ? _overview?.localizedSake : null;
    final name = display?.name ?? candidate.displayProductName;
    final brewery = display?.brewery ?? candidate.brewery;
    final type = display?.type ?? candidate.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SakeScanCandidateOrigin(candidate: candidate),
        const SizedBox(height: 4),
        Text(
          name,
          style: const TextStyle(
            color: Color(0xFF1D3567),
            fontSize: 14,
            height: 1.28,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (brewery?.trim().isNotEmpty == true)
          Text(
            brewery!,
            style: const TextStyle(
              color: Color(0xFF4B5565),
              fontSize: 12,
              height: 1.25,
            ),
          ),
        if (type?.trim().isNotEmpty == true)
          Text(
            context.uiText(type!),
            style: const TextStyle(
              color: Color(0xFF697386),
              fontSize: 11,
              height: 1.25,
            ),
          ),
        // Preserve Japanese source evidence; it is deliberately labelled original.
        if (candidate.labelHint?.trim().isNotEmpty == true) ...[
          const SizedBox(height: 2),
          Text(
            '${context.uiText('照合元の商品名：')}${candidate.labelHint}',
            style: const TextStyle(
              color: Color(0xFF76521C),
              fontSize: 10.5,
              height: 1.25,
            ),
          ),
        ],
        if (candidate.officiallyVerified)
          Text(
            context.l10n.officiallyVerified,
            style: const TextStyle(
              color: Color(0xFF2E7D32),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}
