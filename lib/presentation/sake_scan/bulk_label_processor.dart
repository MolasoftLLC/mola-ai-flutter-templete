import '../../common/analytics/app_analytics.dart';
import 'dart:io';
import '../../domain/eintities/sake_label_scan.dart';
import '../../domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import '../../domain/notifier/saved_sake/saved_sake_notifier.dart';
import '../../domain/repository/sake_scan_repository.dart';
import '../../domain/repository/place_map_repository.dart';
import '../../domain/services/sake_scan_services.dart';
import '../../domain/services/bulk_label_analysis.dart';
import 'sake_scan_notifier.dart';

class DefaultBulkLabelProcessor implements BulkLabelProcessor {
  DefaultBulkLabelProcessor({
    required this.saved,
    required this.repository,
    required this.analysis,
    required this.places,
    required this.isOwner,
  });
  final SavedSakeNotifier saved;
  final SakeScanRepository repository;
  final SakeScanAnalysisService analysis;
  final PlaceMapRepository places;
  final bool Function() isOwner;
  final _scanners = <String, SakeScanNotifier>{};
  void _guard() {
    if (!isOwner()) {
      throw StateError('Account changed');
    }
  }

  Sake? _existing(String id) =>
      saved.savedSakes.where((s) => s.savedId == id).firstOrNull;

  @override
  Future<List<SakeScanCandidate>> identify(BulkLabelJob job) async {
    _guard();
    final existing = _existing(job.savedId);
    if (existing != null && (existing.sakeId ?? 0) > 0) {
      return [
        SakeScanCandidate(
          sakeId: existing.sakeId!,
          name: existing.name ?? '',
          type: existing.type,
          brewery: existing.brewery,
        ),
      ];
    }
    _scanners.remove(job.savedId)?.dispose();
    final scanner = SakeScanNotifier(
      analysisMode: AnalysisMode.bulkLabel,
      scanRepository: repository,
      analysisService: analysis,
      persistenceService: _BulkPersistence(saved, job.savedId, _guard),
    );
    _scanners[job.savedId] = scanner;
    scanner.setShareToTimeline(false);
    await scanner.submitFront(File(job.imagePath));
    _guard();
    var state = scanner.currentState;
    if (state.error != null) {
      throw state.error!;
    }
    if (state.status == SakeScanViewStatus.nonSake) {
      throw StateError('Not sake');
    }
    if (state.candidates.isEmpty) {
      await scanner.identifyFallbackCandidates();
      _guard();
      state = scanner.currentState;
    }
    if (state.error != null) {
      throw state.error!;
    }
    return state.candidates;
  }

  @override
  Future<Sake> confirm(BulkLabelJob job, SakeScanCandidate candidate) async {
    _guard();
    final existing = _existing(job.savedId);
    if (existing != null && (existing.sakeId ?? 0) > 0) {
      return _finishDetails(existing);
    }
    if (_scanners[job.savedId] == null) {
      // A persisted choice needs a fresh recognition session after app restart.
      // Revalidate exactly that product; never substitute the new top result.
      await identify(job);
      _guard();
    }
    final scanner = _scanners[job.savedId];
    if (scanner == null) throw StateError('Scan expired');
    final index = scanner.currentState.candidates.indexWhere(
      (current) =>
          identical(current, candidate) ||
          (candidate.isRegisteredProduct &&
              current.isRegisteredProduct &&
              current.sakeId == candidate.sakeId) ||
          (candidate.candidateKey != null &&
              current.candidateSource == candidate.candidateSource &&
              current.candidateKey == candidate.candidateKey),
    );
    if (index < 0) {
      throw StateError('Candidate unavailable');
    }
    scanner.selectCandidate(index);
    await scanner.confirmCandidate();
    _guard();
    if (scanner.currentState.error != null) {
      throw scanner.currentState.error!;
    }
    final sake = scanner.currentState.savedSake;
    if (sake == null) {
      throw StateError('Record unavailable');
    }
    return _finishDetails(_existing(job.savedId) ?? sake);
  }

  Future<Sake> _finishDetails(Sake sake) async {
    if (repository is! LensDetailAnalysisRepository) {
      return sake;
    }
    _guard();
    final overview = await repository.fetchOverview(sake.sakeId!);
    _guard();
    final status = overview.lensDetailAnalysisStatus;
    if (status == null) {
      return sake;
    }
    if (status == 'completed') {
      return _storeDetails(sake, overview);
    }
    final details = repository as LensDetailAnalysisRepository;
    var state = await details.startLensDetailAnalysis(
      sake.sakeId!,
      retry: status == 'failed' || status == 'partial',
    );
    _guard();
    final deadline = DateTime.now().add(const Duration(seconds: 120));
    while (state == 'running' || state == 'idle') {
      if (DateTime.now().isAfter(deadline)) {
        throw const SakeScanException(
          kind: SakeScanErrorKind.timeout,
          message: 'Detail analysis is still running',
        );
      }
      await Future<void>.delayed(const Duration(seconds: 2));
      _guard();
      state = await details.fetchLensDetailAnalysisStatus(sake.sakeId!);
      _guard();
    }
    if (state != 'completed') {
      throw const SakeScanException(
        kind: SakeScanErrorKind.aiAnalysis,
        message: 'Detail analysis did not complete',
      );
    }
    final completed = await repository.fetchOverview(sake.sakeId!);
    _guard();
    return _storeDetails(sake, completed);
  }

  Future<Sake> _storeDetails(Sake sake, SakeOverview completed) async {
    _guard();
    await saved.updateSavedSakeWithInfo(
      sake.savedId!,
      completed.sake.copyWith(
        savedId: sake.savedId,
        imagePaths: sake.imagePaths,
        isPublic: false,
      ),
    );
    _guard();
    return _existing(sake.savedId!) ?? sake;
  }

  @override
  Future<Sake> register(
    BulkLabelJob job,
    Sake sake,
    DrinkingPlace place,
  ) async {
    _guard();
    final synced = await saved.syncSavedSakeToServer(job.savedId, force: true);
    _guard();
    if (synced == null) {
      throw StateError('Sync failed');
    }
    final result = await places.savePlace(savedId: job.savedId, place: place);
    _guard();
    if (result == null || result.drinkingPlace.venueId?.isNotEmpty != true) {
      throw StateError('Place registration failed');
    }
    await saved.setSavedSakePlace(job.savedId, result.drinkingPlace);
    _guard();
    final posted = await saved.updateTimelineVisibility(
      savedId: job.savedId,
      isPublic: true,
    );
    _guard();
    if (!posted) {
      throw StateError('Publication failed');
    }
    return _existing(job.savedId) ??
        sake.copyWith(
          drinkingPlace: result.drinkingPlace,
          place: place.displayName,
          isPublic: true,
        );
  }

  @override
  void dispose() {
    for (final scanner in _scanners.values) {
      scanner.dispose();
    }
    _scanners.clear();
  }
}

/// Photo files already belong to the durable batch. Keep records private until
/// the venue has been attached, and reuse the preallocated ID after interruption.
class _BulkPersistence implements SakeScanPersistenceService {
  _BulkPersistence(this.saved, this.savedId, this.guard);
  final SavedSakeNotifier saved;
  final String savedId;
  final void Function() guard;
  Sake? get existing =>
      saved.savedSakes.where((s) => s.savedId == savedId).firstOrNull;
  @override
  Future<Sake> saveInitial(
    Sake sake,
    File primaryImage, {
    File? secondaryImage,
    required bool isPublic,
  }) async {
    guard();
    if (existing != null) {
      return existing!;
    }
    final draft = sake.copyWith(
      savedId: savedId,
      imagePaths: [primaryImage.path],
      isPublic: false,
      syncStatus: SavedSakeSyncStatus.localOnly,
    );
    await saved.addSavedSake(draft);
    guard();
    await saved.syncSavedSakeToServer(
      savedId,
      startOnly: true,
      publicLabelContribution: true,
    );
    guard();
    return existing ?? draft;
  }

  @override
  Future<Sake> saveCompleted(
    Sake initial,
    Sake completed,
    File image, {
    required bool isPublic,
  }) async {
    guard();
    final updated = completed.copyWith(
      savedId: savedId,
      imagePaths: existing?.imagePaths ?? [image.path],
      isPublic: false,
    );
    await saved.updateSavedSakeWithInfo(savedId, updated);
    guard();
    return existing ?? updated;
  }
}
