import 'package:flutter/material.dart';
import '../menu_search/widgets/menu_photo_style.dart';

abstract final class BulkScanStyle {
  static const ink = MenuPhotoStyle.ink;
  static const muted = Colors.white70;
  static const line = Color(0xFF294561);
  static const canvas = MenuPhotoStyle.blue;
  static const card = MenuPhotoStyle.deep;
  static const accent = MenuPhotoStyle.yellow;

  static ButtonStyle get primary => FilledButton.styleFrom(
    backgroundColor: accent,
    foregroundColor: ink,
    minimumSize: const Size.fromHeight(48),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  );
  static ButtonStyle get secondary => OutlinedButton.styleFrom(
    foregroundColor: ink,
    backgroundColor: MenuPhotoStyle.pale,
    side: const BorderSide(color: Color(0xFFD3DFEC)),
    minimumSize: const Size.fromHeight(52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  );
}
