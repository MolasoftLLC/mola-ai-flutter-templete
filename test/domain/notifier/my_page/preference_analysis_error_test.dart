import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mola_gemini_flutter_template/common/logger.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/my_page/my_page_notifier.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/favorite/favorite_notifier.dart';
import 'package:mola_gemini_flutter_template/domain/repository/auth_repository.dart';
import 'package:mola_gemini_flutter_template/domain/repository/sake_menu_recognition_repository.dart';
import 'package:mola_gemini_flutter_template/domain/repository/user_preference_repository.dart';

class _Guest implements AuthRepository {
  @override
  get currentUser => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Analysis implements SakeMenuRecognitionRepository {
  _Analysis(this.error);
  final Object error;
  @override
  Future<String?> analyzeSakePreference(List<FavoriteSake> sakes) async =>
      throw error;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Notifier extends MyPageNotifier {
  _Notifier(this.error);
  final Object error;
  @override
  SakeMenuRecognitionRepository get sakeMenuRecognitionRepository =>
      _Analysis(error);
}

class _LongAnalysis implements SakeMenuRecognitionRepository {
  @override
  Future<String?> analyzeSakePreference(List<FavoriteSake> sakes) async =>
      'You enjoy fruity sake with crisp acidity and a rich, clean finish. ' * 5;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _LongNotifier extends MyPageNotifier {
  @override
  SakeMenuRecognitionRepository get sakeMenuRecognitionRepository =>
      _LongAnalysis();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loggerConfigure);
  test('初回選択はゲストでも即反映し、再起動で復元する', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = _Notifier(StateError('unused'))
      ..read = (<T>() => _Guest() as T);
    await Future<void>.delayed(Duration.zero);
    expect(notifier.state.tasteProfile, isNull);
    expect(await notifier.saveSelectedPreferences(['甘口', 'フルーティ']), isTrue);
    expect(notifier.state.tasteProfile!.sweetness, .8);
    expect(notifier.state.tasteProfile!.fruity, .8);
    expect(notifier.state.tasteProfile!.acidity, .5);
    notifier.dispose();
    final restored = _Notifier(StateError('unused'))
      ..read = (<T>() => _Guest() as T);
    await Future<void>.delayed(Duration.zero);
    expect(restored.state.tasteProfile!.sweetness, .8);
    restored.dispose();
  });
  test(
    'overlong English diagnosis fits the editor and saves without changing manually typed notes',
    () async {
      SharedPreferences.setMockInitialValues({});
      final notifier = _LongNotifier()..read = (<T>() => _Guest() as T);
      await Future<void>.delayed(Duration.zero);
      final manual = '自分で書いたメモ' * 30;
      notifier.setPreferences(manual);
      expect(notifier.currentPreferences, manual);
      await notifier.analyzeSakePreference([
        FavoriteSake(name: 'test', type: '純米'),
      ]);
      expect(
        notifier.state.sakePreferenceAnalysis!.length,
        lessThanOrEqualTo(200),
      );
      expect(await notifier.saveSakePreferenceAsPreferences(), isTrue);
      expect(
        notifier.preferencesController.text.length,
        lessThanOrEqualTo(200),
      );
      notifier.dispose();
    },
  );
  for (final error in [
    const MonthlyTasteAnalysisLimitException(),
    StateError('offline'),
  ]) {
    test('解析エラーは保存対象にせず既存の好みを保持: ${error.runtimeType}', () async {
      SharedPreferences.setMockInitialValues({});
      final notifier = _Notifier(error)..read = (<T>() => _Guest() as T);
      await Future<void>.delayed(Duration.zero);
      notifier.setPreferences('すっきりした味が好き');
      await notifier.analyzeSakePreference([
        FavoriteSake(name: 'テスト', type: '純米'),
      ]);
      expect(notifier.state.sakePreferenceAnalysis, isNull);
      expect(notifier.state.sakePreferenceAnalysisError, isNotEmpty);
      expect(await notifier.saveSakePreferenceAsPreferences(), false);
      expect(notifier.currentPreferences, 'すっきりした味が好き');
      notifier.dispose();
    });
  }
}
