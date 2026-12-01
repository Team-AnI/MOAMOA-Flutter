import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/auth_session.dart';
import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/core/storage/token_storage.dart';
import 'package:moamoa/features/auth/presentation/providers/auth_providers.dart';
import 'package:moamoa/features/auth/presentation/viewmodels/logout_status.dart';
import 'package:moamoa/features/auth/presentation/viewmodels/logout_view_model.dart';

import '../../fakes/clear_fails_token_storage.dart';
import '../../fakes/fake_auth_repository.dart';
import '../../fakes/in_memory_token_storage.dart';

const _tokensA = Jwt(accessToken: 'a-access', refreshToken: 'a-refresh');
const _tokensB = Jwt(accessToken: 'b-access', refreshToken: 'b-refresh');

/// 처음 한 번만 토큰을 지우지 못하는 토큰 저장소
class _ClearFailsOnceStorage extends InMemoryTokenStorage {
  _ClearFailsOnceStorage(super.tokens);

  bool _failed = false;

  @override
  Future<void> clear() async {
    if (!_failed) {
      _failed = true;
      throw Exception('토큰 삭제 실패');
    }
    await super.clear();
  }
}

void main() {
  group(LogoutViewModel, () {
    late FakeAuthRepository repository;
    late InMemoryTokenStorage storage;
    late ProviderContainer container;

    ProviderContainer containerWith(TokenStorage tokenStorage) {
      final created = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          tokenStorageProvider.overrideWithValue(tokenStorage),
          initialAuthStatusProvider.overrideWithValue(
            AuthSessionStatus.authenticated,
          ),
        ],
        retry: (_, _) => null,
      );
      // 화면이 열려 있는 상태
      created.listen(accountLogoutProvider, (_, _) {});
      return created;
    }

    setUp(() {
      repository = FakeAuthRepository();
      storage = InMemoryTokenStorage(_tokensA);
      container = containerWith(storage);
    });

    LogoutViewModel viewModel() =>
        container.read(accountLogoutProvider.notifier);

    test('로그아웃하면 서버에 로그아웃을 요청한다', () async {
      await viewModel().logout();

      expect(repository.logouts, 1);
    });

    test('로그아웃하면 앱 전체 로그인 상태가 로그인하지 않은 상태가 된다', () async {
      await viewModel().logout();

      expect(
        container.read(authSessionProvider),
        AuthSessionStatus.unauthorized,
      );
    });

    test('로그아웃하면 이 기기의 토큰을 지운다', () async {
      await viewModel().logout();

      expect(storage.tokens, isNull);
    });

    test('이 기기의 토큰을 지우지 못하면 실패 단계가 된다', () async {
      container = containerWith(
        ClearFailsTokenStorage(InMemoryTokenStorage(_tokensA)),
      );

      await viewModel().logout();

      expect(
        container.read(accountLogoutProvider).status,
        LogoutStatus.failure,
      );
    });

    test('이 기기의 토큰을 지우지 못하면 로그인한 상태가 그대로다', () async {
      container = containerWith(
        ClearFailsTokenStorage(InMemoryTokenStorage(_tokensA)),
      );

      await viewModel().logout();

      expect(
        container.read(authSessionProvider),
        AuthSessionStatus.authenticated,
      );
    });

    test('로그아웃에 실패한 뒤 다시 로그아웃하면 로그인하지 않은 상태가 된다', () async {
      container = containerWith(_ClearFailsOnceStorage(_tokensA));
      await viewModel().logout();

      await viewModel().logout();

      expect(
        container.read(authSessionProvider),
        AuthSessionStatus.unauthorized,
      );
    });

    test('로그아웃 중에 다시 눌러도 한 번만 요청한다', () async {
      repository.gate = Completer<void>();

      final first = viewModel().logout();
      await viewModel().logout();
      repository.gate!.complete();
      await first;

      expect(repository.logouts, 1);
    });

    test('로그아웃 응답이 늦는 사이 다른 계정으로 로그인했으면 새 토큰을 지우지 않는다', () async {
      final session = container.read(authSessionProvider.notifier);
      repository.gate = Completer<void>();
      final slow = viewModel().logout();
      session.expire();
      await session.signIn(_tokensB, startedAt: session.generation);

      repository.gate!.complete();
      await slow;

      expect(storage.tokens, _tokensB);
    });

    test('로그아웃 응답이 늦는 사이 다른 계정으로 로그인했으면 새 로그인 상태를 바꾸지 않는다', () async {
      final session = container.read(authSessionProvider.notifier);
      repository.gate = Completer<void>();
      final slow = viewModel().logout();
      session.expire();
      await session.signIn(_tokensB, startedAt: session.generation);

      repository.gate!.complete();
      await slow;

      expect(
        container.read(authSessionProvider),
        AuthSessionStatus.authenticated,
      );
    });

    test('로그아웃을 시작한 로그인 상태가 그대로면 서버 요청 쪽에도 같은 로그인 상태라고 알린다', () async {
      await viewModel().logout();

      expect(repository.stillSameSessionAtLogoutEnd, [true]);
    });

    test('로그아웃 응답이 늦는 사이 다른 계정으로 로그인했으면 서버 요청 쪽에 다른 로그인 상태라고 알린다', () async {
      final session = container.read(authSessionProvider.notifier);
      repository.gate = Completer<void>();
      final slow = viewModel().logout();
      session.expire();
      await session.signIn(_tokensB, startedAt: session.generation);

      repository.gate!.complete();
      await slow;

      expect(repository.stillSameSessionAtLogoutEnd, [false]);
    });
  });
}
