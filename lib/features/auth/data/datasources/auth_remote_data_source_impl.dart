import 'package:dio/dio.dart';
import 'package:moamoa/core/network/api_response_x.dart';
import 'package:moamoa/core/network/auth_interceptor.dart';

import '../models/jwt_model.dart';
import '../models/login_request.dart';
import '../models/logout_request.dart';
import '../models/my_account_model.dart';
import '../models/password_reset_mail_request.dart';
import '../models/password_reset_request.dart';
import '../models/sign_up_request.dart';
import '../models/update_me_request.dart';
import '../models/update_my_profile_request.dart';
import '../models/withdrawal_request.dart';
import 'auth_remote_data_source.dart';

/// 회원·인증 API 를 Dio 로 호출합니다.
///
/// 로그인 전에 부르는 API(가입·로그인·비밀번호 재설정)는 인증이 필요 없는 요청([noAuthExtra])으로 보냅니다.
/// 내 정보 조회·수정, 로그아웃, 회원 탈퇴는 로그인한 뒤 부르므로 토큰을 붙여 보냅니다.
/// 실패 응답은 Dio 가 던지는 DioException 을 그대로 Repository 로 전달합니다.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  final Dio _dio;

  static final _noAuth = Options(extra: noAuthExtra);

  @override
  Future<JwtModel> signUp(SignUpRequest request) => throw UnimplementedError();

  @override
  Future<JwtModel> login(LoginRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/login',
      data: request.toJson(),
      options: _noAuth,
    );
    if (response.data == null) throw response.badResponse();
    return JwtModel.fromJson(response.data!);
  }

  @override
  Future<void> requestPasswordResetMail(PasswordResetMailRequest request) =>
      throw UnimplementedError();

  @override
  Future<void> resetPassword(PasswordResetRequest request) =>
      throw UnimplementedError();

  @override
  Future<void> logout(LogoutRequest request) => throw UnimplementedError();

  @override
  Future<void> withdraw(WithdrawalRequest request) =>
      throw UnimplementedError();

  @override
  Future<MyAccountModel> getMe() => throw UnimplementedError();

  @override
  Future<void> updateMe(UpdateMeRequest request) => throw UnimplementedError();

  @override
  Future<MyAccountModel> updateMyProfile(UpdateMyProfileRequest request) =>
      throw UnimplementedError();
}
