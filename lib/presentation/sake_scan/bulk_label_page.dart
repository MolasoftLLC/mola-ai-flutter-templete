import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../common/analytics/app_analytics.dart';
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
import 'bulk_scan_style.dart';
import '../menu_search/widgets/menu_photo_style.dart';
import 'bulk_label_job_card.dart';
import '../sake_map/sake_master_detail_page.dart';
import 'bulk_label_candidates.dart';
import '../my_page/widgets/place_picker_sheet.dart';
import '../new_home/widgets/sake_stamp_awards.dart';
import 'bulk_label_processor.dart';

String _t(BuildContext c, String ja, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : ja;

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel(this.text, {this.ellipsize = false});
  final bool ellipsize;
  final String text;
  @override
  Widget build(BuildContext context) => ellipsize
      ? Text(
          text,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
        )
      : FittedBox(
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
      OutlinedButton.icon(
        key: const Key('bulk-pick-images'),
        style: BulkScanStyle.secondary,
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
        style: BulkScanStyle.secondary,
        onPressed: busy ? null : onPlace,
        icon: const Icon(Icons.place_outlined),
        label: _ButtonLabel(
          place?.displayName ?? _t(context, '場所を選ぶ', 'Choose a place'),
          ellipsize: true,
        ),
      ),
      const SizedBox(height: 12),
      Material(
        color: Colors.transparent,
        child: CheckboxListTile(
          key: const Key('bulk-publication-agreement'),
          contentPadding: EdgeInsets.zero,
          value: agreed,
          onChanged: busy ? null : (v) => onAgree(v == true),
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            _t(context, '写真と場所を公開して投稿', 'Post photos and place publicly'),
          ),
        ),
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
        key: const Key('bulk-start'),
        style: BulkScanStyle.primary,
        onPressed:
            !busy &&
                imageCount > 0 &&
                imageCount <= 10 &&
                place?.providerPlaceId?.isNotEmpty == true &&
                agreed
            ? onStart
            : null,
        icon: const Icon(Icons.document_scanner_outlined),
        label: _ButtonLabel(_t(context, '解析する', 'Analyze')),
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
  DrinkingPlace? _place;
  bool _agreed = false, _loading = true, _preparing = false;
  String? _error;
  late final String _owner;
  late final String _storageKey;
  BulkLabelAnalysis? _batch;
  SakeStampAwardSession? _awards;
  bool get _owns =>
      mounted && context.read<AuthRepository>().currentUser?.uid == _owner;
  @override
  void initState() {
    super.initState();
    _owner = context.read<AuthRepository>().currentUser?.uid ?? '';
    _storageKey = 'bulk_label_batch_v1:${sha256.convert(utf8.encode(_owner))}';
    Future.microtask(_freshSession);
  }

  void _changed() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _freshSession() async {
    // Every entry starts fresh. Retire only the old batch preference; saved
    // sake, posted records, venues and their photos are owned by their stores.
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_owns) await prefs.remove(_storageKey);
    } catch (_) {
      // Cleanup failure must not restore an old session or block a new scan.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
    if (!_owns) throw StateError('Account changed');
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
            '止まりました。再試行してください。',
            'Stopped. Please retry.',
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
    });
  }

  @override
  void dispose() {
    _batch?.removeListener(_changed);
    _batch?.dispose();
    super.dispose();
  }

  String _status(BulkLabelJob job) => switch (job.phase) {
    BulkLabelPhase.skipped => _t(context, 'スキップ済み', 'Skipped'),
    BulkLabelPhase.queued =>
      _batch?.hasQueuedSelection(job) == true
          ? _t(context, '選択済み', 'Selected')
          : _t(
              context,
              _batch?.running == true ? '順番待ち' : '解析前',
              _batch?.running == true ? 'In queue' : 'Ready',
            ),
    BulkLabelPhase.identifying => _t(context, '解析中…', 'Matching label…'),
    BulkLabelPhase.needsSelection => _t(context, 'お酒を選ぶ', 'Choose sake'),
    BulkLabelPhase.confirming => _t(context, '確認中…', 'Confirming sake…'),
    BulkLabelPhase.registering => _t(context, '投稿中…', 'Posting…'),
    BulkLabelPhase.done => _t(context, '投稿済み', 'Posted'),
    BulkLabelPhase.failed => _failureText(job.error),
  };
  String _failureText(Object? error) {
    if (error is SakeScanException) {
      return switch (error.kind) {
        SakeScanErrorKind.faceDetected => _t(
          context,
          '顔が写っています。写真を変更してください。',
          'Face detected. Change the photo.',
        ),
        SakeScanErrorKind.dailyLimit => _t(
          context,
          '本日の解析上限です。',
          'Today’s scan limit reached.',
        ),
        SakeScanErrorKind.savedLimit => _t(
          context,
          '保存上限です。保存を減らしてください。',
          'Saved sake limit reached. Remove a saved sake.',
        ),
        SakeScanErrorKind.rateLimited || SakeScanErrorKind.analysisBusy => _t(
          context,
          '混み合っています。後で再試行してください。',
          'Busy. Please retry later.',
        ),
        _ => _t(context, '解析できませんでした。', 'Could not analyze this photo.'),
      };
    }
    if (error is StateError && error.message == 'Not sake') {
      return _t(context, '日本酒ではありません。', 'This is not sake.');
    }
    return _t(context, '解析できませんでした。', 'Could not analyze this photo.');
  }

  void _openDetails(Sake sake) {
    if ((sake.sakeId ?? 0) <= 0) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SakeMasterDetailPage(
          venueSake: VenueSake(
            sakeId: sake.sakeId,
            name: sake.name ?? '',
            type: sake.type,
            recordCount: 0,
            primaryImageUrl: sake.primaryImageUrl,
            thumbnailImageUrl: sake.thumbnailImageUrl,
          ),
        ),
      ),
    );
  }

  Widget _job(BulkLabelJob job, int index) {
    final batch = _batch!;
    return BulkLabelJobCard(
      job: job,
      index: index,
      status: _status(job),
      running: batch.running,
      hasQueuedSelection: batch.hasQueuedSelection(job),
      onResume: () => _run(batch.run),
      onRetry: () => _run(() => batch.retry(job)),
      onSkip: () => batch.skip(job),
      onOpenDetails: () {
        if (job.sake != null) _openDetails(job.sake!);
      },
      onReplacePhoto:
          !batch.running &&
              job.phase == BulkLabelPhase.failed &&
              job.sake == null &&
              !context.read<SavedSakeNotifier>().savedSakes.any(
                (s) => s.savedId == job.savedId,
              )
          ? () => _replacePhoto(job)
          : null,
      candidateChoices: job.phase == BulkLabelPhase.needsSelection
          ? BulkLabelCandidates(
              candidates: job.candidates,
              enabled: batch.canChoose(job),
              onSelected: (candidate) =>
                  _run(() => batch.choose(job, candidate)),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeOwner = context.watch<AuthState?>()?.user?.uid;
    final batch = _batch;
    final busy = _preparing || batch?.running == true;
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: Theme.of(context).colorScheme.copyWith(
          primary: BulkScanStyle.ink,
          secondary: BulkScanStyle.ink,
          surface: Colors.white,
          onPrimary: Colors.white,
          onSurface: BulkScanStyle.ink,
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: BulkScanStyle.accent,
        ),
      ),
      child: PopScope(
        canPop: !busy,
        child: Scaffold(
          backgroundColor: BulkScanStyle.canvas,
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
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    if (batch == null) ...[
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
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
                                      : () =>
                                            setState(() => _photos.removeAt(i)),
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
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _t(
                          context,
                          '${batch.completed} / ${batch.jobs.length}',
                          '${batch.completed} / ${batch.jobs.length}',
                        ),
                        style: const TextStyle(color: BulkScanStyle.muted),
                      ),
                      if (busy) ...[
                        const SizedBox(height: 12),
                        const LinearProgressIndicator(),
                      ],
                      if (batch.running &&
                          batch.jobs.any(
                            (j) => j.phase == BulkLabelPhase.queued,
                          ))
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
                              batch.stopRequested ? '停止中' : '停止',
                              batch.stopRequested ? 'Stopping' : 'Stop',
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      for (var i = 0; i < batch.jobs.length; i++)
                        _job(batch.jobs[i], i),
                      if (!busy &&
                          batch.jobs.any(
                            (j) => j.phase == BulkLabelPhase.queued,
                          ))
                        FilledButton(
                          style: BulkScanStyle.primary,
                          onPressed: () => _run(batch.run),
                          child: Text(_t(context, '再開', 'Resume')),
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
                            _t(context, '酒印を見る', 'Collect your stamps'),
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
                            _t(context, '新しい解析', 'Start another batch'),
                          ),
                        ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
