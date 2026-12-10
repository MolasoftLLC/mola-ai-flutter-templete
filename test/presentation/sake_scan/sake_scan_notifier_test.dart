import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:mola_gemini_flutter_template/common/analytics/app_analytics.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:mola_gemini_flutter_template/common/logger.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/sake_label_scan.dart';
import 'package:mola_gemini_flutter_template/domain/repository/sake_scan_repository.dart';
import 'package:mola_gemini_flutter_template/domain/services/sake_scan_services.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_scan/sake_scan_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loggerConfigure);
  final image = File('/tmp/sake_scan_test.jpg');

  group('SakeScanNotifier', () {
    test(
      'diagnostics distinguish network error then close from a user retake without logging photo paths',
      () async {
        SharedPreferences.setMockInitialValues({});
        PackageInfo.setMockInitialValues(
          appName: 'test',
          packageName: 'test',
          version: '5.1.5',
          buildNumber: '223',
          buildSignature: '',
        );
        final analytics = AppAnalytics(
          enabled: true,
          isTest: true,
          identityReader: () => const UsageIdentity.guest(),
          tokenReader: () async => null,
          client: MockClient((_) async => http.Response('{}', 503)),
        );
        await analytics.initialize('example.com');
        final notifier = SakeScanNotifier(
          scanRepository: _FakeScanRepository(
            frontError: const SocketException('private host'),
          ),
          analysisService: _FakeAnalysisService(
            const Sake(name: 'private product'),
          ),
          persistenceService: _FakePersistenceService(),
          analytics: analytics,
        );
        await notifier.submitFront(image);
        notifier.cancelDiagnostics(AnalysisReason.userCancel);
        notifier.dispose();
        await analytics.close();
        final prefs = await SharedPreferences.getInstance();
        final events = prefs
            .getStringList('usage_queue_v1')!
            .map((e) => jsonDecode(e) as Map)
            .where((e) => e['flowId'] != null)
            .toList();
        expect(
          events.where((e) => e['analysisReason'] == 'network'),
          hasLength(1),
        );
        expect(
          events
              .where((e) => e['target'] == 'label_analysis')
              .map((e) => e['kind']),
          ['start', 'cancel'],
        );
        expect(
          events
              .where((e) => e['target'] == 'label_analysis')
              .last['analysisReason'],
          'user_cancel',
        );
        expect(jsonEncode(events), isNot(contains(image.path)));
        expect(jsonEncode(events), isNot(contains('private host')));
      },
    );

    test('候補なしのnon_sake応答でも裏ラベルへ進まず撮影へ戻せる', () async {
      final repository = _FakeScanRepository(
        frontResult: SakeScanResult.fromJson({
          'status': 'non_sake',
          'scanSessionId': 'rejected',
          'candidates': [],
        }),
      );
      final notifier = _buildNotifier(repository);
      await notifier.submitFront(image);
      expect(notifier.currentState.status, SakeScanViewStatus.nonSake);
      expect(notifier.currentState.scanSessionId, isNull);
      expect(await notifier.confirmCandidate(), isNull);
      expect(repository.confirmCalls, 0);
      notifier.retry();
      expect(notifier.currentState.status, SakeScanViewStatus.frontScanning);
      expect(notifier.currentState.frontImage, isNull);
    });

    test('裏ラベル案内から同じ表写真を再照合できる', () async {
      final repository = _FakeScanRepository(
        frontResult: const SakeScanResult(
          status: SakeScanApiStatus.needBackLabel,
          scanSessionId: 'retry_front',
        ),
      );
      final notifier = _buildNotifier(repository);
      await notifier.submitFront(image);
      expect(notifier.currentState.status, SakeScanViewStatus.backScanning);
      await notifier.submitFront(notifier.currentState.frontImage!);
      expect(repository.frontCalls, 2);
      expect(notifier.currentState.frontImage, image);
      expect(notifier.currentState.status, SakeScanViewStatus.backScanning);
      expect(notifier.currentState.isSubmitting, isFalse);
      expect(repository.confirmCalls, 0);
      expect(notifier.currentState.savedSake, isNull);
    });

    test('焼酎は候補確定・保存せず、閉じた後に表ラベルへ戻せる', () async {
      final repository = _FakeScanRepository(
        frontResult: const SakeScanResult(
          status: SakeScanApiStatus.candidates,
          scanSessionId: 'shochu',
          candidates: [
            SakeScanCandidate(
              sakeId: 0,
              name: '健土 蜜滴 the Sun 芋焼酎',
              type: '芋焼酎',
              candidateSource: 'lens_discovery',
              candidateKey: 'sun',
            ),
          ],
        ),
      );
      final notifier = _buildNotifier(repository);
      await notifier.submitFront(image);
      expect(notifier.currentState.status, SakeScanViewStatus.nonSake);
      expect(notifier.currentState.candidates, isEmpty);
      expect(await notifier.confirmCandidate(), isNull);
      expect(repository.selectedDiscoveryKey, isNull);
      expect(notifier.currentState.savedSake, isNull);
      notifier.retry();
      expect(notifier.currentState.status, SakeScanViewStatus.frontScanning);
      expect(notifier.currentState.frontImage, isNull);
      expect(notifier.currentState.scanSessionId, isNull);
    });

    test('日本酒候補は残し、焼酎候補だけを除外する', () async {
      final notifier = _buildNotifier(
        _FakeScanRepository(
          frontResult: const SakeScanResult(
            status: SakeScanApiStatus.candidates,
            scanSessionId: 'mixed',
            candidates: [
              SakeScanCandidate(sakeId: 1, name: '芋焼酎', type: '焼酎'),
              SakeScanCandidate(sakeId: 2, name: '日本酒', type: '純米酒'),
            ],
          ),
        ),
      );
      await notifier.submitFront(image);
      expect(
        notifier.currentState.status,
        SakeScanViewStatus.confirmingCandidate,
      );
      expect(notifier.currentState.selectedCandidate?.sakeId, 2);
      expect(notifier.currentState.candidates, hasLength(1));
    });

    test('蔵元名や参考情報で日本酒を誤除外しない', () {
      expect(
        const SakeScanCandidate(
          sakeId: 1,
          name: 'ウイスキー 樽熟成',
          type: '純米酒',
          brewery: '焼酎酒造',
          labelHint: 'ワインのような香り',
        ).isExplicitlyNonSake,
        isFalse,
      );
      expect(
        const SakeScanCandidate(sakeId: 1, name: '不明なお酒').isExplicitlyNonSake,
        isFalse,
      );
      expect(
        const SakeScanCandidate(
          sakeId: 1,
          name: '商品',
          type: 'ジン',
        ).isExplicitlyNonSake,
        isTrue,
      );
    });

    test('マスターを先に安定整列し、選んだ行のIDと追加候補キーを確定する', () async {
      const discovery = SakeScanCandidate(
        sakeId: 0,
        name: 'W 純米 出羽燦々 無濾過生原酒',
        candidateSource: 'lens_discovery',
        candidateKey: 'isobe',
      );
      final repository = _FakeScanRepository(
        frontResult: const SakeScanResult(
          status: SakeScanApiStatus.candidates,
          scanSessionId: 'w_scan',
          candidates: [
            discovery,
            SakeScanCandidate(
              sakeId: 8488,
              name: 'W 出羽燦々50',
              candidateSource: 'master',
            ),
            SakeScanCandidate(
              sakeId: 0,
              name: 'W 火入れ',
              candidateSource: 'lens_discovery',
              candidateKey: 'fire',
            ),
            SakeScanCandidate(
              sakeId: 8487,
              name: 'W 出羽燦々17度',
              candidateSource: 'master',
            ),
          ],
        ),
      );
      final notifier = _buildNotifier(repository);
      await notifier.submitFront(image);
      expect(notifier.currentState.candidates.map((c) => c.sakeId), [
        8488,
        8487,
        0,
        0,
      ]);
      expect(notifier.currentState.selectedCandidate?.sakeId, 8488);
      await notifier.confirmCandidate();
      expect(repository.confirmedSakeId, 8488);
      expect(repository.selectedDiscoveryKey, isNull);

      final other = _buildNotifier(repository);
      await other.submitFront(image);
      other.selectCandidate(2);
      await other.confirmCandidate();
      expect(repository.selectedDiscoveryKey, 'isobe');
    });

    test('新発見を選択すると仮マスターの正IDで保存しAI解析を呼ばない', () async {
      final repository = _FakeScanRepository(
        frontResult: SakeScanResult.fromJson({
          'status': 'candidates',
          'scanSessionId': 'discovery_scan',
          'candidates': [
            {
              'sakeId': 0,
              'name': '倉本77 奈々露 火入れ',
              'candidateSource': 'lens_discovery',
              'candidateKey': 'lens_pick',
              'sourceUrl': 'https://shop.example/item',
            },
          ],
        }),
      );
      final analysis = _FakeAnalysisService(const Sake(name: 'unused'));
      final persistence = _FakePersistenceService();
      final notifier = _buildNotifier(
        repository,
        analysis: analysis,
        persistence: persistence,
      );
      await notifier.submitFront(image);
      expect(notifier.currentState.candidates.single.isLensDiscovery, true);
      final result = await notifier.confirmCandidate();
      expect(repository.selectedDiscoveryKey, 'lens_pick');
      expect(repository.confirmCalls, 0);
      expect(analysis.calls, 0);
      expect(result?.sakeId, 9001);
      expect(persistence.initialSakes.single.sakeId, 9001);
      expect(notifier.currentState.status, SakeScanViewStatus.completed);
    });

    test('正面ラベルの候補を全件表示する', () async {
      final repository = _FakeScanRepository(
        frontResult: _candidatesResult(count: 4),
      );
      final notifier = _buildNotifier(repository);

      await notifier.submitFront(image);

      expect(
        notifier.currentState.status,
        SakeScanViewStatus.confirmingCandidate,
      );
      expect(notifier.currentState.candidates, hasLength(4));
      expect(notifier.currentState.scanSessionId, 'scan_test');
    });

    test('公式サイト由来の未登録候補は選択後にAI詳細解析へ進む', () async {
      final repository = _FakeScanRepository(
        frontResult: const SakeScanResult(
          status: SakeScanApiStatus.candidates,
          scanSessionId: 'scan_lens',
          candidates: <SakeScanCandidate>[
            SakeScanCandidate(
              sakeId: 0,
              name: '花雪 純米吟醸',
              type: '純米吟醸',
              brewery: '河津酒造株式会社',
              candidateSource: 'official_temporary',
            ),
          ],
        ),
      );
      final analysis = _FakeAnalysisService(
        const Sake(name: '花雪 純米吟醸', brewery: '河津酒造株式会社'),
      );
      final notifier = _buildNotifier(repository, analysis: analysis);

      await notifier.submitFront(image);
      await notifier.confirmCandidate();

      expect(analysis.calls, 1);
      expect(analysis.lastConfirmedSake?.name, '花雪 純米吟醸');
      expect(repository.confirmCalls, 0);
    });

    test('候補確定後にキャッシュ済み解析を即時完了する', () async {
      final repository = _FakeScanRepository(
        frontResult: _candidatesResult(),
        confirmation: const SakeScanConfirmation(
          status: SakeScanApiStatus.cacheHit,
          sakeId: 101,
        ),
        overview: _overview(completed: true),
      );
      final analysis = _FakeAnalysisService(const Sake(name: 'unused'));
      final persistence = _FakePersistenceService();
      final notifier = _buildNotifier(
        repository,
        analysis: analysis,
        persistence: persistence,
      );

      await notifier.submitFront(image);
      await notifier.confirmCandidate();

      expect(notifier.currentState.status, SakeScanViewStatus.completed);
      expect(notifier.currentState.sake?.sakeId, 101);
      expect(analysis.calls, 0);
      expect(persistence.completedSakes.single.sakeId, 101);
      // Timeline sharing is enabled by default, including cached scan results.
      expect(persistence.completedSakes.single.isPublic, isTrue);
    });

    test('キャッシュなしの場合も基本情報を保存して詳細画面へ渡す', () async {
      final repository = _FakeScanRepository(
        frontResult: _candidatesResult(),
        confirmation: const SakeScanConfirmation(
          status: SakeScanApiStatus.analysisRequired,
          sakeId: 101,
        ),
        overview: _overview(completed: false),
      );
      final analysis = _FakeAnalysisService(
        const Sake(name: '獺祭', description: '解析済み'),
      );
      final persistence = _FakePersistenceService();
      final notifier = _buildNotifier(
        repository,
        analysis: analysis,
        persistence: persistence,
      );

      await notifier.submitFront(image);
      await notifier.confirmCandidate();

      expect(notifier.currentState.status, SakeScanViewStatus.completed);
      expect(notifier.currentState.sake?.sakeId, 101);
      expect(notifier.currentState.sake?.description, isNull);
      expect(analysis.calls, 0);
    });

    test('詳細補完は撮影画面で待たず、保存後は次の一本を撮影できる', () async {
      final repository = _FakeScanRepository(
        frontResult: _candidatesResult(),
        confirmation: const SakeScanConfirmation(
          status: SakeScanApiStatus.analysisRequired,
          sakeId: 101,
        ),
        overview: _overview(completed: false),
      );
      final analysis = _FakeAnalysisService(
        const Sake(name: '獺祭', description: '解析済み'),
      );
      final persistence = _FakePersistenceService();
      final notifier = _buildNotifier(
        repository,
        analysis: analysis,
        persistence: persistence,
      );

      await notifier.submitFront(image);
      await notifier.confirmCandidate();

      expect(notifier.currentState.status, SakeScanViewStatus.completed);
      expect(notifier.currentState.savedSake, isNotNull);
      expect(analysis.calls, 0);

      notifier.startNextScan();
      expect(notifier.currentState.status, SakeScanViewStatus.frontScanning);
      expect(notifier.currentState.frontImage, isNull);

      expect(notifier.currentState.status, SakeScanViewStatus.frontScanning);
      expect(persistence.completedSakes, isEmpty);
    });

    test('正面候補が違う場合は裏ラベルへ進み、新しい候補を表示する', () async {
      final repository = _FakeScanRepository(
        frontResult: _candidatesResult(),
        backResult: const SakeScanResult(
          status: SakeScanApiStatus.candidates,
          scanSessionId: 'scan_test',
          candidates: <SakeScanCandidate>[
            SakeScanCandidate(sakeId: 202, name: '裏ラベル候補'),
          ],
        ),
      );
      final notifier = _buildNotifier(repository);

      await notifier.submitFront(image);
      await notifier.rejectCandidates();
      expect(notifier.currentState.status, SakeScanViewStatus.backScanning);
      expect(repository.rejectedSakeIds, [101]);

      await notifier.submitBack(image);
      expect(
        notifier.currentState.status,
        SakeScanViewStatus.confirmingCandidate,
      );
      expect(notifier.currentState.selectedCandidate?.sakeId, 202);
    });

    test('裏ラベルで特定した場合も表をメイン画像として両方保存する', () async {
      final frontImage = File('/tmp/front_label.jpg');
      final backImage = File('/tmp/back_label.jpg');
      final repository = _FakeScanRepository(
        frontResult: const SakeScanResult(
          status: SakeScanApiStatus.needBackLabel,
          scanSessionId: 'scan_test',
        ),
        backResult: const SakeScanResult(
          status: SakeScanApiStatus.candidates,
          scanSessionId: 'scan_test',
          candidates: <SakeScanCandidate>[
            SakeScanCandidate(sakeId: 202, name: '裏ラベル候補'),
          ],
        ),
        overview: const SakeOverview(
          sake: Sake(sakeId: 202, name: '裏ラベル候補'),
          analysisCompleted: true,
        ),
      );
      final persistence = _FakePersistenceService();
      final notifier = _buildNotifier(repository, persistence: persistence);

      await notifier.submitFront(frontImage);
      await notifier.submitBack(backImage);
      await notifier.confirmCandidate();

      expect(persistence.initialSakes.single.imagePaths, <String>[
        frontImage.path,
        backImage.path,
      ]);
      expect(notifier.currentState.savedSake?.imagePaths, <String>[
        frontImage.path,
        backImage.path,
      ]);
    });

    test('裏ラベルの低信頼DB候補も確認画面に表示する', () async {
      final repository = _FakeScanRepository(
        frontResult: const SakeScanResult(
          status: SakeScanApiStatus.needBackLabel,
          scanSessionId: 'scan_test',
        ),
        backResult: const SakeScanResult(
          status: SakeScanApiStatus.aiRequired,
          scanSessionId: 'scan_test',
          candidates: <SakeScanCandidate>[
            SakeScanCandidate(sakeId: 202, name: '低信頼候補'),
          ],
        ),
      );
      final analysis = _FakeAnalysisService(const Sake(name: '未使用'));
      final notifier = _buildNotifier(repository, analysis: analysis);

      await notifier.submitFront(image);
      await notifier.submitBack(image);

      expect(
        notifier.currentState.status,
        SakeScanViewStatus.confirmingCandidate,
      );
      expect(notifier.currentState.selectedCandidate?.name, '低信頼候補');
      expect(analysis.identifyCalls, 0);
      expect(analysis.calls, 0);
    });

    test('裏ラベル後に登録済み候補を該当なしにすると同じ画像でAI補完へ進む', () async {
      final repository = _FakeScanRepository(
        frontResult: const SakeScanResult(
          status: SakeScanApiStatus.needBackLabel,
          scanSessionId: 'scan_test',
        ),
        backResult: const SakeScanResult(
          status: SakeScanApiStatus.candidates,
          scanSessionId: 'scan_test',
          candidates: <SakeScanCandidate>[
            SakeScanCandidate(sakeId: 202, name: '天吹 登録済み候補'),
          ],
        ),
      );
      final analysis = _FakeAnalysisService(
        const Sake(name: 'AI追加候補', brewery: '天吹酒造'),
      );
      final notifier = _buildNotifier(repository, analysis: analysis);

      await notifier.submitFront(File('/tmp/front_label.jpg'));
      await notifier.submitBack(File('/tmp/back_label.jpg'));
      await notifier.rejectCandidates();

      expect(repository.rejectedSakeIds, [202]);
      expect(analysis.identifyCalls, 1);
      expect(
        notifier.currentState.status,
        SakeScanViewStatus.confirmingCandidate,
      );
      expect(notifier.currentState.selectedCandidate?.name, 'AI追加候補');
    });

    test('裏ラベルでDB特定不能ならAI候補を表示し確定後に詳細解析する', () async {
      final repository = _FakeScanRepository(
        frontResult: const SakeScanResult(
          status: SakeScanApiStatus.needBackLabel,
          scanSessionId: 'scan_test',
        ),
        backResult: const SakeScanResult(
          status: SakeScanApiStatus.aiRequired,
          scanSessionId: 'scan_test',
        ),
      );
      final analysis = _FakeAnalysisService(
        const Sake(
          name: '墨廼江 純米大吟醸 CLASSIC VERSION 901',
          type: '純米大吟醸',
          brewery: '墨廼江酒造',
        ),
      );
      final persistence = _FakePersistenceService();
      final notifier = _buildNotifier(
        repository,
        analysis: analysis,
        persistence: persistence,
      );

      await notifier.submitFront(image);
      expect(notifier.currentState.status, SakeScanViewStatus.backScanning);
      await notifier.submitBack(image);

      expect(
        notifier.currentState.status,
        SakeScanViewStatus.confirmingCandidate,
      );
      expect(
        notifier.currentState.selectedCandidate?.name,
        '墨廼江 純米大吟醸 CLASSIC VERSION 901',
      );
      expect(analysis.identifyCalls, 1);
      expect(analysis.calls, 0);
      expect(persistence.initialSakes, isEmpty);

      await notifier.confirmCandidate();

      expect(notifier.currentState.status, SakeScanViewStatus.completed);
      expect(notifier.currentState.sake?.name, '墨廼江 純米大吟醸 CLASSIC VERSION 901');
      expect(analysis.calls, 1);
      expect(analysis.lastImagePath, image.path);
      expect(
        analysis.lastConfirmedSake,
        isA<Sake>()
            .having(
              (sake) => sake.name,
              'name',
              '墨廼江 純米大吟醸 CLASSIC VERSION 901',
            )
            .having((sake) => sake.type, 'type', '純米大吟醸')
            .having((sake) => sake.brewery, 'brewery', '墨廼江酒造'),
      );
      expect(
        persistence.initialSakes.single.name,
        '墨廼江 純米大吟醸 CLASSIC VERSION 901',
      );
    });

    test('AI候補が登録済みマスターへ解決済みなら商品IDを保持して通常確定する', () async {
      final repository = _FakeScanRepository(
        frontResult: const SakeScanResult(
          status: SakeScanApiStatus.needBackLabel,
          scanSessionId: 'scan_test',
        ),
        backResult: const SakeScanResult(
          status: SakeScanApiStatus.aiRequired,
          scanSessionId: 'scan_test',
        ),
        overview: const SakeOverview(
          sake: Sake(
            sakeId: 202,
            brandId: 20,
            name: '天吹 純米吟醸 雄町',
            type: '純米吟醸',
            brewery: '天吹酒造',
          ),
          analysisCompleted: true,
        ),
      );
      final analysis = _FakeAnalysisService(
        const Sake(
          sakeId: 202,
          brandId: 20,
          name: '天吹 純米吟醸 雄町',
          type: '純米吟醸',
          brewery: '天吹酒造',
          primaryImageUrl: 'https://example.com/amabuki.jpg',
        ),
      );
      final notifier = _buildNotifier(repository, analysis: analysis);

      await notifier.submitFront(image);
      await notifier.submitBack(image);

      expect(notifier.currentState.selectedCandidate?.sakeId, 202);
      expect(notifier.currentState.selectedCandidate?.brandId, 20);
      expect(
        notifier.currentState.selectedCandidate?.imageUrl,
        'https://example.com/amabuki.jpg',
      );

      await notifier.confirmCandidate();

      expect(notifier.currentState.status, SakeScanViewStatus.completed);
      expect(notifier.currentState.sake?.sakeId, 202);
      expect(analysis.calls, 0);
    });

    test('DB特定不能時はAI解析成功まで仮の保存酒を作らない', () async {
      final repository = _FakeScanRepository(
        frontResult: const SakeScanResult(
          status: SakeScanApiStatus.needBackLabel,
          scanSessionId: 'scan_test',
        ),
        backResult: const SakeScanResult(
          status: SakeScanApiStatus.aiRequired,
          scanSessionId: 'scan_test',
        ),
      );
      final analysisCompleter = Completer<Sake>();
      final analysis = _FakeAnalysisService(
        const Sake(name: 'AI特定酒'),
        completer: analysisCompleter,
      );
      final persistence = _FakePersistenceService();
      final notifier = _buildNotifier(
        repository,
        analysis: analysis,
        persistence: persistence,
      );

      await notifier.submitFront(image);
      await notifier.submitBack(File('/tmp/back_label.jpg'));

      expect(
        notifier.currentState.status,
        SakeScanViewStatus.confirmingCandidate,
      );
      expect(analysis.identifyCalls, 1);
      expect(analysis.calls, 0);
      expect(persistence.initialSakes, isEmpty);

      final analysisFuture = notifier.confirmCandidate();
      await Future<void>.delayed(Duration.zero);

      expect(notifier.currentState.status, SakeScanViewStatus.loadingDetails);
      expect(persistence.initialSakes, isEmpty);
      expect(analysis.lastImagePath, image.path);

      analysisCompleter.complete(const Sake(name: 'AI特定酒'));
      await analysisFuture;
      expect(persistence.initialSakes.single.name, 'AI特定酒');
    });

    test('文字認識失敗の理由を裏ラベル撮影状態へ渡す', () async {
      final repository = _FakeScanRepository(
        frontResult: const SakeScanResult(
          status: SakeScanApiStatus.needBackLabel,
          scanSessionId: 'scan_test',
          backLabelReason: SakeScanBackLabelReason.ocrUnreadable,
        ),
      );
      final notifier = _buildNotifier(repository);

      await notifier.submitFront(image);

      expect(notifier.currentState.status, SakeScanViewStatus.backScanning);
      expect(
        notifier.currentState.backLabelReason,
        SakeScanBackLabelReason.ocrUnreadable,
      );
    });

    test('表ラベル解析のサーバーエラーを読み取り失敗と混同しない', () async {
      final repository = _FakeScanRepository(
        frontError: const SakeScanException(
          kind: SakeScanErrorKind.server,
          message: 'upstream response was empty',
          statusCode: 502,
        ),
      );
      final notifier = _buildNotifier(repository);

      await notifier.submitFront(image);

      expect(notifier.currentState.status, SakeScanViewStatus.error);
      expect(notifier.currentState.scanSessionId, isNull);
      expect(repository.fallbackCalls, 0);
      expect(notifier.currentState.frontImage, image);
    });

    test('表解析の全エラーは原因と画像を保持して再送可能にする', () async {
      for (final kind in SakeScanErrorKind.values) {
        final repository = _FakeScanRepository(
          frontError: SakeScanException(kind: kind, message: 'front failed'),
        );
        final notifier = _buildNotifier(repository);
        await notifier.submitFront(image);
        expect(notifier.currentState.status, SakeScanViewStatus.error);
        expect(notifier.currentState.error?.kind, kind);
        expect(notifier.currentState.frontImage, image);
        expect(repository.fallbackCalls, 0);
        notifier.dispose();
      }
    });

    test('裏用セッション作成に失敗しても画像を保持して再送できる', () async {
      final repository = _FakeScanRepository(
        frontError: const SakeScanException(
          kind: SakeScanErrorKind.server,
          message: 'front failed',
        ),
        backResult: _candidatesResult(),
      );
      final notifier = _buildNotifier(repository);
      final back = File('/tmp/sake_back.jpg');
      await notifier.submitFront(image);
      repository.fallbackError = TimeoutException('offline');
      await notifier.submitBack(back);
      expect(notifier.currentState.status, SakeScanViewStatus.error);
      expect(notifier.currentState.frontImage, image);
      expect(notifier.currentState.backImage, back);
      repository.fallbackError = null;
      await notifier.continueWithBackLabelAfterError();
      expect(
        notifier.currentState.status,
        SakeScanViewStatus.confirmingCandidate,
      );
      expect(repository.lastBackImage, back);
      expect(repository.frontCalls, 1);
      expect(repository.fallbackCalls, 2);
    });

    test('送信中の多重実行を防止する', () async {
      final completer = Completer<SakeScanResult>();
      final repository = _FakeScanRepository(frontCompleter: completer);
      final notifier = _buildNotifier(repository);

      final first = notifier.submitFront(image);
      final second = notifier.submitFront(image);
      expect(repository.frontCalls, 1);

      completer.complete(_candidatesResult());
      await Future.wait(<Future<void>>[first, second]);
      expect(repository.frontCalls, 1);
      expect(
        notifier.currentState.status,
        SakeScanViewStatus.confirmingCandidate,
      );
    });
  });
}

SakeScanNotifier _buildNotifier(
  _FakeScanRepository repository, {
  _FakeAnalysisService? analysis,
  _FakePersistenceService? persistence,
}) {
  return SakeScanNotifier(
    scanRepository: repository,
    analysisService: analysis ?? _FakeAnalysisService(const Sake(name: '解析酒')),
    persistenceService: persistence ?? _FakePersistenceService(),
  );
}

SakeScanResult _candidatesResult({int count = 1}) {
  return SakeScanResult(
    status: SakeScanApiStatus.candidates,
    scanSessionId: 'scan_test',
    candidates: List<SakeScanCandidate>.generate(
      count,
      (index) => SakeScanCandidate(sakeId: 101 + index, name: '候補${index + 1}'),
    ),
  );
}

SakeOverview _overview({required bool completed}) {
  return SakeOverview(
    sake: const Sake(
      sakeId: 101,
      brandId: 10,
      name: '獺祭',
      type: '純米大吟醸',
      brewery: '旭酒造',
    ),
    analysisCompleted: completed,
  );
}

class _FakeScanRepository
    implements SakeScanRepository, LensDiscoveryRepository {
  String? selectedDiscoveryKey;
  @override
  Future<SakeScanConfirmation> confirmDiscovery(
    String sessionId,
    String candidateKey,
  ) async {
    selectedDiscoveryKey = candidateKey;
    return const SakeScanConfirmation(
      status: SakeScanApiStatus.analysisRequired,
      sakeId: 9001,
    );
  }

  _FakeScanRepository({
    this.frontResult,
    this.backResult,
    this.confirmation,
    this.overview,
    this.frontError,
    this.frontCompleter,
  });

  final SakeScanResult? frontResult;
  final SakeScanResult? backResult;
  final SakeScanConfirmation? confirmation;
  final SakeOverview? overview;
  final Object? frontError;
  final Completer<SakeScanResult>? frontCompleter;
  int frontCalls = 0;
  int fallbackCalls = 0;
  Object? fallbackError;
  File? lastBackImage;
  int confirmCalls = 0;
  int? confirmedSakeId;
  List<int>? rejectedSakeIds;

  @override
  Future<Map<int, SakeTasteProfileDetails>> fetchTasteProfiles(
    List<int> sakeIds,
  ) async => <int, SakeTasteProfileDetails>{};

  @override
  Future<SakeScanResult> scanFront(File image) async {
    frontCalls++;
    if (frontError != null) throw frontError!;
    if (frontCompleter != null) return frontCompleter!.future;
    return frontResult!;
  }

  @override
  Future<SakeScanResult> scanBack(String scanSessionId, File image) async {
    lastBackImage = image;
    return backResult!;
  }

  @override
  Future<SakeScanResult> startBackLabelFallback() async {
    fallbackCalls++;
    if (fallbackError != null) throw fallbackError!;
    return const SakeScanResult(
      status: SakeScanApiStatus.needBackLabel,
      scanSessionId: 'scan_fallback',
      backLabelReason: SakeScanBackLabelReason.noCatalogMatch,
    );
  }

  @override
  Future<SakeScanConfirmation> confirm(String scanSessionId, int sakeId) async {
    confirmCalls++;
    confirmedSakeId = sakeId;
    return confirmation ??
        SakeScanConfirmation(
          status: SakeScanApiStatus.cacheHit,
          sakeId: sakeId,
        );
  }

  @override
  Future<void> rejectCandidates(String scanSessionId, List<int> sakeIds) async {
    rejectedSakeIds = sakeIds;
  }

  @override
  Future<SakeOverview> fetchOverview(
    int sakeId, {
    bool trackView = false,
  }) async {
    return overview ?? _overview(completed: true);
  }
}

class _FakeAnalysisService implements SakeScanAnalysisService {
  _FakeAnalysisService(this.result, {this.completer});

  final Sake result;
  final Completer<Sake>? completer;
  int identifyCalls = 0;
  int calls = 0;
  int? lastSakeId;
  String? lastImagePath;
  Sake? lastConfirmedSake;

  @override
  Future<List<Sake>> identifyCandidates(
    File image, {
    File? secondaryImage,
    String? scanSessionId,
  }) async {
    identifyCalls++;
    return <Sake>[result];
  }

  @override
  Future<Sake> analyze(
    File image, {
    int? sakeId,
    String? scanSessionId,
    Sake? confirmedSake,
  }) async {
    calls++;
    lastSakeId = sakeId;
    lastImagePath = image.path;
    lastConfirmedSake = confirmedSake;
    if (completer != null) return completer!.future;
    return result;
  }
}

class _FakePersistenceService implements SakeScanPersistenceService {
  final List<Sake> initialSakes = <Sake>[];
  final List<Sake> completedSakes = <Sake>[];

  @override
  Future<Sake> saveInitial(
    Sake sake,
    File primaryImage, {
    File? secondaryImage,
    required bool isPublic,
  }) async {
    final saved = sake.copyWith(
      savedId: 'saved_test',
      isPublic: isPublic,
      imagePaths: <String>[
        primaryImage.path,
        if (secondaryImage != null) secondaryImage.path,
      ],
    );
    initialSakes.add(saved);
    return saved;
  }

  @override
  Future<Sake> saveCompleted(
    Sake initial,
    Sake completed,
    File image, {
    required bool isPublic,
  }) async {
    final saved = completed.copyWith(
      savedId: initial.savedId,
      sakeId: completed.sakeId ?? initial.sakeId,
      isPublic: isPublic,
      imagePaths: initial.imagePaths,
    );
    completedSakes.add(saved);
    return saved;
  }
}
