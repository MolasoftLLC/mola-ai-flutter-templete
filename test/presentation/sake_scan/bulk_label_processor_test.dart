import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mola_gemini_flutter_template/common/logger.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/sake_label_scan.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/saved_sake/saved_sake_notifier.dart';
import 'package:mola_gemini_flutter_template/domain/repository/sake_scan_repository.dart';
import 'package:mola_gemini_flutter_template/domain/repository/place_map_repository.dart';
import 'package:mola_gemini_flutter_template/domain/services/sake_scan_services.dart';
import 'package:mola_gemini_flutter_template/domain/services/bulk_label_analysis.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_scan/bulk_label_processor.dart';

class Records implements SavedSakeNotifier {
  final data = <String, Sake>{};
  final events = <String>[];
  int failures = 0;
  @override
  List<Sake> get savedSakes => data.values.toList();
  @override
  Future<String> addSavedSake(Sake s) async {
    expect(s.isPublic, isFalse);
    events.add('private');
    data[s.savedId!] = s;
    return s.savedId!;
  }

  @override
  Future<Sake?> syncSavedSakeToServer(
    String id, {
    bool force = false,
    bool startOnly = false,
    bool publicLabelContribution = false,
  }) async {
    events.add('sync');
    return data[id];
  }

  @override
  Future<void> setSavedSakePlace(String id, DrinkingPlace place) async {
    events.add('place');
    data[id] = data[id]!.copyWith(
      drinkingPlace: place,
      place: place.displayName,
    );
  }

  @override
  Future<bool> updateTimelineVisibility({
    required String savedId,
    required bool isPublic,
    String? timelineComment,
  }) async {
    expect(data[savedId]!.drinkingPlace!.venueId, 'shared-venue');
    events.add('publish');
    if (failures-- > 0) {
      return false;
    }
    data[savedId] = data[savedId]!.copyWith(isPublic: isPublic);
    return true;
  }

  @override
  Future<void> updateSavedSakeWithInfo(String id, Sake sake) async {
    data[id] = sake;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class Scanner implements SakeScanRepository {
  int scans = 0, confirms = 0;
  bool face = false;
  @override
  Future<SakeScanResult> scanFront(File file) async {
    scans++;
    if (face) {
      throw const SakeScanException(
        kind: SakeScanErrorKind.faceDetected,
        message: 'face',
      );
    }
    return const SakeScanResult(
      status: SakeScanApiStatus.candidates,
      scanSessionId: 'session',
      candidates: [
        SakeScanCandidate(sakeId: 51, name: 'テスト 純米', confidence: .95),
      ],
    );
  }

  @override
  Future<SakeScanConfirmation> confirm(String session, int sakeId) async {
    confirms++;
    return SakeScanConfirmation(
      status: SakeScanApiStatus.analysisRequired,
      sakeId: sakeId,
    );
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class LensScanner extends Scanner implements LensDetailAnalysisRepository {
  bool ready = false, fail = true;
  int started = 0;
  final retried = <bool>[];
  @override
  Future<SakeOverview> fetchOverview(int id, {bool trackView = false}) async =>
      SakeOverview.fromJson({
        'sake': {
          'sakeId': id,
          'name': '完成した商品',
          'description': '確認済みの説明',
          'lensDetailAnalysisStatus': ready
              ? 'completed'
              : started > 0
              ? 'failed'
              : 'idle',
        },
      });
  @override
  Future<String> startLensDetailAnalysis(int id, {bool retry = false}) async {
    started++;
    retried.add(retry);
    ready = !fail;
    return ready ? 'completed' : 'failed';
  }

  @override
  Future<String> fetchLensDetailAnalysisStatus(int id) async =>
      ready ? 'completed' : 'failed';
}

class Places implements PlaceMapRepository {
  final ids = <String>[], providers = <String?>[];
  @override
  Future<MapContributionSaveResult?> savePlace({
    required String savedId,
    required DrinkingPlace place,
  }) async {
    ids.add(savedId);
    providers.add(place.providerPlaceId);
    return MapContributionSaveResult(
      drinkingPlace: place.copyWith(
        venueId: 'shared-venue',
        mapPhotoPublic: true,
      ),
      pointsAwarded: 0,
      totalMapContributionPoints: 0,
    );
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class UnusedAnalysis implements SakeScanAnalysisService {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  setUpAll(loggerConfigure);
  late Directory dir;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('bulk-processor');
    await File('${dir.path}/photo.jpg').writeAsBytes([1]);
  });
  tearDown(() async => dir.delete(recursive: true));
  for (final productId in [51, 52]) {
    test(
      'restored choice is revalidated against fresh recognition: $productId',
      () async {
        final records = Records(), scans = Scanner();
        final processor = DefaultBulkLabelProcessor(
          saved: records,
          repository: scans,
          analysis: UnusedAnalysis(),
          places: Places(),
          isOwner: () => true,
        );
        addTearDown(processor.dispose);
        final job = BulkLabelJob(
          savedId: 'restore-choice',
          imagePath: '${dir.path}/photo.jpg',
        );
        final choice = SakeScanCandidate(
          sakeId: productId,
          name: 'Chosen product',
          candidateSource: 'master',
        );
        if (productId == 51) {
          final sake = await processor.confirm(job, choice);
          expect(sake.sakeId, 51);
          expect(scans.confirms, 1);
        } else {
          await expectLater(processor.confirm(job, choice), throwsStateError);
          expect(scans.confirms, 0);
          expect(records.data, isEmpty);
        }
        expect(scans.scans, 1);
      },
    );
  }
  test(
    'each record remains private until its shared venue is registered; retry never duplicates saved record',
    () async {
      final records = Records()..failures = 1;
      final scans = Scanner(), places = Places();
      final processor = DefaultBulkLabelProcessor(
        saved: records,
        repository: scans,
        analysis: UnusedAnalysis(),
        places: places,
        isOwner: () => true,
      );
      final job = BulkLabelJob(
        savedId: 'stable',
        imagePath: '${dir.path}/photo.jpg',
      );
      final batch = BulkLabelAnalysis(
        ownerId: 'owner',
        place: const DrinkingPlace(
          providerPlaceId: 'one-place',
          displayName: '同じ店',
        ),
        publishAgreed: true,
        jobs: [job],
        processor: processor,
        currentOwner: () => 'owner',
        checkpoint: () async {},
      );
      addTearDown(batch.dispose);
      await batch.run();
      expect(job.phase, BulkLabelPhase.failed);
      expect(records.data['stable']!.isPublic, isFalse);
      await batch.retry(job);
      expect(job.phase, BulkLabelPhase.done);
      expect(records.data['stable']!.isPublic, isTrue);
      expect(scans.scans, 1);
      expect(scans.confirms, 1);
      expect(records.events.where((e) => e == 'private').length, 1);
      expect(records.data.length, 1);
      expect(places.ids.toSet(), {'stable'});
      expect(places.providers.toSet(), {'one-place'});
      expect(
        records.events.indexOf('place'),
        lessThan(records.events.indexOf('publish')),
      );
    },
  );
  test(
    'new discoveries finish detail analysis before publication and retry the existing private record',
    () async {
      final records = Records(), scans = LensScanner(), places = Places();
      final processor = DefaultBulkLabelProcessor(
        saved: records,
        repository: scans,
        analysis: UnusedAnalysis(),
        places: places,
        isOwner: () => true,
      );
      final job = BulkLabelJob(
        savedId: 'new-discovery',
        imagePath: '${dir.path}/photo.jpg',
      );
      final batch = BulkLabelAnalysis(
        ownerId: 'owner',
        place: const DrinkingPlace(
          providerPlaceId: 'one-place',
          displayName: '同じ店',
        ),
        publishAgreed: true,
        jobs: [job],
        processor: processor,
        currentOwner: () => 'owner',
        checkpoint: () async {},
      );
      addTearDown(batch.dispose);
      await batch.run();
      expect(job.phase, BulkLabelPhase.failed);
      expect(places.ids, isEmpty);
      expect(records.data['new-discovery']!.isPublic, isFalse);
      scans.fail = false;
      await batch.retry(job);
      expect(job.phase, BulkLabelPhase.done);
      expect(scans.scans, 1);
      expect(scans.confirms, 1);
      expect(scans.retried, [false, true]);
      expect(records.data['new-discovery']!.description, '確認済みの説明');
      expect(records.data['new-discovery']!.isPublic, isTrue);
      expect(records.data.length, 1);
    },
  );
  test('face-detected photos never create, map or publish a record', () async {
    final records = Records(),
        scans = Scanner()..face = true,
        places = Places();
    final processor = DefaultBulkLabelProcessor(
      saved: records,
      repository: scans,
      analysis: UnusedAnalysis(),
      places: places,
      isOwner: () => true,
    );
    final job = BulkLabelJob(
      savedId: 'face',
      imagePath: '${dir.path}/photo.jpg',
    );
    final batch = BulkLabelAnalysis(
      ownerId: 'owner',
      place: const DrinkingPlace(
        providerPlaceId: 'one-place',
        displayName: '同じ店',
      ),
      publishAgreed: true,
      jobs: [job],
      processor: processor,
      currentOwner: () => 'owner',
      checkpoint: () async {},
    );
    addTearDown(batch.dispose);
    await batch.run();
    expect(job.phase, BulkLabelPhase.failed);
    expect(records.data, isEmpty);
    expect(places.ids, isEmpty);
    expect(scans.confirms, 0);
  });
}
