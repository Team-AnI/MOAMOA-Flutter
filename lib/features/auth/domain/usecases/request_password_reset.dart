import 'package:moamoa/core/usecases/usecase.dart';

import '../repositories/auth_repository.dart';

/// RequestPasswordReset 전용 파라미터
final class RequestPasswordResetParams extends Params {
  const RequestPasswordResetParams({required this.email});

  final String email;

  @override
  List<Object?> get props => [email];

  @override
  String toString() => 'RequestPasswordResetParams(email: $email)';
}

/// 비밀번호 재설정 메일 요청 (7-5)
abstract class RequestPasswordReset
    extends Usecase<void, RequestPasswordResetParams> {}

final class RequestPasswordResetImpl implements RequestPasswordReset {
  RequestPasswordResetImpl({required AuthRepository authRepository})
    : _authRepository = authRepository;

  final AuthRepository _authRepository;

  /// 서버에 요청만 합니다. 이메일 형식 확인과 공백 제거는 화면이 끝낸 값이 들어옵니다.
  @override
  Future<void> call(RequestPasswordResetParams params) {
    return _authRepository.requestPasswordResetEmail(email: params.email);
  }
}
