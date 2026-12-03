import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/auth_session.dart';
import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/core/storage/token_storage.dart';

import '../../features/auth/fakes/clear_fails_token_storage.dart';
import '../../features/auth/fakes/in_memory_token_storage.dart';

const _tokensA = Jwt(accessToken: 'access-a', refreshToken: 'refresh-a');
const _tokensB = Jwt(accessToken: 'access-b', refreshToken: 'refresh-b');

/// 저장을 [gate] 가 끝날 때까지 붙잡아 두는 토큰 저장소
class _SlowSaveStorage extends InMemoryTokenStorage {
  _SlowSaveStorage(this.gate);

  final Completer<void> gate;

  @override
  Future<void> save(Jwt tokens) async {
    await gate.future;
    await super.save(tokens);
  }
}

void main() {
  group(AuthSession, () {
    late InMemoryTokenStorage storage;
    late ProviderContainer container;

    ProviderContainer containerWith(
      TokenStorage tokenStorage, {
      AuthSessionStatus initial = AuthSessionStatus.unauthorized,
    }) {
      return ProviderContainer.test(
        overrides: [
          tokenStorageProvider.overrideWithValue(tokenStorage),
          initialAuthStatusProvider.overrideWithValue(initial),
        ],
      );
    }

    setUp(() {
      storage = InMemoryTokenStorage();
      container = containerWith(storage);
    });

    AuthSession session() => container.read(authSessionProvider.notifier);
    AuthSessionStatus status() => container.read(authSessionProvider);

    test('앱 시작 때 정한 상태가 있으면 그 상태로 시작한다', () {
      final started = containerWith(
        storage,
        initial: AuthSessionStatus.authenticated,
      );

      expect(
        started.read(authSessionProvider),
        AuthSessionStatus.authenticated,
      );
    });

    test('처음에는 로그인하지 않은 상태로 시작한다', () {
      expect(status(), AuthSessionStatus.unauthorized);
    });

    test('signIn 하면 받은 토큰을 저장한다', () async {
      await session().signIn(_tokensA, startedAt: session().generation);

      expect(storage.tokens, _tokensA);
    });

    test('signIn 하면 로그인한 상태가 된다', () async {
      final signedIn = await session().signIn(
        _tokensA,
        startedAt: session().generation,
      );

      expect(signedIn, isTrue);
      expect(status(), AuthSessionStatus.authenticated);
    });

    test('signIn 하면 세션 번호가 올라간다', () async {
      final before = session().generation;

      await session().signIn(_tokensA, startedAt: before);

      expect(session().generation, greaterThan(before));
    });

    test('요청하는 사이 다른 로그인이 끝났으면 늦은 signIn 은 토큰을 저장하지 않는다', () async {
      final slowStartedAt = session().generation;
      await session().signIn(_tokensB, startedAt: session().generation);

      final signedIn = await session().signIn(
        _tokensA,
        startedAt: slowStartedAt,
      );

      expect(signedIn, isFalse);
      expect(storage.tokens, _tokensB);
    });

    test('요청하는 사이 만료됐으면 늦은 signIn 은 만료 상태를 바꾸지 않는다', () async {
      final slowStartedAt = session().generation;
      session().expire();

      final signedIn = await session().signIn(
        _tokensA,
        startedAt: slowStartedAt,
      );

      expect(signedIn, isFalse);
      expect(status(), AuthSessionStatus.expired);
    });

    test('토큰을 저장하는 중에는 같은 번호로 시작한 다른 signIn 이 끼어들지 못한다', () async {
      final gate = Completer<void>();
      final slow = _SlowSaveStorage(gate);
      container = containerWith(slow);
      final startedAt = session().generation;

      final first = session().signIn(_tokensA, startedAt: startedAt);
      final second = await session().signIn(_tokensB, startedAt: startedAt);
      gate.complete();
      await first;

      expect(second, isFalse);
      expect(slow.tokens, _tokensA);
    });

    test('signOut 하면 토큰을 지우고 로그인하지 않은 상태가 된다', () async {
      await session().signIn(_tokensA, startedAt: session().generation);

      final signedOut = await session().signOut(
        startedAt: session().generation,
      );

      expect(signedOut, isTrue);
      expect(storage.tokens, isNull);
      expect(status(), AuthSessionStatus.unauthorized);
    });

    test(
      '로그아웃하는 사이 세션이 만료된 뒤 다른 계정으로 로그인했으면 늦은 signOut 은 새 토큰을 지우지 않는다',
      () async {
        await session().signIn(_tokensA, startedAt: session().generation);
        final logoutStartedAt = session().generation;
        session().expire();
        await session().signIn(_tokensB, startedAt: session().generation);

        final signedOut = await session().signOut(startedAt: logoutStartedAt);

        expect(signedOut, isFalse);
        expect(storage.tokens, _tokensB);
      },
    );

    test('로그아웃하는 사이 다른 계정으로 로그인했으면 늦은 signOut 은 새 로그인 상태를 바꾸지 않는다', () async {
      await session().signIn(_tokensA, startedAt: session().generation);
      final logoutStartedAt = session().generation;
      session().expire();
      await session().signIn(_tokensB, startedAt: session().generation);

      await session().signOut(startedAt: logoutStartedAt);

      expect(status(), AuthSessionStatus.authenticated);
    });

    test('토큰을 지우지 못하면 signOut 은 예외가 발생한다', () async {
      final failing = ClearFailsTokenStorage(InMemoryTokenStorage(_tokensA));
      container = containerWith(
        failing,
        initial: AuthSessionStatus.authenticated,
      );

      await expectLater(
        session().signOut(startedAt: session().generation),
        throwsA(isA<Exception>()),
      );
    });

    test('토큰을 지우지 못해 signOut 이 실패해도 로그인한 상태가 그대로다', () async {
      final failing = ClearFailsTokenStorage(InMemoryTokenStorage(_tokensA));
      container = containerWith(
        failing,
        initial: AuthSessionStatus.authenticated,
      );

      await session()
          .signOut(startedAt: session().generation)
          .then<void>((_) {}, onError: (_) {});

      expect(status(), AuthSessionStatus.authenticated);
    });

    test('ignoreClearFailure 를 켜면 토큰을 지우지 못해도 로그인하지 않은 상태가 된다', () async {
      final failing = ClearFailsTokenStorage(InMemoryTokenStorage(_tokensA));
      container = containerWith(
        failing,
        initial: AuthSessionStatus.authenticated,
      );

      final signedOut = await session().signOut(
        startedAt: session().generation,
        ignoreClearFailure: true,
      );

      expect(signedOut, isTrue);
      expect(status(), AuthSessionStatus.unauthorized);
    });

    test('로그인한 뒤 expire 하면 다시 로그인해야 하는 상태가 된다', () async {
      await session().signIn(_tokensA, startedAt: session().generation);

      session().expire();

      expect(status(), AuthSessionStatus.expired);
    });

    test('만료된 뒤 다시 signIn 하면 로그인한 상태가 된다', () async {
      session().expire();

      await session().signIn(_tokensA, startedAt: session().generation);

      expect(status(), AuthSessionStatus.authenticated);
    });

    test('expire 하면 세션 번호가 올라간다', () {
      final before = session().generation;

      session().expire();

      expect(session().generation, greaterThan(before));
    });

    test('토큰을 재발급해 저장해도 세션 번호와 로그인 상태는 바뀌지 않는다', () async {
      await session().signIn(_tokensA, startedAt: session().generation);
      final before = session().generation;

      await storage.saveIfUnchanged(
        refreshToken: _tokensA.refreshToken,
        tokens: _tokensB,
      );

      expect(session().generation, before);
      expect(status(), AuthSessionStatus.authenticated);
    });
  });
}
