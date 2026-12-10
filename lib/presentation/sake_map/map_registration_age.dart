import 'package:flutter/material.dart';
import '../../common/localization/localization_extensions.dart';

enum MapRegistrationAge {
  week,
  fortnight,
  month,
  older;

  static MapRegistrationAge from(DateTime registeredAt, DateTime now) {
    final age = now.toUtc().difference(registeredAt.toUtc());
    if (age <= const Duration(days: 7)) return week;
    if (age <= const Duration(days: 14)) return fortnight;
    if (age <= const Duration(days: 30)) return month;
    return older;
  }

  String label(BuildContext context) => switch (this) {
    week => context.l10n.mapAddedWithinWeek,
    fortnight => context.l10n.mapAddedWithinFortnight,
    month => context.l10n.mapAddedWithinMonth,
    older => context.l10n.mapAddedOverMonthAgo,
  };
}

class MapStockDisclaimer extends StatelessWidget {
  const MapStockDisclaimer({super.key});

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.mapStockDisclaimer,
    style: const TextStyle(color: Color(0xFF647184), fontSize: 11, height: 1.5),
  );
}
