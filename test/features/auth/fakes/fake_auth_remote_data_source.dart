import 'package:moamoa/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:moamoa/features/auth/data/models/jwt_model.dart';
import 'package:moamoa/features/auth/data/models/login_request.dart';
import 'package:moamoa/features/auth/data/models/logout_request.dart';
import 'package:moamoa/features/auth/data/models/my_account_model.dart';
import 'package:moamoa/features/auth/data/models/password_reset_mail_request.dart';
import 'package:moamoa/features/auth/data/models/password_reset_request.dart';
import 'package:moamoa/features/auth/data/models/sign_up_request.dart';
import 'package:moamoa/features/auth/data/models/update_me_request.dart';
import 'package:moamoa/features/auth/data/models/update_my_profile_request.dart';
import 'package:moamoa/features/auth/data/models/withdrawal_request.dart';

/// 서버 대신 요청을 기록하는 테스트용 데이터소스
class FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  /// 값이 있으면 모든 요청이 이 예외로 실패합니다.
  Exception? error;

  /// login·signUp 이 반환할 모델
  JwtModel jwtModel = const JwtModel(
    accessToken: 'access-token',
    refreshToken: 'refresh-token',
  );

  /// 로그인을 요청한 이메일·비밀번호 (호출 순서대로)
  final List<({String email, String password})> logins = [];

  @override
  Future<JwtModel> login(LoginRequest request) async {
    logins.add((email: request.email, password: request.password));
    if (error != null) throw error!;
    return jwtModel;
  }

  @override
  Future<JwtModel> signUp(SignUpRequest request) => throw UnimplementedError();

  @override
  Future<void> logout(LogoutRequest request) => throw UnimplementedError();

  @override
  Future<void> requestPasswordResetMail(PasswordResetMailRequest request) =>
      throw UnimplementedError();

  @override
  Future<void> resetPassword(PasswordResetRequest request) =>
      throw UnimplementedError();

  @override
  Future<MyAccountModel> getMe() => throw UnimplementedError();

  @override
  Future<void> updateMe(UpdateMeRequest request) => throw UnimplementedError();

  @override
  Future<void> withdraw(WithdrawalRequest request) =>
      throw UnimplementedError();

  @override
  Future<MyAccountModel> updateMyProfile(UpdateMyProfileRequest request) =>
      throw UnimplementedError();
}
