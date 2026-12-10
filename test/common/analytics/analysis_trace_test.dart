import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mola_gemini_flutter_template/common/analytics/app_analytics.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'SAKE MIKKE',
      packageName: 'test',
      version: '5.1.5',
      buildNumber: '223',
      buildSignature: '',
    );
  });
  AppAnalytics offline({UsageIdentity Function()? identityReader}) =>
      AppAnalytics(
        enabled: true,
        isTest: true,
        identityReader: identityReader ?? () => const UsageIdentity.guest(),
        tokenReader: () async => null,
        client: MockClient((_) async => http.Response('{}', 503)),
      );
  Future<List<Map<String, dynamic>>> saved() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList('usage_queue_v1') ?? [])
        .map((e) => Map<String, dynamic>.from(jsonDecode(e) as Map))
        .toList();
  }

  test(
    'recoverable error, lifecycle changes and late ad events preserve one ordered successful attempt and captured identity',
    () async {
      var identity = UsageIdentity.account('private-original-user');
      final analytics = offline(identityReader: () => identity);
      await analytics.initialize('example.com');
      final trace = analytics.startAnalysis(AnalysisMode.menu);
      trace.move(AnalysisStage.upload);
      trace.error(AnalysisReason.network, httpStatus: 503);
      analytics.didChangeAppLifecycleState(AppLifecycleState.inactive);
      analytics.didChangeAppLifecycleState(AppLifecycleState.resumed);
      identity = UsageIdentity.account('different-user');
      trace.move(AnalysisStage.upload);
      trace.move(AnalysisStage.ocr);
      trace.succeed();
      trace.cancel(AnalysisReason.navigation);
      trace.succeed();
      trace.note(AnalysisReason.adClosedNoReward, at: AnalysisStage.adShow);
      await analytics.close();
      final events = (await saved())
          .where((e) => e['flowId'] == trace.flowId)
          .toList();
      expect(
        events
            .where((e) => e['target'] == 'menu_analysis')
            .map((e) => e['kind']),
        ['start', 'success'],
      );
      expect(
        events
            .where((e) => e['analysisReason'] == 'network')
            .single['analysisHttpStatus'],
        503,
      );
      expect(
        events.map((e) => e['analysisSequence']),
        List.generate(events.length, (i) => i + 1),
      );
      expect(
        events.every((e) => e['schemaVersion'] == 4 && e['isTest'] == true),
        isTrue,
      );
      expect(
        events.every(
          (e) =>
              e['accountContext'] ==
              UsageIdentity.account('private-original-user').accountContext,
        ),
        isTrue,
      );
      expect(jsonEncode(events), isNot(contains('private-original-user')));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('usage_analyses_v1'), isEmpty);
    },
  );
  test(
    'retake and explicit cancel remain distinct; duplicate termination is ignored',
    () async {
      final analytics = offline();
      await analytics.initialize('example.com');
      final first = analytics.startAnalysis(AnalysisMode.label)
        ..move(AnalysisStage.candidates);
      first.cancel(AnalysisReason.retake);
      first.cancel(AnalysisReason.userCancel);
      final second = analytics.startAnalysis(AnalysisMode.bulkLabel);
      second.cancel(AnalysisReason.userCancel);
      await analytics.close();
      final terminal = (await saved())
          .where(
            (e) => e['target'] == 'label_analysis' && e['kind'] == 'cancel',
          )
          .toList();
      expect(terminal.map((e) => e['analysisReason']), [
        'retake',
        'user_cancel',
      ]);
      expect(terminal.map((e) => e['analysisMode']), ['label', 'bulk_label']);
    },
  );
  test(
    'process restart records interruption at last stage without fabricating a new start',
    () async {
      final first = offline();
      await first.initialize('example.com');
      final trace = first.startAnalysis(AnalysisMode.label)
        ..move(AnalysisStage.candidateConfirm);
      await first.close();
      final second = offline();
      await second.initialize('example.com');
      await second.close();
      final events = (await saved())
          .where(
            (e) =>
                e['flowId'] == trace.flowId && e['target'] == 'label_analysis',
          )
          .toList();
      expect(events.map((e) => e['kind']), ['start', 'cancel']);
      expect(events.last['analysisReason'], 'interrupted');
      expect(events.last['analysisStage'], 'candidate_confirm');
      final third = offline();
      await third.initialize('example.com');
      await third.close();
      expect(
        (await saved()).where(
          (e) =>
              e['flowId'] == trace.flowId &&
              e['analysisReason'] == 'interrupted',
        ),
        hasLength(1),
      );
    },
  );
  test(
    'queued terminal with stale active snapshot never creates a second terminal',
    () async {
      final first = offline();
      await first.initialize('example.com');
      final trace = first.startAnalysis(AnalysisMode.label);
      await first.close();
      final prefs = await SharedPreferences.getInstance();
      final stale = prefs.getStringList('usage_analyses_v1')!;
      trace.succeed(labelVariant: 'front_only');
      await first.close();
      await prefs.setStringList('usage_analyses_v1', stale);
      final second = offline();
      await second.initialize('example.com');
      await second.close();
      final terminal = (await saved())
          .where(
            (e) =>
                e['flowId'] == trace.flowId &&
                e['target'] == 'label_analysis' &&
                e['kind'] != 'start',
          )
          .toList();
      expect(terminal, hasLength(1));
      expect(terminal.single['kind'], 'success');
    },
  );
}
