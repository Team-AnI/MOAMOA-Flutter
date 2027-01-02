import '../../domain/entities/member_role.dart';

/// 화면에 표시할 역할 문구를 관리합니다. 작업 권한은 도메인에서 판단합니다.
extension MemberRoleDisplayX on MemberRole {
  String get displayLabel => switch (this) {
    MemberRole.owner => '메인 관리자',
    MemberRole.admin => groupOwnerRoleEnabled ? '부관리자' : '관리자',
    MemberRole.member => '구성원',
    MemberRole.unknown => '알 수 없는 역할',
  };

  String get leaveMenuSubtitle => switch (this) {
    MemberRole.owner => '메인 관리자를 넘긴 뒤 나갈 수 있어요',
    MemberRole.admin when !groupOwnerRoleEnabled => '관리자는 모임을 나갈 수 없어요',
    _ => '나가기 기능 연결 후 사용할 수 있어요',
  };
}
