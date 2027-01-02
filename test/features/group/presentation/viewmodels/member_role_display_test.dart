import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/group/domain/entities/group_member_profile.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/presentation/viewmodels/group_list_display_state.dart';
import 'package:moamoa/features/group/presentation/viewmodels/group_list_preferences.dart';
import 'package:moamoa/features/group/presentation/viewmodels/group_members_state.dart';
import 'package:moamoa/features/group/presentation/viewmodels/group_state.dart';
import 'package:moamoa/features/group/presentation/viewmodels/member_role_display.dart';

import '../../fake_group_repository.dart';

void main() {
  group('모임 역할 표시', () {
    for (final entry in {
      MemberRole.owner: (description: '메인 관리자', label: '메인 관리자'),
      MemberRole.admin: (
        description: 'ADMIN',
        label: groupOwnerRoleEnabled ? '부관리자' : '관리자',
      ),
      MemberRole.member: (description: '일반 구성원', label: '구성원'),
      MemberRole.unknown: (description: '알 수 없는 역할', label: '알 수 없는 역할'),
    }.entries) {
      test('${entry.value.description} 상태에서 구성원과 모임 메뉴에 같은 역할 문구를 표시한다', () {
        final profile = GroupMemberProfile(memberId: 3, role: entry.key);
        final current = makeGroup(entry.key);
        final display = GroupListDisplayState(
          source: GroupState(groups: [current]),
          preferences: const GroupListPreferences(),
        );

        expect(profile.roleLabel, entry.value.label);
        expect(display.menuSubtitle(current), entry.value.label);
      });
    }

    test('나가기 안내는 메인 관리자와 현재 서버 정책의 ADMIN을 구분한다', () {
      expect(MemberRole.owner.leaveMenuSubtitle, '메인 관리자를 넘긴 뒤 나갈 수 있어요');
      expect(
        MemberRole.admin.leaveMenuSubtitle,
        groupOwnerRoleEnabled ? '나가기 기능 연결 후 사용할 수 있어요' : '관리자는 모임을 나갈 수 없어요',
      );
    });
  });
}
