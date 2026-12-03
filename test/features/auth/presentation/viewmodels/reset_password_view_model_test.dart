import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/core/network/auth_session.dart';
import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/core/storage/token_storage.dart';
import 'package:moamoa/features/auth/presentation/providers/auth_providers.dart';
import 'package:moamoa/features/auth/presentation/viewmodels/reset_password_state.dart';
import 'package:moamoa/features/auth/presentation/viewmodels/reset_password_status.dart';
import 'package:moamoa/features/auth/presentation/viewmodels/reset_password_view_model.dart';

import '../../fakes/clear_fails_token_storage.dart';
import '../../fakes/fake_auth_repository.dart';
import '../../fakes/in_memory_token_storage.dart';

void main() {
  group(ResetPasswordViewModel, () {
    late FakeAuthRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = FakeAuthRepository();
      container = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
          // 로그인한 기기에서 메일 링크를 연 상태
          initialAuthStatusProvider.overrideWithValue(
            AuthSessionStatus.authenticated,
          ),
        ],
        retry: (_, _) => null,
      );
      // 화면이 열려 있는 상태
      container.listen(passwordResetProvider, (_, _) {});
    });

    ResetPasswordViewModel viewModel() =>
        container.read(passwordResetProvider.notifier);

    test('요청에 성공하면 성공 단계가 된다', () async {
      await viewModel().submit(token: 'abc', newPassword: 'moamoa123');

      expect(repository.resets, [(token: 'abc', newPassword: 'moamoa123')]);
      expect(
        container.read(passwordResetProvider).status,
        ResetPasswordStatus.success,
      );
    });

    test('요청에 성공하면 로그인해 있던 기기도 로그아웃 상태가 된다', () async {
      await viewModel().submit(token: 'abc', newPassword: 'moamoa123');

      expect(
        container.read(authSessionProvider),
        AuthSessionStatus.unauthorized,
      );
    });

    test('요청에 실패하면 로그인 상태를 그대로 둔다', () async {
      repository.error = const ApiException(code: ApiErrorCode.validation);

      await viewModel().submit(token: 'abc', newPassword: 'moamoa123');

      expect(
        container.read(authSessionProvider),
        AuthSessionStatus.authenticated,
      );
    });

    test('서버가 validation 오류를 주면 링크 만료로 본다', () async {
      repository.error = const ApiException(code: ApiErrorCode.validation);

      await viewModel().submit(token: 'old', newPassword: 'moamoa123');

      final state = container.read(passwordResetProvider);
      expect(state.status, ResetPasswordStatus.failure);
      expect(state.isLinkExpired, isTrue);
    });

    test('네트워크 오류는 링크 만료로 보지 않는다', () async {
      repository.error = const ApiException(code: ApiErrorCode.network);

      await viewModel().submit(token: 'abc', newPassword: 'moamoa123');

      expect(container.read(passwordResetProvider).isLinkExpired, isFalse);
    });

    test('요청 중에 다시 요청해도 한 번만 보낸다', () async {
      repository.gate = Completer<void>();

      final first = viewModel().submit(token: 'abc', newPassword: 'moamoa123');
      await viewModel().submit(token: 'abc', newPassword: 'moamoa123');
      repository.gate!.complete();
      await first;

      expect(repository.resets, hasLength(1));
    });

    test('요청에 성공하면 이 기기의 토큰을 지운다', () async {
      final storage = InMemoryTokenStorage(
        const Jwt(accessToken: 'a-access', refreshToken: 'a-refresh'),
      );
      final own = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          tokenStorageProvider.overrideWithValue(storage),
          initialAuthStatusProvider.overrideWithValue(
            AuthSessionStatus.authenticated,
          ),
        ],
        retry: (_, _) => null,
      );
      own.listen(passwordResetProvider, (_, _) {});

      await own
          .read(passwordResetProvider.notifier)
          .submit(token: 'abc', newPassword: 'moamoa123');

      expect(storage.tokens, isNull);
    });

    group('기기 토큰 삭제 실패', () {
      late ProviderContainer own;

      setUp(() {
        own = ProviderContainer.test(
          overrides: [
            authRepositoryProvider.overrideWithValue(repository),
            tokenStorageProvider.overrideWithValue(
              ClearFailsTokenStorage(
                InMemoryTokenStorage(
                  const Jwt(accessToken: 'a-access', refreshToken: 'a-refresh'),
                ),
              ),
            ),
            initialAuthStatusProvider.overrideWithValue(
              AuthSessionStatus.authenticated,
            ),
          ],
          retry: (_, _) => null,
        );
        own.listen(passwordResetProvider, (_, _) {});
      });

      Future<void> submit() => own
          .read(passwordResetProvider.notifier)
          .submit(token: 'abc', newPassword: 'moamoa123');

      test('서버에서 바뀐 비밀번호는 성공 단계가 된다', () async {
        await submit();

        expect(
          own.read(passwordResetProvider).status,
          ResetPasswordStatus.success,
        );
      });

      test('앱 전체 로그인 상태가 로그인하지 않은 상태가 된다', () async {
        await submit();

        expect(own.read(authSessionProvider), AuthSessionStatus.unauthorized);
      });
    });

    test('요청하는 사이 다른 계정으로 로그인했으면 새 토큰을 지우지 않는다', () async {
      final storage = InMemoryTokenStorage();
      final own = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          tokenStorageProvider.overrideWithValue(storage),
        ],
        retry: (_, _) => null,
      );
      own.listen(passwordResetProvider, (_, _) {});
      final session = own.read(authSessionProvider.notifier);
      repository.gate = Completer<void>();
      final slow = own
          .read(passwordResetProvider.notifier)
          .submit(token: 'abc', newPassword: 'moamoa123');
      const other = Jwt(
        accessToken: 'other-access',
        refreshToken: 'other-refresh',
      );
      await session.signIn(other, startedAt: session.generation);

      repository.gate!.complete();
      await slow;

      expect(storage.tokens, other);
    });
  });
}
