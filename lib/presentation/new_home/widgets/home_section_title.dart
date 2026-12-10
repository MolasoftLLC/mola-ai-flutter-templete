import '../../../common/localization/fixed_ui_localizations.dart';
import 'package:flutter/material.dart';

class HomeSectionTitle extends StatelessWidget {
  const HomeSectionTitle({
    super.key,
    required this.title,
    this.onMoreTap,
    this.actionLabel = 'もっとみる',
    this.actionAsButton = false,
    this.titleArt,
    this.japaneseTitleAsset,
  });

  final String title;
  final Widget? titleArt;
  final String? japaneseTitleAsset;
  final VoidCallback? onMoreTap;
  final String actionLabel;
  final bool actionAsButton;

  @override
  Widget build(BuildContext context) {
    final art =
        titleArt ??
        (japaneseTitleAsset != null &&
                Localizations.localeOf(context).languageCode == 'ja' &&
                MediaQuery.textScalerOf(context).scale(17) <= 22
            ? Semantics(
                container: true,
                header: true,
                label: title,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    // The picks artwork has transparent margins. These tightly
                    // cropped headings need the same visible inset and ink height.
                    padding: const EdgeInsets.fromLTRB(15, 9, 0, 9),
                    child: Image.asset(
                      japaneseTitleAsset!,
                      height: 27,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              )
            : null);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (art == null)
            Container(width: 5, height: 17, color: const Color(0xFF494949)),
          if (art == null) const SizedBox(width: 8),
          Expanded(
            child:
                art ??
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF404040),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
          ),
          if (art != null && onMoreTap != null) const SizedBox(width: 8),
          if (onMoreTap != null)
            TextButton(
              onPressed: onMoreTap,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: const Color(0xFF143861),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(60, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (actionAsButton) ...[
                    const Icon(Icons.refresh_rounded, size: 16),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    context.uiText(actionLabel),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
