import '../entities/current_group.dart';
import '../entities/group.dart';
import '../entities/group_failure.dart';
import '../entities/group_member_profile.dart';
import '../usecases/params/create_group_params.dart';

export '../entities/group_failure.dart';
export '../entities/group_failure_reason.dart';
export '../usecases/params/create_group_params.dart';

/// 구현체는 인증된 사용자의 모임만 반환하고 서버에서 권한을 검증합니다.
abstract interface class GroupRepository {
  Future<Group> updateGroup({
    required int groupId,
    String? name,
    String? description,
  });
  Future<void> deleteGroup({required int groupId});
  Future<List<CurrentGroup>> getMyGroups();
  Future<List<GroupMemberProfile>> getMembersByGroupId({required int groupId});
  Future<CurrentGroup> getGroup(int groupId);
  Future<CurrentGroup> createGroup(CreateGroupParams params);

  /// 유효하지 않은 코드, 이미 가입한 모임은 [GroupFailure]로 구분합니다.
  Future<CurrentGroup> joinGroup({required String inviteCode});

  /// 활성 초대 코드를 반환합니다. 비활성 상태는 정상 결과인 null로 반환합니다.
  /// 조회 실패는 [GroupFailure]로 전달하며 비활성 상태로 취급하지 않습니다.
  Future<String?> getInviteCode({required int groupId});
}
