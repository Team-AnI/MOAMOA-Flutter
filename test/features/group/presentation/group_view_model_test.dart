import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/group/domain/entities/current_group.dart';
import 'package:moamoa/features/group/domain/entities/group.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/domain/repositories/group_repository.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';
import 'package:moamoa/features/group/presentation/viewmodels/group_view_model.dart';

import '../fake_group_repository.dart';

void main() {
  group(GroupViewModel, () {
    late FakeGroupRepository repository;
    late ProviderContainer container;
    setUp(() {
      repository = FakeGroupRepository();
      container = ProviderContainer(
        overrides: [groupRepositoryProvider.overrideWithValue(repository)],
      );
    });
    tearDown(() => container.dispose());

    test('가입에 성공하면 선택한 모임과 제출 완료 상태를 한 번에 알린다', () async {
      final changes = <(bool, int?)>[];
      container.listen(groupProvider, (_, next) {
        changes.add((next.isSubmitting, next.currentGroup?.group.id));
      });
      await container.read(groupProvider.notifier).join('CODE');
      expect(changes, [(true, null), (false, 1)]);
    });

    test('소개 없는 목록 응답이 선택된 모임 상세 소개를 지우지 않는다', () async {
      final detail = makeGroup(MemberRole.admin);
      repository.groups = [detail];
      final vm = container.read(groupProvider.notifier);
      await vm.selectGroup(1);
      repository.groups = [
        CurrentGroup(
          group: const Group(
            id: 1,
            name: '변경된 이름',
            description: null,
            memberCount: 5,
          ),
          membership: detail.membership,
        ),
      ];
      await vm.loadGroups();
      final selected = container.read(groupProvider).currentGroup!;
      expect(selected.group.description, '소개');
      expect(selected.group.name, '변경된 이름');
      expect(selected.group.memberCount, 5);
    });
    test('내 모임 목록을 불러오고 선택한 모임이 삭제되면 선택을 해제한다', () async {
      final group = makeGroup(MemberRole.admin);
      repository.groups = [group];
      final notifier = container.read(groupProvider.notifier);
      await notifier.loadGroups();
      await notifier.selectGroup(group.group.id);
      expect(container.read(groupProvider).currentGroup, same(group));
      repository.groups = [];
      await notifier.loadGroups();
      expect(container.read(groupProvider).groups, isEmpty);
      expect(container.read(groupProvider).currentGroup, isNull);
    });

    test('목록 로딩 실패 시 기존 모임 정보를 보존한다', () async {
      final group = makeGroup(MemberRole.member);
      repository.groups = [group];
      final notifier = container.read(groupProvider.notifier);
      await notifier.loadGroups();
      await notifier.selectGroup(group.group.id);
      repository.loadFailure = const GroupFailure(
        GroupFailureReason.unavailable,
      );
      await notifier.loadGroups();
      expect(container.read(groupProvider).currentGroup, same(group));
      expect(container.read(groupProvider).groups, contains(group));
      expect(container.read(groupProvider).isLoading, isFalse);
      expect(container.read(groupProvider).errorMessage, isNotNull);
    });

    test('필수 입력이 비어 있으면 저장소를 호출하지 않는다', () async {
      await expectLater(
        container
            .read(groupProvider.notifier)
            .create(name: ' ', description: '소개'),
        throwsA(
          isA<GroupFailure>().having(
            (error) => error.reason,
            'reason',
            GroupFailureReason.validation,
          ),
        ),
      );
      expect(repository.createCalls, 0);
      expect(container.read(groupProvider).errorMessage, isNull);
    });

    test('생성 중 중복 요청을 막고 성공한 모임을 선택한다', () async {
      final notifier = container.read(groupProvider.notifier);
      final first = notifier.create(name: ' 모임 ', description: ' 소개 ');
      expect(container.read(groupProvider).isSubmitting, isTrue);
      expect(await notifier.create(name: '모임', description: '소개'), isNull);
      expect(repository.createCalls, 1);
      expect(repository.lastName, '모임');
      expect(repository.lastDescription, '소개');
      final group = makeGroup(MemberRole.admin);
      repository.pendingCreate.complete(group);
      expect(await first, same(group));
      expect(container.read(groupProvider).currentGroup, same(group));
      expect(container.read(groupProvider).groups, contains(group));
      expect(container.read(groupProvider).isSubmitting, isFalse);
    });

    for (final reason in [
      GroupFailureReason.invalidCode,
      GroupFailureReason.alreadyJoined,
    ]) {
      test('가입 실패 $reason 시 현재 모임을 변경하지 않는다', () async {
        repository.joinFailure = GroupFailure(reason);
        await expectLater(
          container.read(groupProvider.notifier).join('CODE'),
          throwsA(
            isA<GroupFailure>().having(
              (error) => error.reason,
              'reason',
              reason,
            ),
          ),
        );
        expect(container.read(groupProvider).currentGroup, isNull);
        expect(container.read(groupProvider).errorMessage, isNull);
        expect(container.read(groupProvider).isSubmitting, isFalse);
      });
    }

    test('가입 성공 시 일반 구성원 모임을 선택한다', () async {
      await container.read(groupProvider.notifier).join('CODE');
      expect(
        container.read(groupProvider).currentGroup!.canViewInviteCode,
        isFalse,
      );
    });
    test('관리자의 초대 코드를 ViewModel에서 조회한다', () async {
      final group = makeGroup(MemberRole.admin);
      repository.groups = [group];
      final viewModel = container.read(groupProvider.notifier);
      await viewModel.selectGroup(group.group.id);
      expect(await viewModel.getInviteCode(), 'CODE');
    });

    test('일반 구성원의 초대 코드 조회는 권한 오류로 처리한다', () async {
      final group = makeGroup(MemberRole.member);
      repository.groups = [group];
      final viewModel = container.read(groupProvider.notifier);
      await viewModel.selectGroup(group.group.id);
      expect(await viewModel.getInviteCode(), isNull);
      expect(
        container.read(groupProvider).failureReason,
        GroupFailureReason.forbidden,
      );
      expect(container.read(groupProvider).currentGroup, same(group));
    });
    for (final entry in {
      GroupFailureReason.notFound: GroupFailureReason.invalidCode,
      GroupFailureReason.conflict: GroupFailureReason.alreadyJoined,
    }.entries) {
      test('${entry.key} 가입 오류를 폼의 안내 의미로 변환해 전달한다', () async {
        repository.joinFailure = GroupFailure(entry.key);
        await expectLater(
          container.read(groupProvider.notifier).join('CODE'),
          throwsA(
            isA<GroupFailure>().having(
              (error) => error.reason,
              'reason',
              entry.value,
            ),
          ),
        );
        expect(container.read(groupProvider).failureReason, isNull);
      });
    }
    test('생성 중과 실패 후에도 목록 조회 오류·선택·목록을 유지한다', () async {
      final group = makeGroup(MemberRole.member);
      repository.groups = [group];
      final vm = container.read(groupProvider.notifier);
      await vm.loadGroups();
      await vm.selectGroup(group.group.id);
      repository.loadFailure = const GroupFailure(
        GroupFailureReason.unavailable,
      );
      await vm.loadGroups();
      final previous = container.read(groupProvider);
      final request = vm.create(name: '새 모임', description: '소개');
      expect(container.read(groupProvider).isSubmitting, isTrue);
      expect(container.read(groupProvider).errorMessage, previous.errorMessage);
      expect(
        container.read(groupProvider).failureReason,
        previous.failureReason,
      );
      final failure = expectLater(request, throwsA(isA<GroupFailure>()));
      repository.pendingCreate.completeError(
        const GroupFailure(GroupFailureReason.validation),
      );
      await failure;
      final current = container.read(groupProvider);
      expect(current.groups, previous.groups);
      expect(current.currentGroup, previous.currentGroup);
      expect(current.errorMessage, previous.errorMessage);
      expect(current.failureReason, previous.failureReason);
      expect(current.isSubmitting, isFalse);
    });

    test('가입 성공은 모임을 반영하고 목록 조회 오류는 실제 재조회 성공 때 해제한다', () async {
      final vm = container.read(groupProvider.notifier);
      repository.loadFailure = const GroupFailure(
        GroupFailureReason.unavailable,
      );
      await vm.loadGroups();
      final message = container.read(groupProvider).errorMessage;
      final joined = await vm.join('CODE');
      expect(joined, isNotNull);
      expect(container.read(groupProvider).groups, contains(joined));
      expect(container.read(groupProvider).currentGroup, joined);
      expect(container.read(groupProvider).errorMessage, message);
      repository.loadFailure = null;
      repository.groups = [joined!];
      await vm.loadGroups();
      expect(container.read(groupProvider).errorMessage, isNull);
      expect(container.read(groupProvider).failureReason, isNull);
    });
  });
}
