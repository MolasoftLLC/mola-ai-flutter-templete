import 'package:state_notifier/state_notifier.dart';
// Investigation-only reproduction. Uses fake repositories; no Firebase, HTTP,
// database, image, or real customer operation is performed.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_state_notifier/flutter_state_notifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/auth/auth_notifier.dart';
import 'package:mola_gemini_flutter_template/domain/notifier/sake_stamp_store.dart';
import 'package:mola_gemini_flutter_template/domain/repository/auth_repository.dart';
import 'package:mola_gemini_flutter_template/domain/repository/sake_user_repository.dart';

class TestUser extends Fake implements User {
  @override
  String get uid => 'investigation-only-user';
}

class TestAuth extends Fake implements AuthRepository {
  int credentialChecks = 0, authDeletes = 0;
  @override
  User? get currentUser => TestUser();
  @override
  Future<String?> getCachedEmail() async => null;
  @override
  Stream<User?> authStateChanges() => const Stream.empty();
  @override
  Future<void> reauthenticateWithPassword(String password) async {
    credentialChecks++;
  }

  @override
  Future<void> deleteCurrentUser() async {
    authDeletes++;
  }
}

class TestAppData extends Fake implements SakeUserRepository {
  int dataDeletes = 0;
  @override
  Future<bool> deleteAccount(String uid) async {
    dataDeletes++;
    return true;
  }
}

void main() {
  testWidgets(
    'current production provider order aborts between app data deletion and Firebase deletion',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final auth = TestAuth(), appData = TestAppData();
      late AuthNotifier notifier;
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<AuthRepository>.value(value: auth),
            Provider<SakeUserRepository>.value(value: appData),
            // Same ordering as config/di_container.dart: AuthNotifier precedes stamp store.
            StateNotifierProvider<AuthNotifier, AuthState>(
              create: (_) => AuthNotifier(),
            ),
            ChangeNotifierProvider<SakeStampStore>(
              create: (_) => SakeStampStore(),
            ),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                notifier = context.read<AuthNotifier>();
                expect(context.read<SakeStampStore>(), isA<SakeStampStore>());
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await tester.pump();
      await expectLater(
        notifier.deleteAccount('test-password'),
        throwsA(isA<DependencyNotFoundException<SakeStampStore>>()),
      );
      expect(auth.credentialChecks, 1);
      expect(appData.dataDeletes, 1);
      expect(auth.authDeletes, 0);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
