import 'package:moamoa/core/storage/jwt.dart';

import '../repositories/auth_repository.dart';
import 'login_with_email.dart';
import 'params/login_with_email_params.dart';

final class LoginWithEmailImpl implements LoginWithEmail {
  LoginWithEmailImpl({required AuthRepository authRepository})
    : _authRepository = authRepository;

  final AuthRepository _authRepository;

  @override
  Future<Jwt> call(LoginWithEmailParams params) {
    return _authRepository.login(
      email: params.email,
      password: params.password,
    );
  }
}
