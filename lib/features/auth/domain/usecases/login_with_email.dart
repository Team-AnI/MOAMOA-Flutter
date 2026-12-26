import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/core/usecases/usecase.dart';

import '../repositories/auth_repository.dart';

/// LoginWithEmail 전용 파라미터
final class LoginWithEmailParams extends Params {
  const LoginWithEmailParams({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];

  @override
  String toString() => 'LoginWithEmailParams(email: $email, password: ***)';
}

/// 이메일·비밀번호 로그인 (7-2). 성공하면 발급된 토큰을 반환합니다.
abstract class LoginWithEmail extends Usecase<Jwt, LoginWithEmailParams> {}

final class LoginWithEmailImpl implements LoginWithEmail {
  LoginWithEmailImpl({required AuthRepository authRepository})
    : _authRepository = authRepository;

  final AuthRepository _authRepository;

  /// 서버에 요청만 합니다. 이메일 형식 확인과 공백 제거, 비밀번호 입력 확인은 화면이 끝낸 값이 들어옵니다.
  /// 비밀번호는 공백을 빼지 않고 그대로 보냅니다.
  @override
  Future<Jwt> call(LoginWithEmailParams params) {
    return _authRepository.login(
      email: params.email,
      password: params.password,
    );
  }
}
