import 'package:dio/dio.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/network/dio_exception_mapper.dart';
import 'package:moamoa/core/storage/jwt.dart';

import '../../domain/entities/my_account.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/jwt_model.dart';
import '../models/login_request.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({required AuthRemoteDataSource authRemoteDataSource})
    : _authRemoteDataSource = authRemoteDataSource;

  final AuthRemoteDataSource _authRemoteDataSource;

  @override
  Future<Jwt> signUp({
    required String name,
    required String email,
    required String password,
    String? phone,
    required bool agreedToTerms,
  }) => throw UnimplementedError('데이터 계층 PR 에서 구현합니다.');

  @override
  Future<Jwt> login({required String email, required String password}) {
    return _guard(() async {
      final result = await _authRemoteDataSource.login(
        LoginRequest(email: email, password: password),
      );
      return result.toEntity();
    });
  }

  @override
  Future<void> requestPasswordResetEmail({required String email}) =>
      throw UnimplementedError('데이터 계층 PR 에서 구현합니다.');

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) => throw UnimplementedError('데이터 계층 PR 에서 구현합니다.');

  @override
  Future<void> logout() => throw UnimplementedError('데이터 계층 PR 에서 구현합니다.');

  @override
  Future<void> withdraw({required String password}) =>
      throw UnimplementedError('데이터 계층 PR 에서 구현합니다.');

  @override
  Future<MyAccount> getMyAccount() =>
      throw UnimplementedError('데이터 계층 PR 에서 구현합니다.');

  @override
  Future<MyAccount> updateMyProfile({
    required String name,
    required String? phone,
    required ProfileColor color,
  }) => throw UnimplementedError('데이터 계층 PR 에서 구현합니다.');

  @override
  Future<void> updateProfileColor({required ProfileColor color}) =>
      throw UnimplementedError('데이터 계층 PR 에서 구현합니다.');

  /// Dio 오류와 응답 해석 실패를 [AppFailure] 로 바꿉니다.
  ///
  /// 성공 응답의 필드가 빠졌거나 타입이 다르면 fromJson 이 TypeError·FormatException 을 던지므로
  /// UnexpectedFailure 로 바꿔 화면이 요청 중 상태에 머물지 않게 합니다.
  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw e.toAppFailure();
    } on FormatException {
      throw const UnexpectedFailure();
    } on TypeError {
      throw const UnexpectedFailure();
    }
  }
}
