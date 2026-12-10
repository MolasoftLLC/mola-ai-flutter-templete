import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mola_gemini_flutter_template/common/localization/fixed_ui_localizations.dart';
import 'package:mola_gemini_flutter_template/domain/eintities/sake_label_scan.dart';
import 'package:mola_gemini_flutter_template/domain/repository/sake_scan_repository.dart';
import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_scan/widgets/localized_scan_candidate_summary.dart';

class Repository extends Fake implements SakeScanRepository {
  int calls = 0;
  @override
  Future<SakeOverview> fetchOverview(int id, {bool trackView = false}) async {
    calls++;
    expect(trackView, isFalse);
    return SakeOverview.fromJson({
      'sake': {'sakeId': id, 'name': '雨後の月 特別純米 超辛口', 'brewery': '相原酒造'},
      if (calls > 1)
        'localizedSake': {
          'name': 'Ugo no Tsuki Tokubetsu Junmai Chokarakuchi',
          'brewery': 'Aihara Shuzo',
          'type': 'Tokubetsu Junmai',
        },
      'translation': {'status': calls > 1 ? 'ready' : 'pending'},
    });
  }
}

Widget app(String locale, Widget child, Repository repo) =>
    Provider<SakeScanRepository>.value(
      value: repo,
      child: MaterialApp(
        locale: Locale(locale),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: child),
      ),
    );
void main() {
  const candidate = SakeScanCandidate(
    sakeId: 51,
    name: '雨後の月 特別純米 超辛口',
    brewery: '相原酒造',
    type: '特別純米酒',
    candidateSource: 'master',
  );
  testWidgets(
    'English candidate updates from translation without changing confirmation identity',
    (tester) async {
      final repo = Repository();
      await tester.pumpWidget(
        app(
          'en',
          const LocalizedScanCandidateSummary(candidate: candidate),
          repo,
        ),
      );
      await tester.pump();
      expect(find.text('Catalog match'), findsOneWidget);
      expect(find.text('Tokubetsu Junmai'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(
        find.text('Ugo no Tsuki Tokubetsu Junmai Chokarakuchi'),
        findsOneWidget,
      );
      expect(find.text('Aihara Shuzo'), findsOneWidget);
      expect(candidate.toSake().name, candidate.name);
      expect(repo.calls, 2);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
      expect(repo.calls, 2);
    },
  );
  testWidgets(
    'Japanese candidates retain their names and do not request translation',
    (tester) async {
      final repo = Repository();
      await tester.pumpWidget(
        app(
          'ja',
          const LocalizedScanCandidateSummary(candidate: candidate),
          repo,
        ),
      );
      await tester.pump();
      expect(find.text(candidate.displayProductName), findsOneWidget);
      expect(find.text('マスター'), findsOneWidget);
      expect(repo.calls, 0);
    },
  );
  testWidgets(
    'record panel and all memo tags use English display labels while canonical values remain Japanese',
    (tester) async {
      const labels = [
        '回答を確認して、記録できます',
        '現在地・店舗名から選ぶ',
        '解析完了',
        '記録を保存して詳細へ',
        '保存中…',
        '大好き',
        '飲みたい',
        '一旦記録',
        '紹介された',
        '苦手',
        'スッキリ',
        'フルーティ',
        '辛い',
        '甘い',
        'にごり',
        '癖がすごい',
      ];
      final repo = Repository();
      await tester.pumpWidget(
        app(
          'en',
          Builder(
            builder: (context) => Column(
              children: [
                for (final label in labels) Text(context.uiText(label)),
              ],
            ),
          ),
          repo,
        ),
      );
      await tester.pump();
      for (final label in labels) {
        expect(find.text(label), findsNothing);
      }
      expect(find.text('Review and save your record'), findsOneWidget);
      expect(find.text('Save record and view details'), findsOneWidget);
      expect(labels[5], '大好き');
    },
  );
}
