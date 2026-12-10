import '../../../common/localization/fixed_ui_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/repository/sake_picks_repository.dart';
import '../../sake_picks/picks_pages.dart';
import 'picks_invitation.dart';

class MyPicksPreview extends StatefulWidget {
  MyPicksPreview({
    required this.ownerUid,
    required this.onTap,
    required this.offerRegistration,
  }) : super(key: ValueKey(ownerUid));

  final String? ownerUid;
  final bool offerRegistration;
  final VoidCallback onTap;

  @override
  State<MyPicksPreview> createState() => _MyPicksPreviewState();
}

class _MyPicksPreviewState extends State<MyPicksPreview> {
  Future<SakePickList>? _picks;
  int? _version;
  SakePicksRepository? _repository;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.ownerUid == null) return;
    final repository = context.watch<SakePicksRepository>();
    if (_repository != repository || _version != repository.version) {
      _repository = repository;
      _version = repository.version;
      _picks = repository.mine();
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Material(
      color: Colors.white.withValues(alpha: .1),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.bookmarks_outlined,
                    color: Colors.amber,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.uiText('わたしの推し7本'),
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.white70,
                    size: 22,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FutureBuilder<SakePickList>(
                future: _picks,
                builder: (context, snapshot) {
                  final slots = snapshot.data?.slots;
                  final loading =
                      snapshot.connectionState == ConnectionState.waiting;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          for (var i = 0; i < 7; i++) ...[
                            if (i > 0) SizedBox(width: i == 3 ? 8 : 4),
                            Expanded(
                              child: AspectRatio(
                                aspectRatio: 0.78,
                                child: slots?[i] != null
                                    ? Semantics(
                                        label: slots![i]!.sake.name,
                                        child: PickPhoto(
                                          slots[i]!,
                                          width: double.infinity,
                                          height: double.infinity,
                                        ),
                                      )
                                    : DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: .055,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: Colors.white12,
                                          ),
                                        ),
                                        child: loading || snapshot.hasError
                                            ? null
                                            : const ExcludeSemantics(
                                                child: Icon(
                                                  Icons.add,
                                                  size: 15,
                                                  color: Colors.white38,
                                                ),
                                              ),
                                      ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (widget.offerRegistration &&
                          widget.ownerUid != null &&
                          snapshot.connectionState == ConnectionState.done &&
                          snapshot.hasData &&
                          snapshot.requireData.revision == 0 &&
                          snapshot.requireData.slots.nonNulls.isEmpty)
                        PicksInvitation(
                          ownerUid: widget.ownerUid!,
                          onRegister: widget.onTap,
                        ),
                      if (snapshot.hasError)
                        TextButton.icon(
                          onPressed: () => setState(() {
                            _picks = _repository!.mine();
                          }),
                          icon: const Icon(Icons.refresh, size: 16),
                          label: Text(context.uiText('写真を読み込み直す')),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white70,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
