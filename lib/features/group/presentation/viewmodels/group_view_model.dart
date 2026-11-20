import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/usecases/no_params.dart';
import '../../domain/entities/current_group.dart';
import '../../domain/entities/group.dart';
import '../../domain/repositories/group_repository.dart';
import '../../domain/usecases/params/delete_group_params.dart';
import '../../domain/usecases/params/get_group_invite_code_params.dart';
import '../../domain/usecases/params/get_group_params.dart';
import '../../domain/usecases/params/join_group_params.dart';
import '../../domain/usecases/params/update_group_params.dart';
import '../providers/group_providers.dart';
import 'group_state.dart';

class GroupViewModel extends Notifier<GroupState> {
  /// 다시 만들어질 때마다 올라가는 번호입니다.
  ///
  /// `ref.invalidate` 는 같은 Notifier 에서 [build] 만 다시 실행하므로 `ref.mounted` 는 계속 true 입니다.
  /// 로그인한 계정이 바뀌어 상태를 비운 뒤에는, 이전 계정에서 시작한 요청의 늦은 응답이
  /// 새 상태를 덮지 못하게 요청을 시작할 때의 번호와 비교합니다.
  int _generation = 0;

  @override
  GroupState build() {
    _generation++;
    return const GroupState();
  }

  bool _isCurrent(int generation) => ref.mounted && generation == _generation;

  Future<void> loadGroups() async {
    if (state.isLoading || state.isSubmitting) return;
    final previous = state;
    final generation = _generation;
    state = GroupState(
      groups: previous.groups,
      currentGroup: previous.currentGroup,
      isLoading: true,
    );
    try {
      final groups = await ref.read(getMyGroupsProvider)(const NoParams());
      if (!_isCurrent(generation)) return;
      CurrentGroup? selected;
      for (final group in groups) {
        if (group.group.id == previous.currentGroup?.group.id) {
          selected = CurrentGroup(
            group: Group(
              id: group.group.id,
              name: group.group.name,
              description:
                  group.group.description ??
                  previous.currentGroup!.group.description,
              memberCount: group.group.memberCount,
            ),
            membership: group.membership,
          );
        }
      }
      state = GroupState(
        groups: List.unmodifiable(groups),
        currentGroup: selected,
      );
    } on Exception catch (error) {
      if (!_isCurrent(generation)) return;
      state = GroupState(
        groups: previous.groups,
        currentGroup: previous.currentGroup,
        errorMessage: _message(error),
        failureReason: error is GroupFailure ? error.reason : null,
      );
    }
  }

  Future<bool> selectGroup(int groupId) async {
    if (state.isSubmitting || state.isLoading) return false;
    final previous = state;
    final generation = _generation;
    state = GroupState(
      groups: previous.groups,
      currentGroup: previous.currentGroup,
      isLoading: true,
    );
    try {
      final current = await ref.read(getGroupProvider)(
        GetGroupParams(groupId: groupId),
      );
      if (!_isCurrent(generation)) return false;
      final groups = previous.groups
          .map((entry) => entry.group.id == current.group.id ? current : entry)
          .toList();
      state = GroupState(
        groups: List.unmodifiable(groups),
        currentGroup: current,
      );
      return true;
    } on Exception catch (error) {
      if (_isCurrent(generation)) {
        state = GroupState(
          groups: previous.groups,
          currentGroup: previous.currentGroup,
          errorMessage: _message(error),
          failureReason: error is GroupFailure ? error.reason : null,
        );
      }
      return false;
    }
  }

  Future<CurrentGroup?> create({
    required String name,
    required String description,
  }) {
    return _submit(
      () => ref.read(createGroupProvider)(
        CreateGroupParams(name: name, description: description),
      ),
    );
  }

  Future<CurrentGroup?> join(String inviteCode) {
    return _submit(() async {
      try {
        return await ref.read(joinGroupProvider)(
          JoinGroupParams(inviteCode: inviteCode),
        );
      } on GroupFailure catch (error) {
        // 서버 오류를 가입 화면의 안내 의미로 해석합니다.
        throw GroupFailure(switch (error.reason) {
          GroupFailureReason.notFound => GroupFailureReason.invalidCode,
          GroupFailureReason.conflict => GroupFailureReason.alreadyJoined,
          _ => error.reason,
        });
      }
    });
  }

  Future<CurrentGroup?> _submit(Future<CurrentGroup> Function() action) async {
    if (state.isSubmitting || state.isLoading) return null;
    final previous = state;
    final generation = _generation;
    state = GroupState(
      groups: previous.groups,
      currentGroup: previous.currentGroup,
      isSubmitting: true,
    );
    try {
      final current = await action();
      if (!_isCurrent(generation)) return null;
      final exists = previous.groups.any(
        (entry) => entry.group.id == current.group.id,
      );
      final groups = exists
          ? previous.groups
                .map(
                  (entry) =>
                      entry.group.id == current.group.id ? current : entry,
                )
                .toList()
          : [...previous.groups, current];
      state = GroupState(
        groups: List.unmodifiable(groups),
        currentGroup: current,
      );
      return current;
    } on Exception catch (error) {
      if (_isCurrent(generation)) {
        state = GroupState(
          groups: previous.groups,
          currentGroup: previous.currentGroup,
          errorMessage: _message(error),
          failureReason: error is GroupFailure ? error.reason : null,
        );
      }
      return null;
    }
  }

  Future<CurrentGroup?> update({
    required String name,
    required String description,
  }) {
    final current = state.currentGroup;
    if (current == null) return Future.value(null);
    final changedName = name.trim() == current.group.name ? null : name.trim();
    final changedDescription = description == (current.group.description ?? '')
        ? null
        : description;
    if (changedName == null && changedDescription == null) {
      return Future.value(null);
    }
    return _submit(() async {
      final updated = await ref.read(updateGroupProvider)(
        UpdateGroupParams(
          currentGroup: current,
          name: changedName,
          description: changedDescription,
        ),
      );
      if (updated.id != current.group.id) {
        throw const GroupFailure(GroupFailureReason.invalidResponse);
      }
      return current.copyWith(
        group: updated.copyWith(memberCount: current.group.memberCount),
      );
    });
  }

  Future<bool> deleteCurrentGroup() async {
    final current = state.currentGroup;
    if (current == null || state.isSubmitting || state.isLoading) return false;
    final previous = state;
    final generation = _generation;
    state = previous.copyWith(
      isSubmitting: true,
      errorMessage: null,
      failureReason: null,
    );
    try {
      await ref.read(deleteGroupProvider)(
        DeleteGroupParams(currentGroup: current),
      );
    } on GroupFailure catch (error) {
      if (error.reason != GroupFailureReason.notFound) {
        if (_isCurrent(generation)) {
          state = previous.copyWith(
            isSubmitting: false,
            errorMessage: _message(error),
            failureReason: error.reason,
          );
        }
        return false;
      }
    } on Exception catch (error) {
      if (_isCurrent(generation)) {
        state = previous.copyWith(
          isSubmitting: false,
          errorMessage: _message(error),
        );
      }
      return false;
    }
    if (!_isCurrent(generation)) return false;
    state = GroupState(
      groups: previous.groups
          .where((entry) => entry.group.id != current.group.id)
          .toList(growable: false),
    );
    return true;
  }

  Future<String?> getInviteCode() async {
    final current = state.currentGroup;
    if (current == null) return null;
    final generation = _generation;
    try {
      return await ref.read(getGroupInviteCodeProvider)(
        GetGroupInviteCodeParams(currentGroup: current),
      );
    } on Exception catch (error) {
      if (_isCurrent(generation)) {
        state = GroupState(
          groups: state.groups,
          currentGroup: state.currentGroup,
          errorMessage: _message(error),
          failureReason: error is GroupFailure ? error.reason : null,
        );
      }
      return null;
    }
  }

  String _message(Object error) {
    if (error is GroupFailure) {
      return switch (error.reason) {
        GroupFailureReason.invalidResponse => '서버 응답을 표시할 수 없습니다.',
        GroupFailureReason.invalidCode => '유효하지 않은 초대 코드입니다.',
        GroupFailureReason.notFound => '모임을 찾을 수 없습니다. 목록을 새로고침해주세요.',
        GroupFailureReason.unauthorized => '로그인이 필요합니다.',
        GroupFailureReason.validation => '입력 내용을 확인해주세요.',
        GroupFailureReason.alreadyJoined => '이미 참여 중인 모임입니다.',
        GroupFailureReason.forbidden => '모임 관리자 권한이 필요합니다.',
        GroupFailureReason.conflict ||
        GroupFailureReason.unavailable => '요청을 완료하지 못했습니다. 다시 시도해주세요.',
      };
    }
    return '요청을 완료하지 못했습니다. 다시 시도해주세요.';
  }
}
