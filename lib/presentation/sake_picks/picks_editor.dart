import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/notifier/auth/auth_notifier.dart';
import '../../domain/notifier/my_page/my_page_notifier.dart';
import '../../domain/repository/place_map_repository.dart';
import '../../domain/repository/sake_picks_repository.dart';
import '../../domain/repository/sake_scan_repository.dart';
import '../common/widgets/primary_app_bar.dart';
import 'picks_sake_picker.dart';
import '../my_page/widgets/taste_profile_edit_dialog.dart';
import 'picks_pages.dart';

class PicksEditor extends StatefulWidget {
  const PicksEditor({super.key, required this.ownerUid});
  final String ownerUid;
  @override
  State<PicksEditor> createState() => _PicksEditorState();
}

class _PicksEditorState extends State<PicksEditor> {
  late Future<SakePickList> loading;
  late List<SakePick?> slots;
  int revision = 0;
  bool dirty = false, busy = false;
  @override
  void initState() {
    super.initState();
    loading = _load();
  }

  Future<SakePickList> _load() async {
    final list = await context.read<SakePicksRepository>().mine();
    slots = List.of(list.slots);
    revision = list.revision;
    return list;
  }

  bool get sameOwner =>
      mounted && context.read<AuthState>().user?.uid == widget.ownerUid;
  void message(String text) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(behavior: SnackBarBehavior.floating, content: Text(text)),
  );
  void change(VoidCallback action) => setState(() {
    action();
    dirty = true;
  });

  Future<void> choose(int index) async {
    final selected = await showModalBottomSheet<SakeMapSearchResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => PicksSakePicker(
        ownerUid: widget.ownerUid,
        usedIds: slots.nonNulls
            .map((p) => p.sake.sakeId)
            .whereType<int>()
            .toSet(),
      ),
    );
    if (!sameOwner || selected == null || selected.sakeId == null) return;
    if (slots[index]?.sake.sakeId == selected.sakeId) return;
    if (slots.nonNulls.any((p) => p.sake.sakeId == selected.sakeId)) {
      message('このお酒はすでに選んでいます。');
      return;
    }
    change(() => slots[index] = SakePick(selected));
  }

  Future<void> note(int index) async {
    final pick = slots[index]!;
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(pick),
    );
    if (sameOwner && value != null && value != pick.note) {
      change(
        () => slots[index] = SakePick(
          pick.sake,
          note: value,
          available: pick.available,
        ),
      );
    }
  }

  Future<void> move(int index) async {
    final target = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => ListView(
        shrinkWrap: true,
        children: [
          const ListTile(
            title: Text(
              '入れ替え先を選ぶ',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          for (var i = 0; i < 7; i++)
            if (i != index)
              ListTile(
                title: Text(slots[i]?.sake.name ?? '空き枠'),
                subtitle: Text(_position(i)),
                onTap: () => Navigator.pop(context, i),
              ),
        ],
      ),
    );
    if (!sameOwner || target == null) return;
    change(() {
      final other = slots[target];
      slots[target] = slots[index];
      slots[index] = other;
    });
  }

  String _position(int index) =>
      index < 3 ? '不動の3本 · ${index + 1}本目' : '推し4本 · ${index - 2}本目';

  Future<void> save() async {
    if (!sameOwner || busy) return;
    setState(() => busy = true);
    try {
      final list = await context.read<SakePicksRepository>().save(
        widget.ownerUid,
        revision,
        slots,
      );
      if (!sameOwner) return;
      setState(() {
        revision = list.revision;
        slots = List.of(list.slots);
        dirty = false;
      });
      message(slots.nonNulls.isEmpty ? '公開を取り下げました。' : '推しを保存しました。');
    } catch (e) {
      if (mounted) {
        message(e is PicksException ? e.message : '保存できませんでした。もう一度お試しください。');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> analyze() async {
    if (!sameOwner || busy || dirty) return;
    final ids = slots.nonNulls
        .where((p) => p.available)
        .map((p) => p.sake.sakeId!)
        .toList();
    setState(() => busy = true);
    try {
      final profiles = await context
          .read<SakeScanRepository>()
          .fetchTasteProfiles(ids);
      if (!mounted || !sameOwner) return;
      final result = tasteFromPicks(ids, profiles);
      if (result == null) {
        message('選んだお酒の味わいデータがまだありません。');
        return;
      }
      final saved = await showDialog<bool>(
        context: context,
        builder: (_) => TasteProfileEditDialog(
          title: '推しから見たあなたの好み',
          explanation:
              '選んだ${slots.nonNulls.length}本のうち、味わいデータがある${result.count}本の平均です。保存すると好みマッチ度に反映されます。',
          profile: result.profile,
          onSave: (p) async =>
              sameOwner &&
              await context.read<MyPageNotifier>().saveTasteProfile(p),
        ),
      );
      if (sameOwner && saved == true) message('好み判定に登録しました。');
    } catch (_) {
      if (mounted) message('味わいを読み込めませんでした。もう一度お試しください。');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<bool> leave() async {
    if (busy) return false;
    if (!dirty || !sameOwner) return true;
    return await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('編集内容を破棄しますか？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('編集を続ける'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('破棄する'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final owner =
        context.select((AuthState s) => s.user?.uid) == widget.ownerUid;
    return PopScope(
      canPop: !busy && (!dirty || !owner),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || busy) return;
        if (await leave() && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        backgroundColor: picksPaper,
        appBar: const PrimaryAppBar(title: 'わたしの推し7本'),
        bottomNavigationBar: owner && dirty
            ? SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD44A),
                        foregroundColor: picksNavy,
                      ),
                      onPressed: busy || !dirty ? null : save,
                      child: Text(
                        slots.nonNulls.isEmpty && revision > 0
                            ? '公開を取り下げる'
                            : '公開して保存',
                      ),
                    ),
                  ),
                ),
              )
            : null,
        body: !owner
            ? const Center(child: Text('ログインし直してください。'))
            : FutureBuilder<SakePickList>(
                future: loading,
                builder: (context, s) {
                  if (s.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!s.hasData) {
                    return Center(
                      child: TextButton(
                        onPressed: () => setState(() => loading = _load()),
                        child: const Text('推しを読み込み直す'),
                      ),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    children: [
                      const Text(
                        '選んだお酒とひとことが、あなたの名前で公開されます。',
                        style: TextStyle(color: picksNavy),
                      ),
                      for (var i = 0; i < 7; i++) ...[
                        if (i == 0 || i == 3)
                          PicksHeading(i == 0 ? '不動の3本' : '推し4本'),
                        if (slots[i] case final pick?)
                          PickRow(
                            pick: pick,
                            onTap: pick.available
                                ? () => openPickProduct(context, pick)
                                : null,
                            action: PopupMenuButton<String>(
                              enabled: !busy,
                              tooltip: '推しを編集',
                              onSelected: (op) {
                                switch (op) {
                                  case 'note':
                                    note(i);
                                  case 'swap':
                                    move(i);
                                  case 'change':
                                    choose(i);
                                  case 'remove':
                                    change(() => slots[i] = null);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'note',
                                  child: Text('ひとことを編集'),
                                ),
                                PopupMenuItem(
                                  value: 'swap',
                                  child: Text('順番・枠を入れ替える'),
                                ),
                                PopupMenuItem(
                                  value: 'change',
                                  child: Text('別のお酒を選ぶ'),
                                ),
                                PopupMenuItem(
                                  value: 'remove',
                                  child: Text('この枠から外す'),
                                ),
                              ],
                            ),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: OutlinedButton.icon(
                              onPressed: busy ? null : () => choose(i),
                              icon: const Icon(Icons.add, size: 18),
                              label: Text('${i < 3 ? i + 1 : i - 2}本目を選ぶ'),
                            ),
                          ),
                      ],
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: dirty || busy || slots.nonNulls.isEmpty
                            ? null
                            : analyze,
                        icon: const Icon(Icons.tune),
                        label: const Text('推しから好みを解析'),
                      ),
                      const SizedBox(height: 10),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog(this.pick);
  final SakePick pick;
  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final controller = TextEditingController(text: widget.pick.note);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.pick.sake.name),
    content: TextField(
      controller: controller,
      autofocus: true,
      maxLength: 200,
      maxLines: 4,
      decoration: const InputDecoration(labelText: '公開するひとこと'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('キャンセル'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context, controller.text.trim()),
        child: const Text('決定'),
      ),
    ],
  );
}
