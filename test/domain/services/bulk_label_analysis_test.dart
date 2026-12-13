import 'dart:io';
import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mola_gemini_flutter_template/domain/services/bulk_label_analysis.dart';
import 'package:mola_gemini_flutter_template/domain/repository/sake_scan_repository.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/sake_label_scan.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';

const venue = DrinkingPlace(providerPlaceId: 'one-venue', displayName: '共通の店');
const candidate = SakeScanCandidate(sakeId: 1, name: '酒', confidence: .95);

class Processor implements BulkLabelProcessor {
  List<SakeScanCandidate> candidates = [candidate];
  final identified = <String>[],
      confirmed = <String>[],
      posted = <String>[],
      venues = <DrinkingPlace>[];
  Future<void> Function()? identifying;
  int failures = 0;
  Future<List<SakeScanCandidate>> Function(BulkLabelJob)? identifyJob;
  @override
  Future<List<SakeScanCandidate>> identify(BulkLabelJob job) async {
    identified.add(job.savedId);
    if (identifyJob != null) return identifyJob!(job);
    await identifying?.call();
    return candidates;
  }

  @override
  Future<Sake> confirm(BulkLabelJob job, SakeScanCandidate c) async {
    confirmed.add(job.savedId);
    return Sake(
      savedId: job.savedId,
      sakeId: c.sakeId,
      name: c.name,
      isPublic: false,
    );
  }

  @override
  Future<Sake> register(BulkLabelJob job, Sake s, DrinkingPlace place) async {
    if (failures > 0) {
      failures--;
      throw StateError('offline');
    }
    posted.add(job.savedId);
    venues.add(place);
    return s.copyWith(isPublic: true, drinkingPlace: place);
  }

  @override
  void dispose() {}
}

void main() {
  late Directory dir;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('bulk-test');
    await File('${dir.path}/photo.jpg').writeAsBytes([1]);
  });
  tearDown(() async => dir.delete(recursive: true));
  List<BulkLabelJob> jobs(int n) => List.generate(
    n,
    (i) => BulkLabelJob(savedId: 'job-$i', imagePath: '${dir.path}/photo.jpg'),
  );
  BulkLabelAnalysis batch(
    Processor p,
    List<BulkLabelJob> j, {
    String? Function()? owner,
    bool agreed = true,
    DrinkingPlace place = venue,
    Future<void> Function()? persist,
  }) => BulkLabelAnalysis(
    ownerId: 'owner',
    place: place,
    publishAgreed: agreed,
    jobs: j,
    processor: p,
    currentOwner: owner ?? () => 'owner',
    checkpoint: persist ?? () async {},
  );
  test(
    'requires one shared venue, agreement and 1–10 photos before any work',
    () {
      final p = Processor();
      expect(() => batch(p, jobs(0)), throwsArgumentError);
      expect(() => batch(p, jobs(11)), throwsArgumentError);
      expect(() => batch(p, jobs(1), agreed: false), throwsArgumentError);
      expect(
        () => batch(
          p,
          jobs(1),
          place: const DrinkingPlace(displayName: 'text only'),
        ),
        throwsArgumentError,
      );
      expect(p.identified, isEmpty);
    },
  );
  test('ten photos post once each to exactly one immutable venue', () async {
    final p = Processor(), j = jobs(10);
    final b = batch(p, j);
    addTearDown(b.dispose);
    await Future.wait([b.run(), b.run()]);
    expect(b.completed, 10);
    expect(p.confirmed.length, 10);
    expect(p.posted.toSet().length, 10);
    expect(p.venues, everyElement(same(venue)));
    await b.run();
    expect(p.posted.length, 10);
  });
  test(
    'ambiguous photos wait for selection while other photos remain available',
    () async {
      final p = Processor()
        ..candidates = [
          candidate,
          const SakeScanCandidate(sakeId: 2, name: '別のお酒', confidence: .94),
        ];
      final j = jobs(1);
      final b = batch(p, j);
      addTearDown(b.dispose);
      await b.run();
      expect(j.single.phase, BulkLabelPhase.needsSelection);
      expect(p.posted, isEmpty);
      await b.choose(j.single, p.candidates[1]);
      expect(j.single.sake!.sakeId, 2);
      expect(p.posted.length, 1);
      await b.choose(j.single, p.candidates[0]);
      expect(p.posted.length, 1);
    },
  );
  for (final pause in [false, true]) {
    test(
      'choice remains tappable and serialized during another scan; pause=$pause',
      () async {
        final started = Completer<void>(), release = Completer<void>();
        const alternative = SakeScanCandidate(
          sakeId: 2,
          name: '選んだお酒',
          confidence: .94,
        );
        final p = Processor();
        p.identifyJob = (job) async {
          if (job.savedId == 'job-0') return [candidate, alternative];
          if (job.savedId == 'job-1') {
            started.complete();
            await release.future;
          }
          return [candidate];
        };
        final j = jobs(3);
        final controller = batch(p, j);
        addTearDown(controller.dispose);
        final work = controller.run();
        await started.future;
        expect(controller.running, isTrue);
        expect(controller.canChoose(j[0]), isTrue);
        await controller.choose(j[0], alternative);
        await controller.choose(
          j[0],
          candidate,
        ); // Repeated taps cannot overwrite or duplicate.
        expect(controller.hasQueuedSelection(j[0]), isTrue);
        expect(j[0].phase, BulkLabelPhase.queued);
        expect(p.confirmed, isEmpty);
        if (pause) controller.requestStop();
        release.complete();
        await work;
        if (pause) {
          expect(p.posted, ['job-1']);
          expect(j[0].phase, BulkLabelPhase.queued);
          await controller.run();
        }
        expect(p.posted, ['job-1', 'job-0', 'job-2']);
        expect(j[0].sake!.sakeId, 2);
        expect(p.identified.where((id) => id == 'job-0').length, 1);
        expect(controller.completed, 3);
      },
    );
  }
  test(
    'register retry reuses confirmed record and preserves completed photos',
    () async {
      final p = Processor()..failures = 1;
      final j = jobs(2);
      final b = batch(p, j);
      addTearDown(b.dispose);
      await b.run();
      expect(j[0].phase, BulkLabelPhase.failed);
      expect(j[1].phase, BulkLabelPhase.done);
      await b.retry(j[0]);
      expect(b.completed, 2);
      expect(p.identified.length, 2);
      expect(p.confirmed.length, 2);
      expect(p.posted.toSet(), {'job-0', 'job-1'});
    },
  );
  test(
    'restored registration resumes the savedId without another identification',
    () async {
      final job = BulkLabelJob(
        savedId: 'stable',
        imagePath: '${dir.path}/photo.jpg',
        phase: BulkLabelPhase.registering,
        sake: const Sake(savedId: 'stable', sakeId: 1),
      );
      final restored = BulkLabelJob.fromJson(job.toJson());
      final p = Processor(), b = batch(p, [restored]);
      addTearDown(b.dispose);
      await b.run();
      expect(p.identified, isEmpty);
      expect(p.confirmed, isEmpty);
      expect(p.posted, ['stable']);
    },
  );
  test('account changes prevent confirmation and public writes', () async {
    String? owner = 'owner';
    final p = Processor()
      ..identifying = () async {
        owner = 'other';
      };
    final b = batch(p, jobs(1), owner: () => owner);
    addTearDown(b.dispose);
    await b.run();
    expect(p.confirmed, isEmpty);
    expect(p.posted, isEmpty);
  });
  test(
    'stamp presentations are awaited serially, only after publication, and never replayed',
    () async {
      final p = Processor(), j = jobs(3);
      final b = batch(p, j);
      addTearDown(b.dispose);
      await b.run();
      var active = 0, max = 0;
      final seen = <String>[];
      Future<void> present(Sake sake) async {
        expect(p.posted.length, 3);
        active++;
        if (active > max) max = active;
        await Future<void>.delayed(const Duration(milliseconds: 1));
        seen.add(sake.savedId!);
        active--;
      }

      await Future.wait([b.playAwards(present), b.playAwards(present)]);
      await b.playAwards(present);
      expect(max, 1);
      expect(seen, ['job-0', 'job-1', 'job-2']);
    },
  );
  test(
    'daily quota pauses remaining photos without futile repeat requests',
    () async {
      final p = Processor()
        ..identifying = () async {
          throw const SakeScanException(
            kind: SakeScanErrorKind.dailyLimit,
            message: 'limit',
          );
        };
      final j = jobs(3);
      final b = batch(p, j);
      addTearDown(b.dispose);
      await b.run();
      expect(p.identified.length, 1);
      expect(j[1].phase, BulkLabelPhase.queued);
      expect(p.posted, isEmpty);
    },
  );
  test(
    'stopping waits for the current photo and resume leaves posted photos alone',
    () async {
      final p = Processor(), j = jobs(3);
      late BulkLabelAnalysis b;
      b = batch(p, j);
      addTearDown(b.dispose);
      p.identifying = () async {
        b.requestStop();
      };
      await b.run();
      expect(p.posted, ['job-0']);
      expect(j[1].phase, BulkLabelPhase.queued);
      p.identifying = null;
      await b.run();
      expect(p.posted, ['job-0', 'job-1', 'job-2']);
    },
  );
  test(
    'replacing an unconfirmed failed photo checkpoints before resuming',
    () async {
      final p = Processor(), j = jobs(1);
      final b = batch(p, j);
      addTearDown(b.dispose);
      final file = await File('${dir.path}/replacement.jpg').writeAsBytes([2]);
      j.single.phase = BulkLabelPhase.failed;
      await b.replacePhoto(j.single, file.path);
      expect(j.single.imagePath, file.path);
      await b.run();
      expect(b.completed, 1);
      await b.replacePhoto(j.single, 'other');
      expect(j.single.imagePath, file.path);
    },
  );
  test(
    'queued manual choice survives restart without silently choosing a different sake',
    () async {
      const selected = SakeScanCandidate(
        sakeId: 2,
        name: '指定したお酒',
        candidateSource: 'master',
      );
      final job = BulkLabelJob(
        savedId: 'restore-choice',
        imagePath: '${dir.path}/photo.jpg',
        selectedCandidate: selected,
      );
      final restored = BulkLabelJob.fromJson(job.toJson());
      expect(restored.selectedCandidate!.sakeId, 2);
      final p = Processor();
      final b = batch(p, [restored]);
      addTearDown(b.dispose);
      await b.run();
      expect(restored.sake!.sakeId, 2);
      expect(p.identified, isEmpty);
      expect(p.posted, ['restore-choice']);
    },
  );
  test('skip remains skipped after restore and never posts', () async {
    final p = Processor(), j = jobs(1);
    final b = batch(p, j);
    addTearDown(b.dispose);
    await b.skip(j.single);
    await b.run();
    expect(p.posted, isEmpty);
    expect(
      BulkLabelJob.fromJson(j.single.toJson()).phase,
      BulkLabelPhase.skipped,
    );
  });
}
