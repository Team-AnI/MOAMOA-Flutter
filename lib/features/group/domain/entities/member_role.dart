/// 서버의 OWNER 역할 전환이 완료된 환경에서 켭니다.
const groupOwnerRoleEnabled = bool.fromEnvironment('GROUP_OWNER_ROLE_ENABLED');

/// 모임 안에서 구성원이 가진 역할입니다.
enum MemberRole {
  owner,
  admin,
  member,
  unknown;

  static MemberRole fromServer(String value) =>
      tryFromServer(value) ?? MemberRole.unknown;

  static MemberRole? tryFromServer(String value) => switch (value) {
    'OWNER' => MemberRole.owner,
    'ADMIN' => MemberRole.admin,
    'MEMBER' => MemberRole.member,
    _ => null,
  };
}

/// 역할에 따른 기능별 권한입니다.
extension MemberRoleX on MemberRole {
  bool get _isManager => this == MemberRole.owner || this == MemberRole.admin;

  /// 모임 정보 수정과 삭제 권한입니다. 기존 서버에서는 ADMIN도 허용합니다.
  bool get canManageGroup =>
      this == MemberRole.owner ||
      (!groupOwnerRoleEnabled && this == MemberRole.admin);

  bool get canWriteNotices => _isManager;
  bool get canCreateSchedules => _isManager;
  bool get canManageSchedules => _isManager;
  bool get canConfirmSchedules => _isManager;
  bool get canViewInviteCode => _isManager;
}
