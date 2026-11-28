import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../common/utils/sake_image_utils.dart';
import '../../domain/notifier/auth/auth_notifier.dart';
import '../../domain/repository/place_map_repository.dart';
import '../../domain/repository/sake_picks_repository.dart';
import '../common/widgets/primary_app_bar.dart';
import '../new_home/widgets/home_section_title.dart';
import '../sake_map/sake_master_detail_page.dart';

const picksNavy = Color(0xFF173A60);
const picksPaper = Color(0xFFF6F7F9);

void openPickProduct(BuildContext context, SakePick pick) {
  if (!pick.available) return;
  final s = pick.sake;
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SakeMasterDetailPage(
        venueSake: VenueSake(
          sakeId: s.sakeId,
          name: s.name,
          brewery: s.brewery,
          type: s.type,
          primaryImageUrl: s.primaryImageUrl,
          thumbnailImageUrl: s.thumbnailImageUrl,
          recordCount: 0,
        ),
      ),
    ),
  );
}

class PickPhoto extends StatelessWidget {
  const PickPhoto(this.pick, {super.key, this.width = 56, this.height = 68});
  final SakePick pick;
  final double width, height;
  @override
  Widget build(BuildContext context) {
    final path = preferredSakeImagePath(
      thumbnailImageUrl: pick.sake.thumbnailImageUrl,
      primaryImageUrl: pick.sake.primaryImageUrl,
    );
    final fallback = Image.asset(
      'assets/images/sake_placeholder.png',
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: width,
        height: height,
        color: const Color(0xFFF2F3F5),
        child: path == null || isSakePlaceholderImagePath(path)
            ? fallback
            : Image.network(
                path,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}

class PicksFeed extends StatelessWidget {
  const PicksFeed({super.key, this.fullPage = false});
  final bool fullPage;
  @override
  Widget build(BuildContext context) {
    final version = context.select((SakePicksRepository repo) => repo.version);
    final uid = context.select((AuthState s) => s.user?.uid);
    return _Feed(key: ValueKey((version, uid)), fullPage: fullPage);
  }
}

class _Feed extends StatefulWidget {
  const _Feed({super.key, required this.fullPage});
  final bool fullPage;
  @override
  State<_Feed> createState() => _FeedState();
}

class _FeedState extends State<_Feed> {
  final lists = <SakePickList>[];
  int? next;
  bool busy = true;
  bool failed = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      final page = await context.read<SakePicksRepository>().feed(before: next);
      if (!mounted) return;
      setState(() {
        lists.addAll(page.lists);
        next = page.next;
        busy = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          failed = true;
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = busy
        ? const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        : failed
        ? Center(
            child: TextButton(onPressed: _load, child: const Text('読み込み直す')),
          )
        : lists.isEmpty
        ? const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text('公開されている推しはまだありません。'),
          )
        : const SizedBox.shrink();
    if (widget.fullPage) {
      return Scaffold(
        backgroundColor: picksPaper,
        appBar: const PrimaryAppBar(title: 'みんなの推し7本'),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final list in lists)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _UserCard(list),
              ),
            status,
            if (!busy && !failed && next != null)
              TextButton(onPressed: _load, child: const Text('続きを見る')),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionTitle(
          title: 'みんなの推し7本',
          onMoreTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const PicksFeed(fullPage: true),
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (lists.isNotEmpty)
          LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final list in lists.take(8))
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: SizedBox(
                        width: (c.maxWidth - 58).clamp(220.0, 410.0),
                        child: _UserCard(list),
                      ),
                    ),
                ],
              ),
            ),
          ),
        status,
      ],
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard(this.list);
  final SakePickList list;
  @override
  Widget build(BuildContext context) {
    final picks = list.slots.nonNulls.toList();
    final pick = picks.first;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFDEE3E9)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => PickProfilePage(id: list.id!),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _AuthorIcon(list.iconUrl, radius: 12),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      list.username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: picksNavy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${picks.length}本',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const Icon(Icons.chevron_right, size: 18, color: picksNavy),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  PickPhoto(pick, width: 62, height: 82),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          list.slots.take(3).nonNulls.isEmpty
                              ? '推し4本から'
                              : '不動の3本から',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        Text(
                          pick.sake.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            color: picksNavy,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (pick.note.isNotEmpty)
                          Text(
                            pick.note,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PickProfilePage extends StatefulWidget {
  const PickProfilePage({super.key, required this.id});
  final int id;
  @override
  State<PickProfilePage> createState() => _PickProfilePageState();
}

class _PickProfilePageState extends State<PickProfilePage> {
  Future<SakePickList>? data;
  Object? identity;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final key = (
      context.watch<AuthState>().user?.uid,
      context.watch<SakePicksRepository>().version,
    );
    if (key != identity) {
      identity = key;
      data = context.read<SakePicksRepository>().detail(widget.id);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: picksPaper,
    appBar: const PrimaryAppBar(title: '推し7本'),
    body: FutureBuilder<SakePickList>(
      future: data,
      builder: (context, s) {
        if (s.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!s.hasData) {
          return Center(
            child: TextButton(
              onPressed: () => setState(
                () => data = context.read<SakePicksRepository>().detail(
                  widget.id,
                ),
              ),
              child: Text(
                '${s.error ?? "取得できませんでした"}\nもう一度読み込む',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        final list = s.requireData;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
          children: [
            Row(
              children: [
                _AuthorIcon(list.iconUrl, radius: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${list.username}さんの推し',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: picksNavy,
                    ),
                  ),
                ),
              ],
            ),
            for (final start in [0, 3])
              if (list.slots
                  .skip(start)
                  .take(start == 0 ? 3 : 4)
                  .nonNulls
                  .isNotEmpty) ...[
                PicksHeading(start == 0 ? '不動の3本' : '推し4本'),
                for (final pick
                    in list.slots.skip(start).take(start == 0 ? 3 : 4).nonNulls)
                  PickRow(
                    pick: pick,
                    onTap: () => openPickProduct(context, pick),
                  ),
              ],
          ],
        );
      },
    ),
  );
}

class PicksHeading extends StatelessWidget {
  const PicksHeading(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Row(
      children: [
        Container(width: 4, height: 18, color: const Color(0xFFFFC642)),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: picksNavy,
          ),
        ),
      ],
    ),
  );
}

class PickRow extends StatelessWidget {
  const PickRow({super.key, required this.pick, this.onTap, this.action});
  final SakePick pick;
  final VoidCallback? onTap;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 8),
    elevation: 0,
    child: ListTile(
      contentPadding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
      onTap: onTap,
      leading: PickPhoto(pick, width: 45, height: 54),
      title: Text(
        pick.sake.name,
        style: const TextStyle(color: picksNavy, fontWeight: FontWeight.w700),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!pick.available) const Text('現在は非公開のお酒です'),
          if (pick.sake.brewery?.isNotEmpty == true)
            Text(
              pick.sake.brewery!,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          if (pick.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(pick.note),
            ),
        ],
      ),
      trailing: action ?? const Icon(Icons.chevron_right, size: 18),
    ),
  );
}

class _AuthorIcon extends StatelessWidget {
  const _AuthorIcon(this.url, {required this.radius});
  final String? url;
  final double radius;
  @override
  Widget build(BuildContext context) => CircleAvatar(
    backgroundColor: const Color(0xFFE4EAF0),
    radius: radius,
    foregroundImage: url?.isNotEmpty == true ? NetworkImage(url!) : null,
    child: Icon(Icons.person_outline, color: picksNavy, size: radius * 1.2),
  );
}
