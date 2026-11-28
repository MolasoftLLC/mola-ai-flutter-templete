import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/notifier/auth/auth_notifier.dart';
import '../../domain/notifier/my_page/my_page_notifier.dart';
import '../../domain/repository/place_map_repository.dart';
import '../../domain/repository/sake_picks_repository.dart';
import '../../domain/repository/sake_scan_repository.dart';
import '../common/widgets/primary_app_bar.dart';
import '../common/widgets/taste_analysis_button.dart';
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
  bool needsConsent = false;
  bool dirty = false, busy = false;
  @override
  void initState() {
    super.initState();
    loading = _load();
  }

  Future<SakePickList> _load() async {
    final list = await context.read<SakePicksRepository>().mine();
    if (!mounted) return list;
    setState(() {
      slots = List.of(list.slots);
      revision = list.revision;
      needsConsent = list.slots.nonNulls.isNotEmpty && !list.sharesTaste;
    });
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
        needsConsent = list.slots.nonNulls.isNotEmpty && !list.sharesTaste;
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

  Widget slotCard(int i, {required bool featured}) {
    final pick = slots[i];
    final position = i < 3 ? i + 1 : i - 2;
    final group = featured ? '不動の3本' : '推し4本';
    final label = '$group・$position本目を選ぶ';
    final border = featured ? const Color(0xFFAA926A) : const Color(0xFF566884);
    return Material(
      color: const Color(0xFF1B2E49),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: pick == null
          ? Semantics(
              label: label,
              button: true,
              enabled: !busy,
              child: InkWell(
                onTap: busy ? null : () => choose(i),
                child: const ExcludeSemantics(
                  child: Center(
                    child: SizedBox(
                      width: 46,
                      height: 43,
                      child: Stack(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Icon(
                              Icons.photo_camera_outlined,
                              size: 33,
                              color: Color(0xFFDFD2B6),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFFE6D7B8),
                              ),
                              child: Icon(
                                Icons.add,
                                size: 18,
                                color: picksIndigo,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                InkWell(
                  onTap: pick.available
                      ? () => openPickProduct(context, pick)
                      : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: PickPhoto(
                          pick,
                          featured: featured,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 5, 8, 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pick.sake.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            if (!pick.available || pick.note.isNotEmpty)
                              Text(
                                pick.available ? pick.note : '現在は非公開',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFDFD2B6),
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: PopupMenuButton<String>(
                    enabled: !busy,
                    tooltip: '推しを編集',
                    style: IconButton.styleFrom(
                      backgroundColor: picksIndigo,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(32, 32),
                      padding: EdgeInsets.zero,
                    ),
                    icon: const Icon(Icons.more_horiz, size: 19),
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
                      PopupMenuItem(value: 'note', child: Text('ひとことを編集')),
                      PopupMenuItem(value: 'swap', child: Text('順番・枠を入れ替える')),
                      PopupMenuItem(value: 'change', child: Text('別のお酒を選ぶ')),
                      PopupMenuItem(value: 'remove', child: Text('この枠から外す')),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget slotRow(int start, int count) {
    final featured = count == 3;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = start; i < start + count; i++) ...[
          if (i > start) const SizedBox(width: 10),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: featured ? 144 : 148),
              child: AspectRatio(
                aspectRatio: featured ? .73 : 1.04,
                child: slotCard(i, featured: featured),
              ),
            ),
          ),
        ],
      ],
    );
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
        backgroundColor: picksIndigo,
        appBar: const PrimaryAppBar(title: 'わたしの推し7本'),
        bottomNavigationBar: owner && (dirty || needsConsent)
            ? SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (slots.nonNulls.isNotEmpty)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 6),
                            child: Text(
                              '選んだお酒とひとこと、あなたの好みの傾向（マイページのチャート）が公開されます。',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFFFD44A),
                            foregroundColor: picksNavy,
                          ),
                          onPressed: busy ? null : save,
                          child: Text(
                            slots.nonNulls.isEmpty && revision > 0
                                ? '公開を取り下げる'
                                : '公開して保存',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : null,
        body: !owner
            ? const Center(
                child: Text(
                  'ログインし直してください。',
                  style: TextStyle(color: Colors.white),
                ),
              )
            : FutureBuilder<SakePickList>(
                future: loading,
                builder: (context, s) {
                  if (s.connectionState != ConnectionState.done) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFDEC59C),
                      ),
                    );
                  }
                  if (!s.hasData) {
                    return Center(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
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
                      const PicksIllustratedHeading.signature(),
                      slotRow(0, 3),
                      const PicksIllustratedHeading.favorites(),
                      slotRow(3, 2),
                      const SizedBox(height: 10),
                      slotRow(5, 2),
                      const SizedBox(height: 18),
                      TasteAnalysisButton(
                        label: '推しから好みを解析',
                        onPressed: dirty || busy || slots.nonNulls.isEmpty
                            ? null
                            : analyze,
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
