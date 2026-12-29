import '../../../../core/usecases/usecase.dart';
import 'params/get_group_invite_code_params.dart';

/// 활성 코드를 반환하고, 비활성 상태의 null과 조회 실패를 구분합니다.
abstract class GetGroupInviteCode
    extends Usecase<String?, GetGroupInviteCodeParams> {}
