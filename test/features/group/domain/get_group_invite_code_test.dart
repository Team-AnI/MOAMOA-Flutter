import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/domain/repositories/group_repository.dart';
import 'package:moamoa/features/group/domain/usecases/get_group_invite_code.dart';
import 'package:moamoa/features/group/domain/usecases/get_group_invite_code_impl.dart';
import 'package:moamoa/features/group/domain/usecases/params/get_group_invite_code_params.dart';

import '../fake_group_repository.dart';

void main() {
  group(GetGroupInviteCode, () {
    test('관리자가 조회하면 선택한 모임 ID를 전달하고 활성 코드를 반환한다', () async {
      final repository = FakeGroupRepository()..inviteCode = 'A1B2C3D4';
      final GetGroupInviteCode getCode = GetGroupInviteCodeImpl(
        repository: repository,
      );
      final current = makeGroup(MemberRole.admin);
      final selected = current.copyWith(
        group: current.group.copyWith(id: 37),
        membership: current.membership.copyWith(groupId: 37),
      );

      final code = await getCode(
        GetGroupInviteCodeParams(currentGroup: selected),
      );

      expect(code, 'A1B2C3D4');
      expect(repository.inviteCodeCalls, 1);
      expect(repository.lastInviteCodeGroupId, 37);
    });

    test('초대코드가 비활성이면 정상 null을 반환한다', () async {
      final repository = FakeGroupRepository()..inviteCode = null;
      final GetGroupInviteCode getCode = GetGroupInviteCodeImpl(
        repository: repository,
      );

      final code = await getCode(
        GetGroupInviteCodeParams(currentGroup: makeGroup(MemberRole.admin)),
      );

      expect(code, isNull);
      expect(repository.inviteCodeCalls, 1);
    });

    test('조회가 실패하면 비활성 null 대신 원래 실패를 전달한다', () async {
      const failure = GroupFailure(GroupFailureReason.forbidden);
      final repository = FakeGroupRepository()
        ..inviteCode = null
        ..inviteCodeFailure = failure;
      final GetGroupInviteCode getCode = GetGroupInviteCodeImpl(
        repository: repository,
      );

      await expectLater(
        getCode(
          GetGroupInviteCodeParams(currentGroup: makeGroup(MemberRole.admin)),
        ),
        throwsA(same(failure)),
      );
      expect(repository.inviteCodeCalls, 1);
    });

    for (final role in [MemberRole.member, MemberRole.unknown]) {
      test('${role.name} 역할이 조회하면 저장소를 호출하지 않고 권한을 거부한다', () {
        final repository = FakeGroupRepository();
        final GetGroupInviteCode getCode = GetGroupInviteCodeImpl(
          repository: repository,
        );

        expect(
          () =>
              getCode(GetGroupInviteCodeParams(currentGroup: makeGroup(role))),
          throwsA(
            isA<GroupFailure>().having(
              (failure) => failure.reason,
              'reason',
              GroupFailureReason.forbidden,
            ),
          ),
        );
        expect(repository.inviteCodeCalls, 0);
        expect(repository.lastInviteCodeGroupId, isNull);
      });
    }
  });
}
