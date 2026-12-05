import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/auth/domain/usecases/login_with_email.dart';
import 'package:moamoa/features/auth/domain/usecases/request_password_reset.dart';
import 'package:moamoa/features/auth/domain/usecases/reset_password.dart';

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
  });

  group(RequestPasswordReset, () {
    test('이메일로 재설정 메일을 요청한다', () async {
      final requestPasswordReset = RequestPasswordResetImpl(
        authRepository: repository,
      );

      await requestPasswordReset(
        const RequestPasswordResetParams(email: 'moa@example.com'),
      );

      expect(repository.requestedEmails, ['moa@example.com']);
    });
  });

  group(ResetPassword, () {
    test('토큰과 새 비밀번호로 비밀번호 변경을 요청한다', () async {
      final resetPassword = ResetPasswordImpl(authRepository: repository);

      await resetPassword(
        const ResetPasswordParams(token: 'abc', newPassword: 'moamoa123'),
      );

      expect(repository.resets, [(token: 'abc', newPassword: 'moamoa123')]);
    });
  });
}
