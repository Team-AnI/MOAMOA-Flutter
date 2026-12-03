import 'package:moamoa/core/usecases/usecase.dart';

import '../repositories/auth_repository.dart';

/// Logout 전용 파라미터
final class LogoutParams extends Params {
  const LogoutParams({required this.isSameSession});

  /// 로그아웃을 시작한 로그인 상태가 지금도 그대로인지
  ///
  /// 요청하는 사이 다른 계정으로 로그인했으면 false 입니다.
  final bool Function() isSameSession;

  @override
  List<Object?> get props => [];
}

/// 로그아웃 (7-4). 서버 요청이 실패해도 오류를 던지지 않습니다. 이 기기의 토큰 삭제는 호출한 쪽이 합니다.
abstract class Logout extends Usecase<void, LogoutParams> {}

final class LogoutImpl implements Logout {
  LogoutImpl({required AuthRepository authRepository})
    : _authRepository = authRepository;

  final AuthRepository _authRepository;

  @override
  Future<void> call(LogoutParams params) =>
      _authRepository.logout(isSameSession: params.isSameSession);
}
