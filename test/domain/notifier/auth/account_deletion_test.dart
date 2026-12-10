import 'dart:async';
// Regression tests use fake repositories only. No remote account is modified.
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
  String? receivedPassword;
  Object? reauthFailure, deleteFailure;
  Completer<void>? reauthWait;
  @override
  User? get currentUser => TestUser();
  @override
  Future<String?> getCachedEmail() async => null;
  @override
  Stream<User?> authStateChanges() => const Stream.empty();
  @override
  Future<void> reauthenticateWithPassword(String password) async {
    credentialChecks++;
    receivedPassword = password;
    if (reauthFailure != null) throw reauthFailure!;
    await reauthWait?.future;
  }

  @override
  Future<void> deleteCurrentUser() async {
    authDeletes++;
    if (deleteFailure != null) throw deleteFailure!;
  }
}

class TestAppData extends Fake implements SakeUserRepository {
  int dataDeletes = 0;
  bool succeeds = true;
  Object? failure;
  @override
  Future<bool> deleteAccount(String uid) async {
    dataDeletes++;
    if (failure != null) throw failure!;
    return succeeds;
  }
}

void main() {
  Future<AuthNotifier> mount(
    WidgetTester tester,
    TestAuth auth,
    TestAppData data,
  ) async {
    SharedPreferences.setMockInitialValues({
      SakeStampStore.accountStorageKey('investigation-only-user'): [
        'old-cache',
      ],
      SakeStampStore.accountStorageKey('another-account'): ['preserved'],
    });
    late AuthNotifier notifier;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthRepository>.value(value: auth),
          Provider<SakeUserRepository>.value(value: data),
          // Production ordering: AuthNotifier is above the stamp provider.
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
    return notifier;
  }

  testWidgets(
    'production provider order completes Firebase deletion and purges only owner cache',
    (tester) async {
      final auth = TestAuth(), data = TestAppData();
      final notifier = await mount(tester, auth, data);
      expect((await notifier.deleteAccount('test-password')).isSuccess, true);
      expect(
        [auth.credentialChecks, data.dataDeletes, auth.authDeletes],
        [1, 1, 1],
      );
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.containsKey(
          SakeStampStore.accountStorageKey('investigation-only-user'),
        ),
        false,
      );
      expect(
        prefs.getStringList(
          SakeStampStore.accountStorageKey('another-account'),
        ),
        ['preserved'],
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'local store failure cannot strand the authentication account; password stays exact',
    (tester) async {
      final auth = TestAuth(), data = TestAppData();
      final notifier = await mount(tester, auth, data);
      final result = await notifier.deleteAccount(
        ' password ',
        clearLocalAccount: (_) async {
          throw StateError('cache failed');
        },
      );
      expect(result.isSuccess, true);
      expect(auth.receivedPassword, ' password ');
      expect(auth.authDeletes, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'wrong credentials never start account data or authentication deletion',
    (tester) async {
      final auth = TestAuth()
            ..reauthFailure = FirebaseAuthException(code: 'wrong-password'),
          data = TestAppData();
      final notifier = await mount(tester, auth, data);
      expect((await notifier.deleteAccount('test-password')).isSuccess, false);
      expect([data.dataDeletes, auth.authDeletes], [0, 0]);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'pending server and thrown network failures preserve authentication and allow retry',
    (tester) async {
      final auth = TestAuth(), data = TestAppData()..succeeds = false;
      final notifier = await mount(tester, auth, data);
      expect((await notifier.deleteAccount('test-password')).isSuccess, false);
      expect(auth.authDeletes, 0);
      data.failure = StateError('network');
      expect((await notifier.deleteAccount('test-password')).isSuccess, false);
      expect(auth.authDeletes, 0);
      data.failure = null;
      data.succeeds = true;
      expect((await notifier.deleteAccount('test-password')).isSuccess, true);
      expect([data.dataDeletes, auth.authDeletes], [3, 1]);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'Firebase failure can retry completed server cleanup; double taps cannot duplicate work',
    (tester) async {
      final auth = TestAuth()
            ..deleteFailure = FirebaseAuthException(
              code: 'network-request-failed',
            ),
          data = TestAppData();
      final notifier = await mount(tester, auth, data);
      expect((await notifier.deleteAccount('test-password')).isSuccess, false);
      auth.deleteFailure = null;
      auth.reauthWait = Completer<void>();
      final pending = notifier.deleteAccount('test-password');
      expect((await notifier.deleteAccount('test-password')).isSuccess, false);
      expect(data.dataDeletes, 1);
      auth.reauthWait!.complete();
      expect((await pending).isSuccess, true);
      expect([data.dataDeletes, auth.authDeletes], [2, 2]);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
