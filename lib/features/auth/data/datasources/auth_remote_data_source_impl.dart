import 'package:dio/dio.dart';
import 'package:moamoa/core/network/api_response_x.dart';
import 'package:moamoa/core/network/auth_interceptor.dart';

import '../models/jwt_model.dart';
import '../models/login_request.dart';
import 'auth_remote_data_source.dart';

/// 회원·인증 API 를 Dio 로 호출합니다.
///
/// 로그인 전에 부르는 API 라 인증이 필요 없는 요청([noAuthExtra])으로 보냅니다.
/// 실패 응답은 Dio 가 던지는 DioException 을 그대로 Repository 로 전달합니다.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  final Dio _dio;

  static final _noAuth = Options(extra: noAuthExtra);

  @override
  Future<JwtModel> login(LoginRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/login',
      data: request.toJson(),
      options: _noAuth,
    );
    final data = response.data;
    if (data == null) throw response.badResponse();
    final model = JwtModel.fromJson(data);
    if (model.accessToken.trim().isEmpty || model.refreshToken.trim().isEmpty) {
      throw response.badResponse();
    }
    return model;
  }
}
