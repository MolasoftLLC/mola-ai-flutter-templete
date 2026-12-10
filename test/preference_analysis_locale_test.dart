import 'dart:convert';
import 'package:chopper/chopper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mola_gemini_flutter_template/domain/repository/sake_menu_recognition_repository.dart';
import 'package:mola_gemini_flutter_template/domain/repository/sake_picks_repository.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/favorite/favorite_notifier.dart';
import 'package:mola_gemini_flutter_template/infrastructure/api_client/api_client.dart';
import 'package:mola_gemini_flutter_template/infrastructure/api_client/sake_menu_recognition_api_client.dart';
import 'package:mola_gemini_flutter_template/infrastructure/local_database/shared_key.dart';

void main() {
  for (final language in ['english', 'japanese']) {
    test(
      'favorite diagnosis and seven-pick preview/registration carry $language',
      () async {
        SharedPreferences.setMockInitialValues({appLanguageKey: language});
        final requests = <Map<String, dynamic>>[];
        final client = ChopperClient(
          baseUrl: Uri.parse('https://test.invalid/api'),
          converter: const JsonConverter(),
          client: MockClient((request) async {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            requests.add(body);
            return http.Response(
              jsonEncode({
                'preference': language == 'english'
                    ? 'You enjoy dry sake.'
                    : '辛口がお好きですね。',
                'token': 'test-token',
                'profile': {
                  'fruity': .5,
                  'sweetness': .5,
                  'acidity': .5,
                  'umami': .5,
                  'kire': .5,
                  'spiciness': .5,
                },
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }),
        );
        final menu = SakeMenuRecognitionRepository(
          SakeMenuRecognitionApiClient.create(client),
        );
        final text = await menu.analyzeSakePreference([
          FavoriteSake(name: '酔鯨', type: '特別純米'),
        ]);
        expect(
          text,
          language == 'english' ? 'You enjoy dry sake.' : '辛口がお好きですね。',
        );
        expect((requests.first['sakes'] as List).first['sakeName'], '酔鯨');
        final picks = SakePicksRepository(ApiClient.create(client));
        final result = await picks.analyze('test-owner', 3);
        await picks.registerAnalysis('test-owner', 3, result);
        expect(requests, hasLength(3));
        for (final body in requests)
          expect(body['locale'], language == 'english' ? 'en' : 'ja');
        expect(requests[1]['revision'], 3);
        expect(requests[2]['token'], 'test-token');
        client.dispose();
        picks.dispose();
      },
    );
  }
}
