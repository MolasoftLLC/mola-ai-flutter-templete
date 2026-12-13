import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mola_gemini_flutter_template/domain/services/bulk_label_analysis.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_scan/bulk_label_job_card.dart';

void main() {
  testWidgets('paused queued photo has an immediate action on its own row', (
    t,
  ) async {
    var starts = 0;
    final job = BulkLabelJob(savedId: 'waiting', imagePath: '/missing.jpg');
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BulkLabelJobCard(
            job: job,
            index: 0,
            status: 'Ready',
            running: false,
            hasQueuedSelection: false,
            onResume: () => starts++,
            onRetry: () {},
            onSkip: () {},
            onOpenDetails: () {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final button = find.byKey(const ValueKey('bulk-resume-waiting'));
    expect(t.widget<FilledButton>(button).onPressed, isNotNull);
    await t.tap(button);
    expect(starts, 1);
    expect(t.takeException(), isNull);
  });
  testWidgets('processing queue cannot launch a parallel processor', (t) async {
    final job = BulkLabelJob(savedId: 'waiting', imagePath: '/missing.jpg');
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BulkLabelJobCard(
            job: job,
            index: 0,
            status: 'In queue',
            running: true,
            hasQueuedSelection: false,
            onResume: () => fail('Parallel work must not start'),
            onRetry: () {},
            onSkip: () {},
            onOpenDetails: () {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('bulk-resume-waiting')), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets('posted results stay compact and open details on tap', (t) async {
    var opens = 0;
    final job = BulkLabelJob(
      savedId: 'done',
      imagePath: '/missing.jpg',
      phase: BulkLabelPhase.done,
      sake: const Sake(savedId: 'done', sakeId: 51, name: '廣戸川 純米にごり生酒'),
    );
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 350,
              child: BulkLabelJobCard(
                job: job,
                index: 0,
                status: 'Posted',
                running: false,
                hasQueuedSelection: false,
                onResume: () {},
                onRetry: () {},
                onSkip: () {},
                onOpenDetails: () => opens++,
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(BulkLabelJobCard)).height, lessThan(150));
    await t.tap(find.text('廣戸川 純米にごり生酒'));
    expect(opens, 1);
    expect(t.takeException(), isNull);
  });
}
