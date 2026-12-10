import 'package:flutter/material.dart';

/// In-app branding. The launcher icon and the rename notice use separate assets.
class SakeBrandLogo extends StatelessWidget {
  const SakeBrandLogo({super.key, this.size = 66});
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/sake_mikke_logo_white.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    semanticLabel: 'SAKE MIKKE',
  );
}
