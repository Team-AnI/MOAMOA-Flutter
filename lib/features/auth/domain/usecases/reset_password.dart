import 'package:moamoa/core/usecases/usecase.dart';

import '../repositories/auth_repository.dart';

/// ResetPassword 전용 파라미터
final class ResetPasswordParams extends Params {
  const ResetPasswordParams({required this.token, required this.newPassword});

  /// 메일 링크의 token 값
  final String token;
  final String newPassword;

  @override
  List<Object?> get props => [token, newPassword];

  @override
  String toString() => 'ResetPasswordParams(token: ***, newPassword: ***)';
}

/// 새 비밀번호 설정 (7-6). 성공하면 이 기기의 토큰을 지웁니다. 새 비밀번호로 다시 로그인해야 합니다.
abstract class ResetPassword extends Usecase<void, ResetPasswordParams> {}

final class ResetPasswordImpl implements ResetPassword {
  ResetPasswordImpl({required AuthRepository authRepository})
    : _authRepository = authRepository;

  final AuthRepository _authRepository;

  /// 서버에 요청만 합니다. 비밀번호 규칙 확인은 화면이 끝낸 값이 들어옵니다.
  /// 비밀번호는 공백을 빼지 않고 그대로 보냅니다.
  @override
  Future<void> call(ResetPasswordParams params) {
    return _authRepository.resetPassword(
      token: params.token,
      newPassword: params.newPassword,
    );
  }
}
