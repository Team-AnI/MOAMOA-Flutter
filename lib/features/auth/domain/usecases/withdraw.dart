import 'package:moamoa/core/usecases/usecase.dart';

import '../repositories/auth_repository.dart';

/// Withdraw 전용 파라미터
final class WithdrawParams extends Params {
  const WithdrawParams({required this.password});

  /// 본인 확인을 위해 다시 입력한 비밀번호
  final String password;

  @override
  List<Object?> get props => [password];

  @override
  String toString() => 'WithdrawParams(password: ***)';
}

/// 회원 탈퇴 (7-9). 비밀번호가 틀리면 validation 오류(400), 혼자 관리자인 모임이나 미납 정산이 있으면 unprocessableEntity 오류(422)입니다.
abstract class Withdraw extends Usecase<void, WithdrawParams> {}

final class WithdrawImpl implements Withdraw {
  WithdrawImpl({required AuthRepository authRepository})
    : _authRepository = authRepository;

  final AuthRepository _authRepository;

  /// 서버에 요청만 합니다. 비밀번호를 입력했는지 확인은 화면이 끝낸 값이 들어옵니다.
  /// 비밀번호는 공백을 빼지 않고 그대로 보냅니다.
  @override
  Future<void> call(WithdrawParams params) {
    return _authRepository.withdraw(password: params.password);
  }
}
