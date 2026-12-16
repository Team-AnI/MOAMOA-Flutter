import 'package:dio/dio.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/core/errors/dio_exception_mapper.dart';
import 'package:moamoa/core/storage/jwt.dart';

import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/jwt_model.dart';
import '../models/login_request.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource authRemoteDataSource,
  }) : _authRemoteDataSource = authRemoteDataSource;

  final AuthRemoteDataSource _authRemoteDataSource;

  @override
  Future<Jwt> login({required String email, required String password}) {
    return _guard(
      () async {
        final result = await _authRemoteDataSource.login(
          LoginRequest(email: email, password: password),
        );
        return result.toEntity();
      },
    );
  }

  /// Dio 오류와 응답 해석 실패를 공통 예외 ApiException 으로 바꿉니다.
  ///
  /// 성공 응답의 필드가 빠졌거나 타입이 다르면 fromJson 이 TypeError·FormatException 을 던지므로
  /// unknown 으로 바꿔 화면이 요청 중 상태에 머물지 않게 합니다.
  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw e.toApiException();
    } on FormatException {
      throw const ApiException(code: ApiErrorCode.unknown);
    } on TypeError {
      throw const ApiException(code: ApiErrorCode.unknown);
    }
  }
}
