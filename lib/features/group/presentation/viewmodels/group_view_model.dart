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
import '../group_error.dart';
import '../providers/group_providers.dart';
import 'group_state.dart';

class GroupViewModel extends Notifier<GroupState> {
  @override
  GroupState build() => const GroupState();

  Future<void> loadGroups() async {
    if (state.isLoading || state.isSubmitting) return;
    final previous = state;
    state = GroupState(
      groups: previous.groups,
      currentGroup: previous.currentGroup,
      isLoading: true,
    );
    try {
      final groups = await ref.read(getMyGroupsProvider)(const NoParams());
      if (!ref.mounted) return;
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
      if (!ref.mounted) return;
      state = GroupState(
        groups: previous.groups,
        currentGroup: previous.currentGroup,
        errorMessage: groupErrorMessage(error),
        failureReason: error is GroupFailure ? error.reason : null,
      );
    }
  }

  /// 실패 안내를 직접 표시하는 호출자는 [reportFailureInState]를 끌 수 있습니다.
  Future<bool> selectGroup(
    int groupId, {
    bool reportFailureInState = true,
  }) async {
    if (state.isSubmitting || state.isLoading) return false;
    final previous = state;
    state = GroupState(
      groups: previous.groups,
      currentGroup: previous.currentGroup,
      isLoading: true,
    );
    try {
      final current = await ref.read(getGroupProvider)(
        GetGroupParams(groupId: groupId),
      );
      if (!ref.mounted) return false;
      final groups = previous.groups
          .map((entry) => entry.group.id == current.group.id ? current : entry)
          .toList();
      state = GroupState(
        groups: List.unmodifiable(groups),
        currentGroup: current,
      );
      return true;
    } on Exception catch (error) {
      if (ref.mounted) {
        state = reportFailureInState
            ? previous.copyWith(
                errorMessage: groupErrorMessage(error),
                failureReason: error is GroupFailure ? error.reason : null,
              )
            : previous;
      }
      return false;
    } on Error {
      if (ref.mounted) state = previous;
      rethrow;
    }
  }

  Future<CurrentGroup?> create({
    required String name,
    required String description,
  }) {
    return _submitForm(
      () => ref.read(createGroupProvider)(
        CreateGroupParams(name: name, description: description),
      ),
    );
  }

  Future<CurrentGroup?> join(String inviteCode) {
    return _submitForm(() async {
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

  /// 생성·가입 실패는 Future의 오류로 폼에 전달합니다.
  /// 목록 조회의 오류·재시도 상태는 제출로 바꾸지 않습니다.
  Future<CurrentGroup?> _submitForm(
    Future<CurrentGroup> Function() action,
  ) async {
    if (state.isBusy) return null;
    state = state.copyWith(isSubmitting: true);
    try {
      final current = await action();
      if (!ref.mounted) return null;
      state = state.copyWith(
        isSubmitting: false,
        groups: _groupsWith(groups: state.groups, current: current),
        currentGroup: current,
      );
      return current;
    } catch (_) {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
      rethrow;
    }
  }

  List<CurrentGroup> _groupsWith({
    required List<CurrentGroup> groups,
    required CurrentGroup current,
  }) {
    final exists = groups.any((entry) => entry.group.id == current.group.id);
    return List.unmodifiable(
      exists
          ? groups.map(
              (entry) => entry.group.id == current.group.id ? current : entry,
            )
          : [...groups, current],
    );
  }

  Future<CurrentGroup?> _submitUpdate(
    Future<CurrentGroup> Function() action,
  ) async {
    if (state.isSubmitting || state.isLoading) return null;
    final previous = state;
    state = GroupState(
      groups: previous.groups,
      currentGroup: previous.currentGroup,
      isSubmitting: true,
    );
    try {
      final current = await action();
      if (!ref.mounted) return null;
      state = GroupState(
        groups: _groupsWith(groups: previous.groups, current: current),
        currentGroup: current,
      );
      return current;
    } on Exception catch (error) {
      if (ref.mounted) {
        state = GroupState(
          groups: previous.groups,
          currentGroup: previous.currentGroup,
          errorMessage: groupErrorMessage(error),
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
    return _submitUpdate(() async {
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
        if (ref.mounted) {
          state = previous.copyWith(
            isSubmitting: false,
            errorMessage: groupErrorMessage(error),
            failureReason: error.reason,
          );
        }
        return false;
      }
    } on Exception catch (error) {
      if (ref.mounted) {
        state = previous.copyWith(
          isSubmitting: false,
          errorMessage: groupErrorMessage(error),
        );
      }
      return false;
    }
    if (!ref.mounted) return false;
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
    try {
      return await ref.read(getGroupInviteCodeProvider)(
        GetGroupInviteCodeParams(currentGroup: current),
      );
    } on Exception catch (error) {
      if (ref.mounted) {
        state = GroupState(
          groups: state.groups,
          currentGroup: state.currentGroup,
          errorMessage: groupErrorMessage(error),
          failureReason: error is GroupFailure ? error.reason : null,
        );
      }
      return null;
    }
  }
}
