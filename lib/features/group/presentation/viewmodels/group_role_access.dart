import 'package:flutter/foundation.dart';

import '../../domain/entities/member_role.dart';

/// 모임에서 내 역할을 확인한 결과입니다. 공지·일정처럼 관리자만 쓰는 기능이 버튼을 보여줄지 정할 때 씁니다.
///
/// 기능별 권한은 각 화면이 [role] 의 `MemberRoleX` 로 직접 읽습니다.
class GroupRoleAccess {
  const GroupRoleAccess({required this.role, required this.retryRole});

  /// 지금 확인이 끝난 내 역할. 확인 중이거나 조회에 실패했으면 null 입니다.
  final MemberRole? role;

  /// 역할 조회에 실패했을 때만 있는 다시 시도 동작. 실패하지 않았으면 null 입니다.
  final VoidCallback? retryRole;
}
