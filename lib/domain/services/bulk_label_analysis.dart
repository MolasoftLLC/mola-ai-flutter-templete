import 'dart:io';
import 'package:flutter/foundation.dart';
import '../eintities/sake_label_scan.dart';
import '../repository/sake_scan_repository.dart';
import '../eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';

enum BulkLabelPhase {
  queued,
  identifying,
  needsSelection,
  confirming,
  registering,
  done,
  failed,
  skipped,
}

class BulkLabelJob {
  BulkLabelJob({
    required this.savedId,
    required this.imagePath,
    this.phase = BulkLabelPhase.queued,
    this.sake,
    this.awardPresented = false,
  });
  final String savedId;
  String imagePath;
  BulkLabelPhase phase;
  Sake? sake;
  List<SakeScanCandidate> candidates = [];
  Object? error;
  bool awardPresented;
  Map<String, dynamic> toJson() => {
    'savedId': savedId,
    'imagePath': imagePath,
    'phase': phase.name,
    'sake': sake?.toJson(),
    'awardPresented': awardPresented,
  };
  factory BulkLabelJob.fromJson(Map<String, dynamic> json) => BulkLabelJob(
    savedId: json['savedId'] as String,
    imagePath: json['imagePath'] as String,
    phase: json['phase'] == 'done'
        ? BulkLabelPhase.done
        : json['phase'] == 'skipped'
        ? BulkLabelPhase.skipped
        : BulkLabelPhase.queued,
    sake: json['sake'] is Map
        ? Sake.fromJson(Map<String, dynamic>.from(json['sake']))
        : null,
    awardPresented: json['awardPresented'] == true,
  );
}

abstract interface class BulkLabelProcessor {
  Future<List<SakeScanCandidate>> identify(BulkLabelJob job);
  Future<Sake> confirm(BulkLabelJob job, SakeScanCandidate candidate);
  Future<Sake> register(BulkLabelJob job, Sake sake, DrinkingPlace place);
  void dispose();
}

/// One immutable venue and explicit publication agreement for the whole batch.
/// Each savedId is allocated before side effects; retries reuse that record.
class BulkLabelAnalysis extends ChangeNotifier {
  BulkLabelAnalysis({
    required this.ownerId,
    required this.place,
    required bool publishAgreed,
    required List<BulkLabelJob> jobs,
    required this.processor,
    required this.currentOwner,
    required this.checkpoint,
  }) : jobs = List.unmodifiable(jobs) {
    if (ownerId.trim().isEmpty ||
        !publishAgreed ||
        (place.providerPlaceId?.trim().isEmpty ?? true) ||
        jobs.isEmpty ||
        jobs.length > 10 ||
        jobs.map((j) => j.savedId).toSet().length != jobs.length ||
        jobs.any(
          (j) =>
              j.savedId.isEmpty ||
              j.imagePath.isEmpty ||
              (j.sake != null &&
                  (j.sake!.savedId != j.savedId ||
                      (j.sake!.sakeId ?? 0) <= 0)) ||
              (j.phase == BulkLabelPhase.done && j.sake == null),
        )) {
      throw ArgumentError(
        'A batch requires 1–10 photos, one venue and publication agreement',
      );
    }
  }
  final String ownerId;
  final DrinkingPlace place;
  final List<BulkLabelJob> jobs;
  final BulkLabelProcessor processor;
  final String? Function() currentOwner;
  final Future<void> Function() checkpoint;
  bool running = false;
  bool stopRequested = false;
  void requestStop() {
    if (running) {
      stopRequested = true;
      _notify();
    }
  }

  bool _disposed = false;
  bool get ownsBatch => !_disposed && currentOwner() == ownerId;
  void _guard() {
    if (!ownsBatch) {
      throw StateError('Account changed');
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  int get completed => jobs.where((j) => j.phase == BulkLabelPhase.done).length;
  Future<void> _save() async {
    _guard();
    await checkpoint();
    _guard();
    _notify();
  }

  static bool canAutomaticallySelect(List<SakeScanCandidate> candidates) {
    if (candidates.isEmpty || candidates.first.isExplicitlyNonSake) {
      return false;
    }
    if (candidates.length == 1) {
      return true;
    }
    final first = candidates.first.confidence ?? 0;
    final second = candidates[1].confidence ?? 0;
    return first >= .9 && first - second >= .1;
  }

  Future<void> run() async {
    if (running || !ownsBatch) {
      return;
    }
    running = true;
    stopRequested = false;
    _notify();
    try {
      for (final job
          in jobs.where((j) => j.phase == BulkLabelPhase.queued).toList()) {
        if (!ownsBatch || stopRequested) {
          break;
        }
        await _process(job);
      }
    } finally {
      running = false;
      _notify();
    }
  }

  Future<void> retry(BulkLabelJob job) async {
    if (running || !ownsBatch || job.phase == BulkLabelPhase.done) {
      return;
    }
    job.phase = BulkLabelPhase.queued;
    job.error = null;
    await _save();
    await run();
  }

  Future<void> replacePhoto(BulkLabelJob job, String path) async {
    if (running ||
        !ownsBatch ||
        job.sake != null ||
        job.phase == BulkLabelPhase.done) {
      return;
    }
    job.imagePath = path;
    job.candidates = [];
    job.error = null;
    job.phase = BulkLabelPhase.queued;
    await _save();
  }

  Future<void> skip(BulkLabelJob job) async {
    if (running || !ownsBatch || job.phase == BulkLabelPhase.done) {
      return;
    }
    job.phase = BulkLabelPhase.skipped;
    await _save();
  }

  Future<void> choose(BulkLabelJob job, SakeScanCandidate candidate) async {
    if (running ||
        !ownsBatch ||
        job.phase != BulkLabelPhase.needsSelection ||
        !job.candidates.contains(candidate) ||
        candidate.isExplicitlyNonSake) {
      return;
    }
    running = true;
    _notify();
    try {
      await _process(job, selected: candidate);
    } finally {
      running = false;
      _notify();
    }
  }

  Future<void> _process(BulkLabelJob job, {SakeScanCandidate? selected}) async {
    try {
      _guard();
      if (job.sake == null) {
        if (selected == null) {
          job.phase = BulkLabelPhase.identifying;
          await _save();
          if (!await File(job.imagePath).exists()) {
            throw StateError('Photo unavailable');
          }
          job.candidates = await processor.identify(job);
          _guard();
          if (job.candidates.isNotEmpty &&
              job.candidates.every((c) => c.isExplicitlyNonSake)) {
            throw StateError('Not sake');
          }
          if (!canAutomaticallySelect(job.candidates)) {
            if (job.candidates.isEmpty) {
              throw StateError('No candidate');
            }
            job.phase = BulkLabelPhase.needsSelection;
            await _save();
            return;
          }
          selected = job.candidates.first;
        }
        if (selected.isExplicitlyNonSake) {
          throw StateError('Not sake');
        }
        job.phase = BulkLabelPhase.confirming;
        await _save();
        job.sake = await processor.confirm(job, selected);
        _guard();
        if (job.sake!.savedId != job.savedId || (job.sake!.sakeId ?? 0) <= 0) {
          throw StateError('Invalid saved record');
        }
        await _save();
      }
      job.phase = BulkLabelPhase.registering;
      await _save();
      job.sake = await processor.register(job, job.sake!, place);
      _guard();
      job.phase = BulkLabelPhase.done;
      job.error = null;
      await _save();
    } catch (error) {
      if (!ownsBatch) {
        return;
      }
      job.phase = BulkLabelPhase.failed;
      job.error = error;
      if (error is SakeScanException &&
          [
            SakeScanErrorKind.dailyLimit,
            SakeScanErrorKind.rateLimited,
            SakeScanErrorKind.savedLimit,
            SakeScanErrorKind.analysisBusy,
          ].contains(error.kind)) {
        stopRequested = true;
      }
      await _save();
    }
  }

  /// Await every presentation; no overlapping stamp sheets or repeated jobs.
  Future<void> playAwards(Future<void> Function(Sake) present) async {
    if (running || !ownsBatch) {
      return;
    }
    running = true;
    _notify();
    try {
      for (final job
          in jobs
              .where((j) => j.phase == BulkLabelPhase.done && !j.awardPresented)
              .toList()) {
        _guard();
        await present(job.sake!);
        _guard();
        job.awardPresented = true;
        await _save();
      }
    } finally {
      running = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    processor.dispose();
    super.dispose();
  }
}
