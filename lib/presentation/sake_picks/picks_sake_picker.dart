import '../../common/localization/fixed_ui_localizations.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../common/utils/sake_image_utils.dart';
import '../../domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import '../../domain/notifier/auth/auth_notifier.dart';
import '../../domain/notifier/saved_sake/saved_sake_notifier.dart';
import '../../domain/repository/place_map_repository.dart';
import '../menu_search/widgets/menu_sake_search_sheet.dart';

class PicksSakePicker extends StatefulWidget {
  const PicksSakePicker({
    super.key,
    required this.ownerUid,
    required this.usedIds,
  });
  final String ownerUid;
  final Set<int> usedIds;

  @override
  State<PicksSakePicker> createState() => _PicksSakePickerState();
}

class _PicksSakePickerState extends State<PicksSakePicker> {
  String? catalogQuery;
  String filter = '';

  @override
  Widget build(BuildContext context) {
    if (context.watch<AuthState>().user?.uid != widget.ownerUid) {
      return SafeArea(
        child: ListTile(title: Text(context.uiText('ログインし直してください。'))),
      );
    }
    if (catalogQuery != null) {
      return MenuSakeSearchSheet(
        initialQuery: catalogQuery!,
        search: context.read<PlaceMapRepository>().searchSakeMasters,
        onBack: () => setState(() => catalogQuery = null),
      );
    }
    final seen = <int>{};
    final saved = context.watch<SavedSakeState>().bookmarkedSakes.where((s) {
      final id = s.sakeId;
      return id == null || id <= 0 || seen.add(id);
    }).toList();
    final query = filter.trim().toLowerCase();
    final rows = query.isEmpty
        ? saved
        : saved
              .where(
                (s) => [s.name, s.brewery, s.type].whereType<String>().any(
                  (value) => value.toLowerCase().contains(query),
                ),
              )
              .toList();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: FractionallySizedBox(
          heightFactor: .75,
          child: Column(
            children: [
              ListTile(
                title: Text(
                  context.uiText('保存酒から選ぶ'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  tooltip: context.uiText('閉じる'),
                ),
              ),
              if (saved.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextFormField(
                    initialValue: filter,
                    onChanged: (value) => setState(() => filter = value),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: context.uiText('保存酒を絞り込む'),
                    ),
                  ),
                ),
              Expanded(
                child: rows.isEmpty
                    ? Center(
                        child: Text(
                          saved.isEmpty
                              ? context.uiText('保存酒はまだありません。')
                              : context.uiText('一致する保存酒がありません。'),
                        ),
                      )
                    : ListView.separated(
                        itemCount: rows.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1, indent: 72),
                        itemBuilder: (context, i) {
                          final sake = rows[i];
                          final id = sake.sakeId;
                          final linked = id != null && id > 0;
                          final used = linked && widget.usedIds.contains(id);
                          final name = sake.name?.trim() ?? '';
                          final subtitle = [sake.brewery, sake.type]
                              .whereType<String>()
                              .where((s) => s.isNotEmpty)
                              .join('・');
                          return ListTile(
                            leading: _SavedThumbnail(sake: sake),
                            title: Text(
                              name.isEmpty ? context.uiText('名称未登録') : name,
                            ),
                            subtitle: !linked
                                ? Text(context.uiText('商品を検索して選択'))
                                : subtitle.isEmpty
                                ? null
                                : Text(subtitle),
                            enabled: !used,
                            trailing: used
                                ? Text(context.uiText('選択済み'))
                                : null,
                            onTap: used
                                ? null
                                : () {
                                    if (!linked) {
                                      setState(() => catalogQuery = name);
                                      return;
                                    }
                                    Navigator.pop(
                                      context,
                                      SakeMapSearchResult(
                                        sakeId: id,
                                        isMaster: true,
                                        name: name.isEmpty ? '名称未登録' : name,
                                        brewery: sake.brewery,
                                        type: sake.type,
                                        primaryImageUrl: sake.primaryImageUrl,
                                        thumbnailImageUrl:
                                            sake.thumbnailImageUrl,
                                      ),
                                    );
                                  },
                          );
                        },
                      ),
              ),
              const Divider(height: 1),
              TextButton.icon(
                onPressed: () => setState(() => catalogQuery = filter.trim()),
                icon: const Icon(Icons.search),
                label: Text(context.uiText('すべてのお酒から探す')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavedThumbnail extends StatelessWidget {
  const _SavedThumbnail({required this.sake});
  final Sake sake;

  @override
  Widget build(BuildContext context) {
    final path = preferredSakeImagePath(
      personalImagePaths: sake.imagePaths,
      thumbnailImageUrl: sake.thumbnailImageUrl,
      primaryImageUrl: sake.primaryImageUrl,
    );
    const fallback = Icon(Icons.local_bar_outlined);
    return SizedBox(
      width: 40,
      height: 48,
      child: path == null || isSakePlaceholderImagePath(path)
          ? fallback
          : ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image(
                image: path.startsWith('https://') || path.startsWith('http://')
                    ? NetworkImage(path)
                    : FileImage(File(path)) as ImageProvider,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
            ),
    );
  }
}
