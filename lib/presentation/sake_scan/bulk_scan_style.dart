import 'package:flutter/material.dart';

abstract final class BulkScanStyle {
  static const ink = Color(0xFF202020);
  static const muted = Color(0xFF777777);
  static const line = Color(0xFFE6E6E6);
  static const canvas = Color(0xFFF8F8F8);

  static ButtonStyle get primary => FilledButton.styleFrom(
    backgroundColor: ink,
    foregroundColor: Colors.white,
    minimumSize: const Size.fromHeight(48),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );
  static ButtonStyle get secondary => OutlinedButton.styleFrom(
    foregroundColor: ink,
    backgroundColor: Colors.white,
    side: const BorderSide(color: line),
    minimumSize: const Size.fromHeight(52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );
}
