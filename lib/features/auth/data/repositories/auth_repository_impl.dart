import 'package:dio/dio.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/network/dio_exception_mapper.dart';
import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/core/storage/token_storage.dart';

import '../../domain/entities/my_account.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/jwt_model.dart';
import '../models/login_request.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource authRemoteDataSource,
    required TokenStorage tokenStorage,
  }) : _authRemoteDataSource = authRemoteDataSource,
       _tokenStorage = tokenStorage;

  final AuthRemoteDataSource _authRemoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<Jwt> signUp({
    required String name,
    required String email,
    required String password,
    String? phone,
    required bool agreedToTerms,
  }) => throw UnimplementedError();

  @override
  Future<Jwt> login({required String email, required String password}) =>
      _guard(() async {
        final model = await _authRemoteDataSource.login(
          LoginRequest(email: email, password: password),
        );
        final tokens = model.toEntity();
        await _tokenStorage.save(tokens);
        return tokens;
      });

  @override
  Future<void> requestPasswordResetEmail({required String email}) =>
      throw UnimplementedError();

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) => throw UnimplementedError();

  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<void> withdraw({required String password}) =>
      throw UnimplementedError();

  @override
  Future<MyAccount> getMyAccount() => throw UnimplementedError();

  @override
  Future<MyAccount> updateMyProfile({
    required String name,
    required String? phone,
    required ProfileColor color,
  }) => throw UnimplementedError();

  @override
  Future<void> updateProfileColor({required ProfileColor color}) =>
      throw UnimplementedError();

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw e.toAppFailure();
    } on FormatException {
      throw const AppFailure.unexpected();
    } on TypeError {
      throw const AppFailure.unexpected();
    }
  }
}
