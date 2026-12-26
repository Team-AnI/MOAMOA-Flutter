import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/core/usecases/usecase.dart';

import '../entities/my_account.dart';
import '../repositories/auth_repository.dart';

/// UpdateMyProfile 전용 파라미터
final class UpdateMyProfileParams extends Params {
  const UpdateMyProfileParams({
    required this.name,
    required this.phone,
    required this.color,
  });

  final String name;

  /// 선택 입력. null 이거나 비어 있으면 저장된 휴대폰 번호를 지웁니다.
  final String? phone;
  final ProfileColor color;

  @override
  List<Object?> get props => [name, phone, color];

  @override
  String toString() =>
      'UpdateMyProfileParams(name: $name, phone: ***, color: $color)';
}

/// 프로필 편집 (7-8). 이름·휴대폰·프로필 색을 저장하고 바뀐 내 정보를 돌려줍니다.
abstract class UpdateMyProfile
    extends Usecase<MyAccount, UpdateMyProfileParams> {}

final class UpdateMyProfileImpl implements UpdateMyProfile {
  UpdateMyProfileImpl({required AuthRepository authRepository})
    : _authRepository = authRepository;

  final AuthRepository _authRepository;

  /// 서버에 요청만 합니다. 이름·휴대폰 규칙 확인과 앞뒤 공백 제거는 화면이 끝낸 값이 들어옵니다.
  /// 휴대폰 번호가 비어 있으면 저장된 번호를 지우도록 보냅니다.
  @override
  Future<MyAccount> call(UpdateMyProfileParams params) {
    return _authRepository.updateMyProfile(
      name: params.name,
      phone: (params.phone?.isNotEmpty ?? false) ? params.phone : null,
      color: params.color,
    );
  }
}
