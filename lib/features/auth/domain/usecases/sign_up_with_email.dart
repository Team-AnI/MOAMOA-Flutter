import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/core/usecases/usecase.dart';

import '../repositories/auth_repository.dart';

/// SignUpWithEmail 전용 파라미터
final class SignUpWithEmailParams extends Params {
  const SignUpWithEmailParams({
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.agreedToTerms,
  });

  final String name;
  final String email;
  final String password;

  /// 선택 입력. null 이거나 비어 있으면 보내지 않습니다.
  final String? phone;

  /// 이용약관과 개인정보 처리방침에 모두 동의했는지
  final bool agreedToTerms;

  @override
  List<Object?> get props => [name, email, password, phone, agreedToTerms];

  @override
  String toString() =>
      'SignUpWithEmailParams(name: $name, email: $email, password: ***, '
      'phone: ***, agreedToTerms: $agreedToTerms)';
}

/// 회원가입 (7-1). 성공하면 발급된 토큰을 반환합니다.
abstract class SignUpWithEmail extends Usecase<Jwt, SignUpWithEmailParams> {}

final class SignUpWithEmailImpl implements SignUpWithEmail {
  SignUpWithEmailImpl({required AuthRepository authRepository})
    : _authRepository = authRepository;

  final AuthRepository _authRepository;

  /// 서버에 요청만 합니다. 입력 규칙과 약관 동의 확인, 이름·이메일·휴대폰의 공백 제거는 화면이 끝낸 값이 들어옵니다.
  /// 비밀번호는 공백을 빼지 않고 그대로 보냅니다. 휴대폰 번호가 비어 있으면 보내지 않습니다.
  @override
  Future<Jwt> call(SignUpWithEmailParams params) {
    return _authRepository.signUp(
      name: params.name,
      email: params.email,
      password: params.password,
      phone: (params.phone?.isNotEmpty ?? false) ? params.phone : null,
      agreedToTerms: params.agreedToTerms,
    );
  }
}
