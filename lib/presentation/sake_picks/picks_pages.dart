import '../../common/localization/fixed_ui_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'picks_editor.dart';
import '../auth/email_link_auth_page.dart';
import '../../common/utils/sake_image_utils.dart';
import '../../domain/notifier/auth/auth_notifier.dart';
import '../../domain/repository/place_map_repository.dart';
import '../../domain/repository/sake_picks_repository.dart';
import '../common/widgets/primary_app_bar.dart';
import '../common/widgets/preference_radar_chart.dart';
import '../new_home/widgets/home_section_title.dart';
import '../sake_map/sake_master_detail_page.dart';

const picksNavy = Color(0xFF173A60);
const picksIndigo = Color(0xFF101E36);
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
  const PickPhoto(
    this.pick, {
    super.key,
    this.width = 56,
    this.height = 68,
    this.featured = false,
  });
  final SakePick pick;
  final double width, height;
  final bool featured;
  @override
  Widget build(BuildContext context) {
    final urls =
        (featured
                ? [pick.sake.primaryImageUrl, pick.sake.thumbnailImageUrl]
                : [pick.sake.thumbnailImageUrl, pick.sake.primaryImageUrl])
            .nonNulls
            .map((url) => url.trim())
            .where((url) => url.isNotEmpty && !isSakePlaceholderImagePath(url))
            .toSet()
            .toList();
    final fallback = Image.asset(
      'assets/images/sake_placeholder.png',
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    );
    Widget loadPhoto(int index) {
      if (index == urls.length) return fallback;
      return Image.network(
        urls[index],
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => loadPhoto(index + 1),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: width,
        height: height,
        color: const Color(0xFFF2F3F5),
        child: loadPhoto(0),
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
  bool similar = false;
  int request = 0;
  String? error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool? sort}) async {
    final token = ++request;
    setState(() {
      busy = true;
      failed = false;
      error = null;
      if (sort != null) {
        similar = sort;
        next = null;
        lists.clear();
      }
    });
    try {
      final page = await context.read<SakePicksRepository>().feed(
        before: next,
        similar: similar,
      );
      if (!mounted || request != token) return;
      setState(() {
        final seen = lists.map((l) => l.id).toSet();
        lists.addAll(page.lists.where((l) => seen.add(l.id)));
        next = page.next;
        busy = false;
      });
    } catch (e) {
      if (mounted && request == token) {
        error = e is PicksException ? e.message : null;
        setState(() {
          failed = true;
          busy = false;
        });
      }
    }
  }

  Future<void> _openEditor() async {
    final navigator = Navigator.of(context);
    var user = context.read<AuthState>().user;
    if (user == null || user.isAnonymous) {
      context.read<AuthNotifier>().clearMessages();
      final loggedIn = await navigator.push<bool>(
        MaterialPageRoute(builder: (_) => const EmailLinkAuthPage()),
      );
      if (loggedIn != true || !navigator.mounted) return;
      user = navigator.context.read<AuthState>().user;
    }
    if (user == null || user.isAnonymous) return;
    final uid = user.uid;
    await navigator.push<void>(
      MaterialPageRoute(builder: (_) => PicksEditor(ownerUid: uid)),
    );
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
            child: Column(
              children: [
                if (error != null)
                  Text(context.uiText(error!), textAlign: TextAlign.center),
                TextButton(
                  onPressed: _load,
                  child: Text(context.uiText('読み込み直す')),
                ),
              ],
            ),
          )
        : lists.isEmpty
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text(
              similar
                  ? context.uiText('好みを比較できる推しはまだありません。')
                  : context.uiText('公開されている推しはまだありません。'),
            ),
          )
        : const SizedBox.shrink();
    if (widget.fullPage) {
      return Scaffold(
        backgroundColor: picksPaper,
        appBar: PrimaryAppBar(
          title: context.uiText('みんなの推し7本'),
          actions: [
            TextButton.icon(
              onPressed: _openEditor,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              icon: const Icon(Icons.add, size: 18),
              label: Text(context.uiText('推しを登録')),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(context.uiText('新着順')),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(context.uiText('好みが近い順')),
                  ),
                ],
                selected: {similar},
                onSelectionChanged: (v) => _load(sort: v.single),
              ),
            ),
            const SizedBox(height: 12),
            for (final list in lists)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _UserCard(list),
              ),
            status,
            if (!busy && !failed && next != null)
              TextButton(
                onPressed: _load,
                child: Text(context.uiText('続きを見る')),
              ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionTitle(
          title: context.uiText('みんなの推し7本'),
          titleArt: Localizations.localeOf(context).languageCode == 'en'
              ? null
              : Align(
                  alignment: Alignment.centerLeft,
                  child: Image.asset(
                    'assets/images/picks_community_heading.webp',
                    width: 200,
                    height: 58,
                    semanticLabel: context.uiText('みんなの推し7本'),
                    fit: BoxFit.contain,
                  ),
                ),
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
                        child: _UserCard(list, homePreview: true),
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
  const _UserCard(this.list, {this.homePreview = false});
  final bool homePreview;
  final SakePickList list;
  @override
  Widget build(BuildContext context) {
    final picks = list.slots.nonNulls.toList();
    final pick = picks.first;
    final anchors = list.slots.take(3).nonNulls.toList();
    final photos = anchors.isEmpty ? [pick] : anchors;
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
                    Localizations.localeOf(context).languageCode == 'en'
                        ? '${picks.length} picks'
                        : '${picks.length}本',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const Icon(Icons.chevron_right, size: 18, color: picksNavy),
                ],
              ),
              const SizedBox(height: 12),
              if (homePreview || anchors.isNotEmpty) ...[
                Text(
                  context.uiText(anchors.isEmpty ? '推し4本から' : '不動の3本'),
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(color: picksNavy),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final anchor in photos) ...[
                      if (anchor != photos.first) const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PickPhoto(
                              anchor,
                              width: double.infinity,
                              height: 126,
                              featured: true,
                            ),
                            if (!homePreview) ...[
                              const SizedBox(height: 5),
                              Text(
                                anchor.sake.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: picksNavy,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                if (homePreview) ...[
                  const SizedBox(height: 8),
                  _HomePickNames(picks),
                ],
              ] else
                Row(
                  children: [
                    PickPhoto(pick, width: 62, height: 82),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.uiText('推し4本から'),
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

class _HomePickNames extends StatelessWidget {
  const _HomePickNames(this.picks);
  final List<SakePick> picks;

  String _names(int limit) {
    final names = picks.take(limit).map((pick) => pick.sake.name).join('、');
    return picks.length > limit ? '$names ほか' : names;
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: const Color(0xFF536579),
      fontSize: 12,
      height: 1.45,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        var names = _names(4);
        if (picks.length >= 4) {
          final measure = TextPainter(
            text: TextSpan(text: names, style: style),
            maxLines: 2,
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            locale: Localizations.maybeLocaleOf(context),
          )..layout(maxWidth: constraints.maxWidth);
          if (measure.didExceedMaxLines) names = _names(3);
          measure.dispose();
        }
        return Text(names, style: style);
      },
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
  Widget build(BuildContext context) {
    final uid = context.watch<AuthState>().user?.uid;
    return FutureBuilder<SakePickList>(
      future: data,
      builder: (context, s) => Scaffold(
        backgroundColor: picksIndigo,
        appBar: PrimaryAppBar(
          title: context.uiText('みんなの推し'),
          actions: [
            if (s.connectionState == ConnectionState.done &&
                s.data?.isOwner == true &&
                uid != null)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => PicksEditor(ownerUid: uid),
                  ),
                ),
                child: Text(context.uiText('編集')),
              ),
          ],
        ),
        body: _body(context, s),
      ),
    );
  }

  Widget _body(BuildContext context, AsyncSnapshot<SakePickList> s) {
    if (s.connectionState != ConnectionState.done) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFDEC59C)),
      );
    }
    if (!s.hasData) {
      return Center(
        child: TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: () => setState(
            () => data = context.read<SakePicksRepository>().detail(widget.id),
          ),
          child: Text(
            '${context.uiText(s.error?.toString() ?? "取得できませんでした")}\n${context.uiText("もう一度読み込む")}',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final list = s.requireData;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
      children: [
        Text(
          context.uiText('至高の7本'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'SakeSeal',
            color: Color(0xFFFAF2DE),
            fontSize: 38,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _AuthorIcon(list.iconUrl, radius: 13),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                Localizations.localeOf(context).languageCode == 'en'
                    ? "${list.username}'s picks"
                    : '${list.username}さんの推し',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFE5DEC9), fontSize: 14),
              ),
            ),
          ],
        ),
        if (list.tasteProfile case final profile?) ...[
          const SizedBox(height: 20),
          Text(
            context.uiText('好みの傾向'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          PreferenceRadarChart(profile: profile, maxSize: 232),
        ],
        if (list.slots.take(3).nonNulls.isNotEmpty) ...[
          const PicksIllustratedHeading.signature(),
          _FeaturedPicks(list.slots.take(3).nonNulls.toList()),
        ],
        if (list.slots.skip(3).nonNulls.isNotEmpty) ...[
          const PicksIllustratedHeading.favorites(),
          for (final pick in list.slots.skip(3).nonNulls)
            PickRow(pick: pick, onTap: () => openPickProduct(context, pick)),
        ],
        if (list.related.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Divider(color: Color(0xFF47566A)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              context.uiText('この人と好みが近い人の推し7本'),
              style: const TextStyle(
                color: Color(0xFFFAF2DE),
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),
          for (final related in list.related)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _RelatedPickTile(related),
            ),
        ],
      ],
    );
  }
}

class _RelatedPickTile extends StatelessWidget {
  const _RelatedPickTile(this.list);
  final SakePickList list;

  @override
  Widget build(BuildContext context) {
    final picks = list.slots.nonNulls;
    return Material(
      color: const Color(0xFF1B304B),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => PickProfilePage(id: list.id!),
          ),
        ),
        leading: PickPhoto(picks.first, width: 40, height: 48),
        title: Text(
          Localizations.localeOf(context).languageCode == 'en'
              ? "${list.username}'s picks"
              : '${list.username}さんの推し',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          picks.take(3).map((p) => p.sake.name).join('、'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xFFC7D0DD)),
        ),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFFDEC59C)),
      ),
    );
  }
}

class PicksIllustratedHeading extends StatelessWidget {
  const PicksIllustratedHeading.signature({super.key})
    : label = '不動の3本',
      asset = 'assets/images/picks_signature_heading.webp',
      width = 176;
  const PicksIllustratedHeading.favorites({super.key})
    : label = '推し4本',
      asset = 'assets/images/picks_favorites_heading.webp',
      width = 150;
  final String label, asset;
  final double width;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: context.uiText(label),
    excludeSemantics: true,
    child: Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Row(
        children: [
          Flexible(
            child: Localizations.localeOf(context).languageCode == 'en'
                ? Text(
                    context.uiText(label),
                    style: const TextStyle(
                      color: Color(0xFFE5DEC9),
                      fontSize: 24,
                    ),
                  )
                : Image.asset(
                    asset,
                    width: width,
                    height: width / 3,
                    fit: BoxFit.contain,
                  ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Divider(color: Color(0xFF716851), thickness: 0.7),
          ),
        ],
      ),
    ),
  );
}

class _FeaturedPicks extends StatelessWidget {
  const _FeaturedPicks(this.picks);
  final List<SakePick> picks;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 12.0;
      final available = constraints.maxWidth;
      final width = picks.length == 1
          ? available
          : available >= picks.length * 210 + (picks.length - 1) * gap
          ? (available - (picks.length - 1) * gap) / picks.length
          : (available * .64).clamp(0.0, 280.0);
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final pick in picks) ...[
                if (pick != picks.first) const SizedBox(width: gap),
                SizedBox(
                  width: width,
                  child: Material(
                    color: const Color(0xFFFCFAF5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(
                        color: Color(0xFFB8A079),
                        width: 0.8,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => openPickProduct(context, pick),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PickPhoto(
                            pick,
                            width: width,
                            height: width.clamp(180.0, 245.0),
                            featured: true,
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pick.sake.name,
                                  style: const TextStyle(
                                    color: picksNavy,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (pick.sake.brewery?.isNotEmpty == true)
                                  Text(
                                    pick.sake.brewery!,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelMedium,
                                  ),
                                if (pick.note.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(pick.note),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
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
          if (!pick.available) Text(context.uiText('現在は非公開のお酒です')),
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
