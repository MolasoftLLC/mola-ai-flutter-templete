import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../common/analytics/app_analytics.dart';
import '../../domain/eintities/menu_analysis_history.dart';
import '../../domain/eintities/sake_label_scan.dart';
import '../../domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import '../../domain/notifier/my_page/my_page_notifier.dart';
import '../../domain/notifier/auth/auth_notifier.dart';
import '../../domain/notifier/saved_sake/saved_sake_notifier.dart';
import '../../domain/repository/auth_repository.dart';
import '../../domain/repository/place_map_repository.dart';
import '../../domain/repository/sake_menu_recognition_repository.dart';
import '../../domain/repository/sake_scan_repository.dart';
import '../../domain/repository/saved_sake_sync_repository.dart';
import '../../domain/services/sake_scan_services.dart';
import '../../domain/services/bulk_label_analysis.dart';
import '../menu_search/widgets/menu_photo_style.dart';
import 'bulk_label_candidates.dart';
import '../menu_search/widgets/menu_history_sake_tile.dart';
import '../my_page/widgets/place_picker_sheet.dart';
import '../new_home/widgets/sake_stamp_awards.dart';
import 'bulk_label_processor.dart';

String _t(BuildContext c, String ja, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : ja;

final _secondaryButtonStyle = OutlinedButton.styleFrom(
  foregroundColor: MenuPhotoStyle.ink,
  backgroundColor: MenuPhotoStyle.pale,
  minimumSize: const Size.fromHeight(50),
  side: const BorderSide(color: Color(0xFFD3DFEC)),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
);

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      maxLines: 1,
      softWrap: false,
      style: const TextStyle(fontWeight: FontWeight.bold),
    ),
  );
}

class BulkLabelRequirements extends StatelessWidget {
  const BulkLabelRequirements({
    super.key,
    required this.imageCount,
    required this.place,
    required this.agreed,
    required this.busy,
    required this.onPick,
    required this.onPlace,
    required this.onAgree,
    required this.onStart,
  });
  final int imageCount;
  final DrinkingPlace? place;
  final bool agreed, busy;
  final VoidCallback onPick, onPlace, onStart;
  final ValueChanged<bool> onAgree;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _t(context, 'ラベル写真をまとめて解析', 'Scan multiple labels'),
        style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      Text(
        _t(
          context,
          '同じ場所で飲んだお酒の写真を、最大10枚選べます。',
          'Choose up to 10 photos of sake from the same place.',
        ),
      ),
      const SizedBox(height: 16),
      OutlinedButton.icon(
        key: const Key('bulk-pick-images'),
        style: _secondaryButtonStyle,
        onPressed: busy || imageCount >= 10 ? null : onPick,
        icon: const Icon(Icons.photo_library_outlined),
        label: _ButtonLabel(
          _t(
            context,
            '写真を選ぶ（$imageCount / 10）',
            'Choose photos ($imageCount / 10)',
          ),
        ),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        key: const Key('bulk-common-place'),
        style: _secondaryButtonStyle,
        onPressed: busy ? null : onPlace,
        icon: const Icon(Icons.place_outlined),
        label: _ButtonLabel(
          place?.displayName ?? _t(context, '飲んだ場所を選ぶ', 'Choose a place'),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        _t(
          context,
          'すべての写真に同じ場所を登録します（必須）。',
          'One shared place is required for all photos.',
        ),
        style: const TextStyle(fontSize: 12, color: MenuPhotoStyle.ink),
      ),
      Material(
        color: Colors.transparent,
        child: CheckboxListTile(
          key: const Key('bulk-publication-agreement'),
          contentPadding: EdgeInsets.zero,
          value: agreed,
          onChanged: busy ? null : (v) => onAgree(v == true),
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            _t(context, 'すべてのお酒をタイムラインに投稿する', 'Post all sake to the timeline'),
          ),
          subtitle: Text(
            _t(
              context,
              '写真と共通の飲んだ場所を他のユーザーに公開します。',
              'Your photos and the shared drinking place will be visible to other users.',
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
        key: const Key('bulk-start'),
        style: FilledButton.styleFrom(
          backgroundColor: MenuPhotoStyle.yellow,
          foregroundColor: MenuPhotoStyle.ink,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed:
            !busy &&
                imageCount > 0 &&
                imageCount <= 10 &&
                place?.providerPlaceId?.isNotEmpty == true &&
                agreed
            ? onStart
            : null,
        icon: const Icon(Icons.auto_awesome),
        label: _ButtonLabel(_t(context, '一括解析を開始', 'Analyze and post')),
      ),
    ],
  );
}

class BulkLabelPage extends StatefulWidget {
  const BulkLabelPage({super.key});
  @override
  State<BulkLabelPage> createState() => _BulkLabelPageState();
}

class _BulkLabelPageState extends State<BulkLabelPage> {
  final _photos = <XFile>[];
  final _overviews = <int, Future<SakeOverview>>{};
  DrinkingPlace? _place;
  bool _agreed = false, _loading = true, _preparing = false;
  String? _error;
  late final String _owner;
  late final String _storageKey;
  BulkLabelAnalysis? _batch;
  List<BulkLabelJob>? _resumeJobs;
  DrinkingPlace? _resumePlace;
  SakeStampAwardSession? _awards;
  bool get _owns =>
      mounted && context.read<AuthRepository>().currentUser?.uid == _owner;
  @override
  void initState() {
    super.initState();
    _owner = context.read<AuthRepository>().currentUser?.uid ?? '';
    _storageKey = 'bulk_label_batch_v1:${sha256.convert(utf8.encode(_owner))}';
    Future.microtask(_restore);
  }

  void _changed() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(_storageKey);
      if (text != null && _owns) {
        final data = jsonDecode(text) as Map<String, dynamic>;
        if (data['ownerId'] != _owner || data['publishAgreed'] != true) {
          throw StateError('Invalid batch');
        }
        final place = DrinkingPlace.fromJson(
          Map<String, dynamic>.from(data['place']),
        );
        final jobs = (data['jobs'] as List)
            .map((j) => BulkLabelJob.fromJson(Map<String, dynamic>.from(j)))
            .toList();
        if (jobs.every(
          (job) =>
              job.phase == BulkLabelPhase.done ||
              job.phase == BulkLabelPhase.skipped,
        )) {
          // Posting/history remain saved. Only the completed session is retired.
          if (_owns) await prefs.remove(_storageKey);
        } else {
          _resumeJobs = jobs;
          _resumePlace = place;
        }
      }
    } catch (_) {
      if (mounted) {
        _error = _t(
          context,
          '前回の結果を読み込めませんでした。',
          'Could not load the previous batch.',
        );
      }
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  void _openUnfinishedBatch() {
    if (!_owns ||
        _batch != null ||
        _resumeJobs == null ||
        _resumePlace == null) {
      return;
    }
    setState(() {
      _place = _resumePlace;
      _agreed = true;
      _attach(_resumeJobs!, _resumePlace!);
      _resumeJobs = null;
      _resumePlace = null;
      _error = null;
    });
  }

  void _attach(List<BulkLabelJob> jobs, DrinkingPlace place) {
    final saved = context.read<SavedSakeNotifier>();
    final repository = context.read<SakeScanRepository>();
    final processor = DefaultBulkLabelProcessor(
      saved: saved,
      repository: repository,
      analysis: DefaultSakeScanAnalysisService(
        context.read<SakeMenuRecognitionRepository>(),
        preferencesProvider: () =>
            context.read<MyPageNotifier>().currentPreferences,
      ),
      places: context.read<PlaceMapRepository>(),
      isOwner: () => _owns,
    );
    _batch = BulkLabelAnalysis(
      ownerId: _owner,
      place: place,
      publishAgreed: true,
      jobs: jobs,
      processor: processor,
      currentOwner: () =>
          mounted ? context.read<AuthRepository>().currentUser?.uid : null,
      checkpoint: _checkpoint,
    )..addListener(_changed);
  }

  Future<void> _checkpoint() async {
    if (!_owns) {
      throw StateError('Account changed');
    }
    final batch = _batch!;
    final prefs = await SharedPreferences.getInstance();
    if (!_owns) {
      throw StateError('Account changed');
    }
    final success = await prefs.setString(
      _storageKey,
      jsonEncode({
        'ownerId': _owner,
        'publishAgreed': true,
        'place': batch.place.toJson(),
        'jobs': batch.jobs.map((j) => j.toJson()).toList(),
      }),
    );
    if (!success) {
      throw StateError('Could not persist batch');
    }
  }

  Future<void> _pick() async {
    if (_preparing || _batch != null) {
      return;
    }
    try {
      final picker = ImagePicker();
      final remaining = 10 - _photos.length;
      final selected = remaining == 1
          ? [
              await picker.pickImage(
                source: ImageSource.gallery,
                maxWidth: 2400,
                maxHeight: 2400,
                imageQuality: 90,
              ),
            ].whereType<XFile>().toList()
          : await picker.pickMultiImage(
              limit: remaining,
              maxWidth: 2400,
              maxHeight: 2400,
              imageQuality: 90,
            );
      if (!mounted || !_owns) {
        return;
      }
      if (_photos.length + selected.length > 10) {
        setState(
          () => _error = _t(context, '写真は最大10枚です。', 'Choose up to 10 photos.'),
        );
        return;
      }
      setState(() {
        _photos.addAll(selected);
        _error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = _t(
            context,
            '写真を選べませんでした。もう一度お試しください。',
            'Could not select photos. Please try again.',
          ),
        );
      }
    }
  }

  Future<void> _selectPlace() async {
    final place = await PlacePickerSheet.show(
      context,
      initialPlace: _place?.displayName,
    );
    if (place != null && _owns && _batch == null) {
      setState(() => _place = place);
    }
  }

  Future<void> _start() async {
    if (_preparing ||
        _batch != null ||
        !_owns ||
        !_agreed ||
        _place?.providerPlaceId?.isNotEmpty != true ||
        _photos.isEmpty ||
        _photos.length > 10) {
      return;
    }
    setState(() {
      _preparing = true;
      _error = null;
    });
    try {
      final ids = await context
          .read<SavedSakeSyncRepository>()
          .fetchBookmarkedSavedIds(_owner);
      if (!mounted || !_owns) {
        return;
      }
      ids.addAll(
        context
            .read<SavedSakeNotifier>()
            .savedSakes
            .where(
              (s) =>
                  s.isBookmarked &&
                  s.syncStatus == SavedSakeSyncStatus.localOnly,
            )
            .map((s) => s.savedId)
            .whereType<String>(),
      );
      if (ids.length + _photos.length > SavedSakeNotifier.memberSavedLimit) {
        throw const SavedSakeMemberLimitReachedException();
      }
      _awards = await SakeStampAwardSession.prepare(context);
      if (!mounted || !_owns) {
        return;
      }
      final documents = await getApplicationDocumentsDirectory();
      final folder = Directory(
        '${documents.path}/bulk-labels/${analyticsId()}',
      );
      await folder.create(recursive: true);
      final jobs = <BulkLabelJob>[];
      final time = DateTime.now().millisecondsSinceEpoch;
      for (var i = 0; i < _photos.length; i++) {
        if (!mounted || !_owns) {
          return;
        }
        final path = '${folder.path}/$i.jpg';
        await _photos[i].saveTo(path);
        jobs.add(
          BulkLabelJob(
            savedId: 'saved_${time}_${analyticsId()}',
            imagePath: path,
          ),
        );
      }
      if (!mounted || !_owns) {
        return;
      }
      _attach(jobs, _place!);
      _resumeJobs = null;
      _resumePlace = null;
      await _checkpoint();
      await _run(() => _batch!.run());
    } on SavedSakeMemberLimitReachedException {
      if (mounted) {
        setState(
          () => _error = _t(
            context,
            '保存酒は300件までです。写真の枚数を減らすか、保存を解除してください。',
            'You can save up to 300 sake. Choose fewer photos or remove a saved sake.',
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = _t(
            context,
            '処理を開始できませんでした。もう一度お試しください。',
            'Could not start. Please try again.',
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _preparing = false);
      }
    }
  }

  Future<void> _run(Future<void> Function() work) async {
    try {
      _awards ??= await SakeStampAwardSession.prepare(context);
      if (!mounted || !_owns) {
        return;
      }
      await work();
      if (!mounted || !_owns) {
        return;
      }
      if (_awards == null) {
        return;
      }
      await _batch!.playAwards((sake) async {
        if (mounted && _owns) {
          await _awards?.record(context, sake, autoAdvance: true);
        }
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = _t(
            context,
            '処理が中断されました。未完了の写真から再開できます。',
            'Processing stopped. Resume the unfinished photos.',
          ),
        );
      }
    }
  }

  Future<void> _replacePhoto(BulkLabelJob job) async {
    if (_batch?.running == true || job.sake != null) {
      return;
    }
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2400,
      maxHeight: 2400,
      imageQuality: 90,
    );
    if (!mounted || !_owns || image == null || _batch?.running == true) {
      return;
    }
    if (context.read<SavedSakeNotifier>().savedSakes.any(
      (s) => s.savedId == job.savedId,
    )) {
      return;
    }
    try {
      final path =
          '${File(job.imagePath).parent.path}/replacement_${analyticsId()}.jpg';
      await image.saveTo(path);
      if (!mounted || !_owns) {
        return;
      }
      await _batch!.replacePhoto(job, path);
      await _run(_batch!.run);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = _t(
            context,
            '写真を変更できませんでした。',
            'Could not replace the photo.',
          ),
        );
      }
    }
  }

  Future<void> _newBatch() async {
    if (_batch?.running == true) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    if (!mounted || !_owns) {
      return;
    }
    await prefs.remove(_storageKey);
    _batch?.removeListener(_changed);
    _batch?.dispose();
    setState(() {
      _batch = null;
      _photos.clear();
      _place = null;
      _agreed = false;
      _awards = null;
      _error = null;
      _overviews.clear();
    });
  }

  @override
  void dispose() {
    _batch?.removeListener(_changed);
    _batch?.dispose();
    super.dispose();
  }

  String _status(BulkLabelJob job) => switch (job.phase) {
    BulkLabelPhase.skipped => _t(
      context,
      '投稿せずにスキップ',
      'Skipped without posting',
    ),
    BulkLabelPhase.queued =>
      _batch?.hasQueuedSelection(job) == true
          ? _t(context, '選択済み・投稿待ち', 'Selected · waiting to post')
          : _t(context, '待機中', 'Waiting'),
    BulkLabelPhase.identifying => _t(context, 'ラベルを照合中…', 'Matching label…'),
    BulkLabelPhase.needsSelection => _t(
      context,
      '該当するお酒を選んで投稿',
      'Choose the sake to post',
    ),
    BulkLabelPhase.confirming => _t(context, 'お酒を確認中…', 'Confirming sake…'),
    BulkLabelPhase.registering => _t(
      context,
      '場所を登録・タイムラインに投稿中…',
      'Adding the place and posting…',
    ),
    BulkLabelPhase.done => _t(
      context,
      '投稿・場所登録済み',
      'Posted and added to the map',
    ),
    BulkLabelPhase.failed => _failureText(job.error),
  };
  String _failureText(Object? error) {
    if (error is SakeScanException) {
      return switch (error.kind) {
        SakeScanErrorKind.faceDetected => _t(
          context,
          '人の顔が写っています。別の写真でお試しください。',
          'A face was detected. Try a different photo.',
        ),
        SakeScanErrorKind.dailyLimit => _t(
          context,
          '本日の解析上限に達しました。残りの写真は後から再開できます。',
          'Today’s analysis limit has been reached. Resume the remaining photos later.',
        ),
        SakeScanErrorKind.savedLimit => _t(
          context,
          '保存酒の上限に達しました。保存を解除してから再開してください。',
          'Your saved sake limit has been reached. Remove a saved sake before resuming.',
        ),
        SakeScanErrorKind.rateLimited || SakeScanErrorKind.analysisBusy => _t(
          context,
          '混み合っています。少し待ってから再開してください。',
          'The service is busy. Wait a moment before resuming.',
        ),
        _ => _t(
          context,
          '完了できませんでした。この写真だけ再試行できます。',
          'Could not finish. You can retry this photo.',
        ),
      };
    }
    if (error is StateError && error.message == 'Not sake') {
      return _t(
        context,
        '日本酒ではありません。この写真は投稿されていません。',
        'This is not sake. The photo has not been posted.',
      );
    }
    return _t(
      context,
      '完了できませんでした。ほかの写真は続けて処理します。',
      'Could not finish. Other photos will continue.',
    );
  }

  Widget _job(BulkLabelJob job, int index) {
    final batch = _batch!;
    final body = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(job.imagePath),
                cacheWidth: 144,
                width: 48,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.photo_outlined),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${index + 1}. ${_status(job)}',
                style: const TextStyle(color: Colors.white, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    ];
    if (job.phase == BulkLabelPhase.needsSelection) {
      body.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: BulkLabelCandidates(
            candidates: job.candidates,
            enabled: batch.canChoose(job),
            onSelected: (candidate) => _run(() => batch.choose(job, candidate)),
          ),
        ),
      );
    }
    if (job.sake != null && (job.sake!.sakeId ?? 0) > 0) {
      body.add(
        FutureBuilder<SakeOverview>(
          future: _overviews.putIfAbsent(
            job.sake!.sakeId!,
            () => context.read<SakeScanRepository>().fetchOverview(
              job.sake!.sakeId!,
            ),
          ),
          builder: (_, snapshot) => MenuHistorySakeTile(
            historyId: job.savedId,
            sake: SavedSake(
              name: job.sake!.name ?? '',
              type: job.sake!.type,
              sakeId: job.sake!.sakeId,
              details: job.sake,
              tasteProfile: snapshot.data?.master.tasteProfile,
            ),
          ),
        ),
      );
    }
    if (job.phase == BulkLabelPhase.failed) {
      body.add(
        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            onPressed: batch.running
                ? null
                : () => _run(() => batch.retry(job)),
            icon: const Icon(Icons.refresh),
            label: Text(_t(context, 'この写真を再試行', 'Retry this photo')),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
          ),
        ),
      );
    }
    if (!batch.running &&
        job.phase == BulkLabelPhase.failed &&
        job.sake == null &&
        !context.read<SavedSakeNotifier>().savedSakes.any(
          (s) => s.savedId == job.savedId,
        )) {
      body.add(
        TextButton.icon(
          onPressed: () => _replacePhoto(job),
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(_t(context, '写真を選び直す', 'Choose a different photo')),
          style: TextButton.styleFrom(foregroundColor: Colors.white),
        ),
      );
    }
    if (!batch.running &&
        [
          BulkLabelPhase.failed,
          BulkLabelPhase.needsSelection,
        ].contains(job.phase)) {
      body.add(
        TextButton(
          onPressed: () => batch.skip(job),
          child: Text(
            _t(context, 'この写真は投稿しない', 'Skip this photo'),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF102D4C),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: body,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeOwner = context.watch<AuthState?>()?.user?.uid;
    final batch = _batch;
    final busy = _preparing || batch?.running == true;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        backgroundColor: MenuPhotoStyle.blue,
        appBar: MenuPhotoStyle.appBar(
          _t(context, '一括解析', 'Batch scan'),
          onBack: () => Navigator.of(context).maybePop(),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : (!_owns || (activeOwner != null && activeOwner != _owner))
            ? Center(
                child: Text(
                  _t(
                    context,
                    'アカウントが変わりました。画面を開き直してください。',
                    'Your account changed. Reopen this screen.',
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Color(0xFFFFD54F)),
                      ),
                    ),
                  if (batch == null) ...[
                    if (_resumeJobs != null) ...[
                      Container(
                        key: const Key('bulk-unfinished-notice'),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: MenuPhotoStyle.pale,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _t(
                                context,
                                '未完了の一括解析があります',
                                'You have an unfinished batch',
                              ),
                              style: const TextStyle(
                                color: MenuPhotoStyle.ink,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _t(
                                context,
                                '前回の続きから再開できます。新しく解析を始めても、保存・投稿済みのお酒は残ります。',
                                'Continue your previous batch, or start a new one. Saved sake and posts will remain.',
                              ),
                              style: const TextStyle(color: MenuPhotoStyle.ink),
                            ),
                            TextButton(
                              onPressed: _openUnfinishedBatch,
                              child: Text(
                                _t(
                                  context,
                                  '前回の未完了を開く',
                                  'Open unfinished batch',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: BulkLabelRequirements(
                        imageCount: _photos.length,
                        place: _place,
                        agreed: _agreed,
                        busy: busy,
                        onPick: _pick,
                        onPlace: _selectPlace,
                        onAgree: (v) => setState(() => _agreed = v),
                        onStart: _start,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_photos.isNotEmpty)
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _photos.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                            ),
                        itemBuilder: (_, i) => Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                File(_photos[i].path),
                                cacheWidth: 360,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: IconButton(
                                onPressed: busy
                                    ? null
                                    : () => setState(() => _photos.removeAt(i)),
                                icon: const Icon(
                                  Icons.cancel,
                                  color: Colors.white,
                                ),
                                tooltip: _t(context, '削除', 'Remove'),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ] else ...[
                    Text(
                      batch.place.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _t(
                        context,
                        '${batch.completed} / ${batch.jobs.length}件 投稿・場所登録済み',
                        '${batch.completed} / ${batch.jobs.length} posted and mapped',
                      ),
                      style: const TextStyle(color: Colors.white70),
                    ),
                    if (busy) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(),
                    ],
                    if (batch.running &&
                        batch.jobs.any((j) => j.phase == BulkLabelPhase.queued))
                      TextButton(
                        onPressed: batch.stopRequested
                            ? null
                            : batch.requestStop,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        child: Text(
                          _t(
                            context,
                            batch.stopRequested
                                ? '現在の1枚が終わったら停止します'
                                : '残りの処理を停止',
                            batch.stopRequested
                                ? 'Stopping after the current photo'
                                : 'Stop after this photo',
                          ),
                        ),
                      ),
                    if (busy)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _t(
                            context,
                            '処理が終わるまで、この画面を開いたままお待ちください。',
                            'Keep this screen open until processing finishes.',
                          ),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    for (var i = 0; i < batch.jobs.length; i++)
                      _job(batch.jobs[i], i),
                    if (!busy &&
                        batch.jobs.any((j) => j.phase == BulkLabelPhase.queued))
                      FilledButton(
                        onPressed: () => _run(batch.run),
                        child: Text(
                          _t(context, '未完了の写真から再開', 'Resume unfinished photos'),
                        ),
                      ),
                    if (!busy &&
                        batch.jobs.any(
                          (j) =>
                              j.phase == BulkLabelPhase.done &&
                              !j.awardPresented,
                        ))
                      OutlinedButton(
                        onPressed: () => _run(() async {}),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        child: Text(
                          _t(context, '酒印を確認する', 'Collect your stamps'),
                        ),
                      ),
                    if (!busy &&
                        batch.jobs.every(
                          (j) =>
                              j.phase == BulkLabelPhase.done ||
                              j.phase == BulkLabelPhase.skipped,
                        ))
                      OutlinedButton(
                        onPressed: _newBatch,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        child: Text(
                          _t(context, '新しい一括解析', 'Start another batch'),
                        ),
                      ),
                  ],
                ],
              ),
      ),
    );
  }
}
