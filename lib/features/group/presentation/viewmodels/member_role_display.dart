import '../../domain/entities/member_role.dart';

/// 화면에 표시할 역할 문구를 관리합니다. 작업 권한은 도메인에서 판단합니다.
extension MemberRoleDisplayX on MemberRole {
  static const _labels = {MemberRole.admin: '관리자', MemberRole.member: '구성원'};

  String get displayLabel => _labels[this] ?? '알 수 없는 역할';
}
