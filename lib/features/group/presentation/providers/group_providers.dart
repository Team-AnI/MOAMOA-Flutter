import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/datasources/group_remote_data_source.dart';
import '../../data/datasources/group_remote_data_source_impl.dart';
import '../../data/repositories/group_repository_impl.dart';
import '../../domain/entities/member_role.dart';
import '../../domain/repositories/group_repository.dart';
import '../../domain/usecases/create_group.dart';
import '../../domain/usecases/create_group_impl.dart';
import '../../domain/usecases/delete_group.dart';
import '../../domain/usecases/delete_group_impl.dart';
import '../../domain/usecases/get_group.dart';
import '../../domain/usecases/get_group_impl.dart';
import '../../domain/usecases/get_group_invite_code.dart';
import '../../domain/usecases/get_group_invite_code_impl.dart';
import '../../domain/usecases/get_my_groups.dart';
import '../../domain/usecases/get_my_groups_impl.dart';
import '../../domain/usecases/join_group.dart';
import '../../domain/usecases/join_group_impl.dart';
import '../../domain/usecases/params/get_group_params.dart';
import '../../domain/usecases/update_group.dart';
import '../../domain/usecases/update_group_impl.dart';
import '../viewmodels/group_role_access.dart';
import '../viewmodels/group_state.dart';
import '../viewmodels/group_view_model.dart';

final groupImagePickerProvider = Provider<ImagePicker>((ref) => ImagePicker());

/// 로그인 기능에서 현재 계정의 표시 이름을 주입합니다.
final groupCurrentUserNameProvider = Provider<String?>((ref) => null);

/// 주소·토큰 첨부·재발급은 공통 Dio가 관리합니다.
final groupRemoteDataSourceProvider = Provider<GroupRemoteDataSource>(
  (ref) => GroupRemoteDataSourceImpl(dio: ref.watch(dioProvider)),
);
final groupRepositoryProvider = Provider<GroupRepository>(
  (ref) => GroupRepositoryImpl(
    remoteDataSource: ref.watch(groupRemoteDataSourceProvider),
  ),
);
final createGroupProvider = Provider<CreateGroup>(
  (ref) => CreateGroupImpl(repository: ref.watch(groupRepositoryProvider)),
);
final joinGroupProvider = Provider<JoinGroup>(
  (ref) => JoinGroupImpl(repository: ref.watch(groupRepositoryProvider)),
);
final getGroupInviteCodeProvider = Provider<GetGroupInviteCode>(
  (ref) =>
      GetGroupInviteCodeImpl(repository: ref.watch(groupRepositoryProvider)),
);
final getGroupProvider = Provider<GetGroup>(
  (ref) => GetGroupImpl(repository: ref.watch(groupRepositoryProvider)),
);
final getMyGroupsProvider = Provider<GetMyGroups>(
  (ref) => GetMyGroupsImpl(repository: ref.watch(groupRepositoryProvider)),
);
final updateGroupProvider = Provider<UpdateGroup>(
  (ref) => UpdateGroupImpl(groupRepository: ref.watch(groupRepositoryProvider)),
);
final deleteGroupProvider = Provider<DeleteGroup>(
  (ref) => DeleteGroupImpl(groupRepository: ref.watch(groupRepositoryProvider)),
);
final groupProvider = NotifierProvider<GroupViewModel, GroupState>(
  GroupViewModel.new,
);

/// 모임(groupId)에서 내 역할.
///
/// 역할을 아직 확인하지 못한 상태를 MEMBER 로 보지 않도록, 로딩·오류와 구분되는 AsyncValue 로 노출합니다.
final groupMyRoleProvider = FutureProvider.autoDispose.family<MemberRole, int>((
  ref,
  groupId,
) async {
  final current = await ref.watch(getGroupProvider)(
    GetGroupParams(groupId: groupId),
  );
  return current.membership.role;
});

/// 모임(groupId)에서 내 역할을 확인한 결과. 공지·일정이 관리자 버튼을 보여줄지 정할 때 같이 씁니다.
///
/// 역할 조회에 실패하면 일반 구성원처럼 숨기지 않고 다시 시도할 수 있게 합니다.
///
/// AsyncValue 는 재조회 중이거나 실패해도 이전 성공 값을 들고 있으므로, 지금 확인이
/// 끝난 상태(로딩·오류가 아님)일 때만 역할을 넘깁니다.
final groupRoleAccessProvider = Provider.autoDispose
    .family<GroupRoleAccess, int>((ref, groupId) {
      final role = ref.watch(groupMyRoleProvider(groupId));
      final isSettled = !role.isLoading && !role.hasError;
      return GroupRoleAccess(
        role: isSettled ? role.requireValue : null,
        retryRole: role.hasError
            ? () => ref.invalidate(groupMyRoleProvider(groupId))
            : null,
      );
    });
