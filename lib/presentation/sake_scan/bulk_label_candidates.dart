import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/eintities/sake_label_scan.dart';
import '../menu_search/widgets/menu_photo_style.dart';

/// Keeps the confirmation action below the bottle, readable and independently
/// tappable while another photo is being analyzed.
class BulkLabelCandidates extends StatelessWidget {
  const BulkLabelCandidates({
    super.key,
    required this.candidates,
    required this.onSelected,
    required this.enabled,
  });
  final List<SakeScanCandidate> candidates;
  final ValueChanged<SakeScanCandidate> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final english = Localizations.localeOf(context).languageCode == 'en';
    final scale = MediaQuery.textScalerOf(context);
    final height = 154 + scale.scale(14) * 4.5 + 52;
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: candidates.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final candidate = candidates[index];
          final choose = enabled ? () => onSelected(candidate) : null;
          return SizedBox(
            width: 156,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: choose,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: 132, child: _image(candidate.imageUrl)),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: scale.scale(14) * 2.8,
                        child: Text(
                          candidate.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: MenuPhotoStyle.ink,
                            fontSize: 14,
                            height: 1.35,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        candidate.type ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: MenuPhotoStyle.ink,
                        ),
                      ),
                      const Spacer(),
                      FilledButton(
                        key: ValueKey('bulk-candidate-$index'),
                        onPressed: choose,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          backgroundColor: MenuPhotoStyle.yellow,
                          foregroundColor: MenuPhotoStyle.ink,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            english ? 'Select and post' : '選択して投稿',
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _image(String? path) {
    Widget fallback() =>
        Image.asset('assets/images/sake_placeholder.png', fit: BoxFit.contain);
    if (path == null || path.isEmpty) return fallback();
    if (path.startsWith('https://') || path.startsWith('http://')) {
      return Image.network(
        path,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => fallback(),
      );
    }
    return Image.file(
      File(path),
      fit: BoxFit.contain,
      cacheWidth: 320,
      errorBuilder: (_, __, ___) => fallback(),
    );
  }
}
