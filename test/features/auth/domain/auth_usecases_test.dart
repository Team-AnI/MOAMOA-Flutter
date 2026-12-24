import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/features/auth/domain/usecases/login_with_email.dart';
import 'package:moamoa/features/auth/domain/usecases/login_with_email_impl.dart';
import 'package:moamoa/features/auth/domain/usecases/params/login_with_email_params.dart';

import '../fakes/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;

  setUp(() => repository = FakeAuthRepository());

  group(LoginWithEmail, () {
    test('이메일과 비밀번호를 그대로 로그인을 요청한다', () async {
      final loginWithEmail = LoginWithEmailImpl(authRepository: repository);

      await loginWithEmail(
        const LoginWithEmailParams(
          email: 'moa@example.com',
          password: ' moamoa123',
        ),
      );

      expect(repository.logins, [
        (email: 'moa@example.com', password: ' moamoa123'),
      ]);
    });

    test('로그인 성공 시 서버에서 받은 토큰을 돌려준다', () async {
      final loginWithEmail = LoginWithEmailImpl(authRepository: repository);
      repository.loginResult = const Jwt(
        accessToken: 'access-abc',
        refreshToken: 'refresh-xyz',
      );

      final tokens = await loginWithEmail(
        const LoginWithEmailParams(
          email: 'moa@example.com',
          password: 'moamoa123',
        ),
      );

      expect(tokens.accessToken, 'access-abc');
      expect(tokens.refreshToken, 'refresh-xyz');
    });

    test('로그인에 실패하면 예외가 그대로 전달된다', () async {
      final loginWithEmail = LoginWithEmailImpl(authRepository: repository);
      final exception = Exception('로그인 실패');
      repository.error = exception;

      await expectLater(
        () => loginWithEmail(
          const LoginWithEmailParams(
            email: 'moa@example.com',
            password: 'moamoa123',
          ),
        ),
        throwsA(same(exception)),
      );
    });
  });
}
