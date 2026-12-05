import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/core/usecases/usecase.dart';
import 'package:moamoa/features/auth/domain/usecases/get_my_account.dart';
import 'package:moamoa/features/auth/domain/usecases/logout.dart';
import 'package:moamoa/features/auth/domain/usecases/request_password_reset.dart';
import 'package:moamoa/features/auth/domain/usecases/reset_password.dart';
import 'package:moamoa/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:moamoa/features/auth/domain/usecases/update_my_profile.dart';
import 'package:moamoa/features/auth/domain/usecases/update_profile_color.dart';
import 'package:moamoa/features/auth/domain/usecases/withdraw.dart';
import 'package:moamoa/features/auth/domain/usecases/login_with_email.dart';
import 'package:moamoa/features/auth/domain/usecases/request_password_reset.dart';
import 'package:moamoa/features/auth/domain/usecases/reset_password.dart';
import 'package:moamoa/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:moamoa/features/auth/domain/usecases/update_my_profile.dart';
import 'package:moamoa/features/auth/domain/usecases/update_profile_color.dart';
import 'package:moamoa/features/auth/domain/usecases/login_with_email.dart';

import '../fakes/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;

  setUp(() => repository = FakeAuthRepository());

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

    test('반환된 토큰을 그대로 돌려준다', () async {
      final loginWithEmail = LoginWithEmailImpl(authRepository: repository);

      final jwt = await loginWithEmail(
        const LoginWithEmailParams(
          email: 'moa@example.com',
          password: 'moamoa123',
        ),
      );

      expect(jwt, repository.jwt);
    });

    test('저장소에서 예외가 발생하면 그대로 전달된다', () async {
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
  group(SignUpWithEmail, () {
    SignUpWithEmailParams params({
      String name = '이서연',
      String email = 'moa@example.com',
      String password = 'moamoa123',
      String phone = '',
      bool agreedToTerms = true,
    }) => SignUpWithEmailParams(
      name: name,
      email: email,
      password: password,
      phone: phone,
      agreedToTerms: agreedToTerms,
    );

    test('입력한 값으로 가입을 요청한다', () async {
      final signUp = SignUpWithEmailImpl(authRepository: repository);

      await signUp(
        params(
          name: '이서연',
          email: 'moa@example.com',
          password: 'moamoa123',
          phone: '010-1234-5678',
        ),
      );

      expect(repository.signUps, [
        (
          name: '이서연',
          email: 'moa@example.com',
          password: 'moamoa123',
          phone: '010-1234-5678',
          agreedToTerms: true,
        ),
      ]);
    });

    test('휴대폰 번호가 비어 있으면 휴대폰 번호 없이 가입을 요청한다', () async {
      final signUp = SignUpWithEmailImpl(authRepository: repository);

      await signUp(params(phone: ''));

      expect(repository.signUps.single.phone, isNull);
    });

    test('반환된 토큰을 그대로 돌려준다', () async {
      final signUp = SignUpWithEmailImpl(authRepository: repository);

      final jwt = await signUp(params());

      expect(jwt, repository.jwt);
    });
  });

  group(UpdateProfileColor, () {
    test('고른 프로필 색으로 저장을 요청한다', () async {
      final updateProfileColor = UpdateProfileColorImpl(
        authRepository: repository,
      );

      await updateProfileColor(
        const UpdateProfileColorParams(color: ProfileColor.blue),
      );

      expect(repository.profileColors, [ProfileColor.blue]);
    });
  });
  group(UpdateMyProfile, () {
    test('입력한 이름·휴대폰·프로필 색으로 프로필 편집을 요청한다', () async {
      final updateMyProfile = UpdateMyProfileImpl(authRepository: repository);

      await updateMyProfile(
        const UpdateMyProfileParams(
          name: '이서연',
          phone: '010-1234-5678',
          color: ProfileColor.gray,
        ),
      );

      expect(repository.profileUpdates, [
        (name: '이서연', phone: '010-1234-5678', color: ProfileColor.gray),
      ]);
    });

    test('휴대폰을 비웠으면 휴대폰 번호를 지우도록 null 로 요청한다', () async {
      final updateMyProfile = UpdateMyProfileImpl(authRepository: repository);

      await updateMyProfile(
        const UpdateMyProfileParams(
          name: '이서연',
          phone: '',
          color: ProfileColor.gray,
        ),
      );

      expect(repository.profileUpdates.single.phone, isNull);
    });

    test('반환된 계정이 편집 내용과 일치한다', () async {
      final updateMyProfile = UpdateMyProfileImpl(authRepository: repository);

      final account = await updateMyProfile(
        const UpdateMyProfileParams(
          name: '이서연',
          phone: '010-1234-5678',
          color: ProfileColor.gray,
        ),
      );

      expect(account.name, '이서연');
      expect(account.phone, '010-1234-5678');
      expect(account.profileColor, ProfileColor.gray);
    });
  });
  group(Withdraw, () {
    test('비밀번호는 그대로 탈퇴를 요청한다', () async {
      final withdraw = WithdrawImpl(authRepository: repository);

      await withdraw(const WithdrawParams(password: 'moamoa123'));

      expect(repository.withdrawals, ['moamoa123']);
    });

    test('서버 오류가 있으면 예외를 던진다', () async {
      final exception = Exception('server error');
      repository.error = exception;
      final withdraw = WithdrawImpl(authRepository: repository);

      await expectLater(
        withdraw(const WithdrawParams(password: 'moamoa123')),
        throwsA(same(exception)),
      );
    });
  });

  group(GetMyAccount, () {
    test('내 정보 조회를 요청하고 결과를 반환한다', () async {
      final getMyAccount = GetMyAccountImpl(authRepository: repository);

      final account = await getMyAccount(const NoParams());

      expect(repository.accountReads, 1);
      expect(account, repository.account);
    });
  });

  group(Logout, () {
    test('로그아웃을 저장소에 전달한다', () async {
      final logout = LogoutImpl(authRepository: repository);

      await logout(const NoParams());

      expect(repository.logouts, 1);
    });

    test('서버 오류가 있어도 예외를 던지지 않는다', () async {
      repository.error = Exception('server error');
      final logout = LogoutImpl(authRepository: repository);

      await expectLater(logout(const NoParams()), completes);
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
  group(SignUpWithEmail, () {
    SignUpWithEmailParams params({
      String name = '이서연',
      String email = 'moa@example.com',
      String password = 'moamoa123',
      String phone = '',
      bool agreedToTerms = true,
    }) => SignUpWithEmailParams(
      name: name,
      email: email,
      password: password,
      phone: phone,
      agreedToTerms: agreedToTerms,
    );

    test('입력한 값으로 가입을 요청한다', () async {
      final signUp = SignUpWithEmailImpl(authRepository: repository);

      await signUp(
        params(
          name: '이서연',
          email: 'moa@example.com',
          password: 'moamoa123',
          phone: '010-1234-5678',
        ),
      );

      expect(repository.signUps, [
        (
          name: '이서연',
          email: 'moa@example.com',
          password: 'moamoa123',
          phone: '010-1234-5678',
          agreedToTerms: true,
        ),
      ]);
    });

    test('휴대폰 번호가 비어 있으면 휴대폰 번호 없이 가입을 요청한다', () async {
      final signUp = SignUpWithEmailImpl(authRepository: repository);

      await signUp(params(phone: ''));

      expect(repository.signUps.single.phone, isNull);
    });
  });

  group(UpdateProfileColor, () {
    test('고른 프로필 색으로 저장을 요청한다', () async {
      final updateProfileColor = UpdateProfileColorImpl(
        authRepository: repository,
      );

      await updateProfileColor(
        const UpdateProfileColorParams(color: ProfileColor.blue),
      );

      expect(repository.profileColors, [ProfileColor.blue]);
    });
  });
  group(UpdateMyProfile, () {
    test('입력한 이름·휴대폰·프로필 색으로 프로필 편집을 요청한다', () async {
      final updateMyProfile = UpdateMyProfileImpl(authRepository: repository);

      await updateMyProfile(
        const UpdateMyProfileParams(
          name: '이서연',
          phone: '010-1234-5678',
          color: ProfileColor.gray,
        ),
      );

      expect(repository.profileUpdates, [
        (name: '이서연', phone: '010-1234-5678', color: ProfileColor.gray),
      ]);
    });

    test('휴대폰을 비웠으면 휴대폰 번호를 지우도록 null 로 요청한다', () async {
      final updateMyProfile = UpdateMyProfileImpl(authRepository: repository);

      await updateMyProfile(
        const UpdateMyProfileParams(
          name: '이서연',
          phone: '',
          color: ProfileColor.gray,
        ),
      );

      expect(repository.profileUpdates.single.phone, isNull);
    });
  });
}
