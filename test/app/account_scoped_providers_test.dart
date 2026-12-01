import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/app/account_scoped_providers.dart';
import 'package:moamoa/core/network/auth_interceptor.dart';
import 'package:moamoa/core/network/auth_session.dart';
import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/core/storage/token_storage.dart';
import 'package:moamoa/core/usecases/usecase.dart';
import 'package:moamoa/features/group/domain/entities/current_group.dart';
import 'package:moamoa/features/group/domain/entities/group.dart';
import 'package:moamoa/features/group/domain/entities/group_failure.dart';
import 'package:moamoa/features/group/domain/entities/group_failure_reason.dart';
import 'package:moamoa/features/group/domain/entities/group_member.dart';
import 'package:moamoa/features/group/domain/entities/group_member_profile.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/domain/usecases/create_group.dart';
import 'package:moamoa/features/group/domain/usecases/get_group.dart';
import 'package:moamoa/features/group/domain/usecases/get_group_members.dart';
import 'package:moamoa/features/group/domain/usecases/get_my_groups.dart';
import 'package:moamoa/features/group/domain/usecases/params/create_group_params.dart';
import 'package:moamoa/features/group/domain/usecases/params/get_group_params.dart';
import 'package:moamoa/features/group/presentation/providers/group_list_preferences_provider.dart';
import 'package:moamoa/features/group/presentation/providers/group_members_providers.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';
import 'package:moamoa/features/group/presentation/viewmodels/group_state.dart';
import 'package:moamoa/features/group/presentation/viewmodels/group_view_model.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_list_request.dart';
import 'package:moamoa/features/schedule/domain/usecases/get_schedules.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';

import '../features/auth/fakes/in_memory_token_storage.dart';

const _tokensA = Jwt(accessToken: 'access-a', refreshToken: 'refresh-a');
const _tokensB = Jwt(accessToken: 'access-b', refreshToken: 'refresh-b');

CurrentGroup _group(int id, String name) => CurrentGroup(
  group: Group(id: id, name: name),
  membership: GroupMember(groupId: id, role: MemberRole.admin),
);

/// 부를 때마다 응답을 직접 끝낼 수 있는 모임 목록 조회
class _FakeGetMyGroups implements GetMyGroups {
  final calls = <Completer<List<CurrentGroup>>>[];

  @override
  Future<List<CurrentGroup>> call(NoParams params) {
    final call = Completer<List<CurrentGroup>>();
    calls.add(call);
    return call.future;
  }
}

class _FakeGetGroup implements GetGroup {
  int calls = 0;

  @override
  Future<CurrentGroup> call(GetGroupParams params) async {
    calls++;
    return _group(params.groupId, '모임');
  }
}

/// 부를 때마다 응답을 직접 끝낼 수 있는 모임 조회
class _GatedGetGroup implements GetGroup {
  final calls = <Completer<CurrentGroup>>[];

  @override
  Future<CurrentGroup> call(GetGroupParams params) {
    final call = Completer<CurrentGroup>();
    calls.add(call);
    return call.future;
  }
}

/// 부를 때마다 응답을 직접 끝낼 수 있는 모임 만들기
class _GatedCreateGroup implements CreateGroup {
  final calls = <Completer<CurrentGroup>>[];

  @override
  Future<CurrentGroup> call(CreateGroupParams params) {
    final call = Completer<CurrentGroup>();
    calls.add(call);
    return call.future;
  }
}

class _FakeGetGroupMembers implements GetGroupMembers {
  int calls = 0;

  @override
  Future<List<GroupMemberProfile>> call(GetGroupParams params) async {
    calls++;
    return const [];
  }
}

class _FakeGetSchedules implements GetSchedules {
  int calls = 0;

  @override
  Future<List<Schedule>> call(GetSchedulesParams params) async {
    calls++;
    return const [];
  }
}

/// 액세스 토큰 `access-old` 로 보낸 요청은 401, 재발급하면 `*-new` 토큰을 주는 Dio 어댑터
class _RotatingAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    var status = 200;
    var body = '{"success": true, "data": null, "error": null}';
    if (options.path == '/v1/auth/refresh') {
      body =
          '{"success": true, "error": null, "data": '
          '{"accessToken": "access-new", "refreshToken": "refresh-new"}}';
    } else if (options.headers['Authorization'] == 'Bearer access-old') {
      status = 401;
    }
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('accountScopedResetProvider', () {
    late InMemoryTokenStorage storage;
    late _FakeGetMyGroups getMyGroups;
    late _FakeGetGroup getGroup;
    late _FakeGetGroupMembers getMembers;
    late _FakeGetSchedules getSchedules;
    late ProviderContainer container;

    setUp(() {
      storage = InMemoryTokenStorage(_tokensA);
      getMyGroups = _FakeGetMyGroups();
      getGroup = _FakeGetGroup();
      getMembers = _FakeGetGroupMembers();
      getSchedules = _FakeGetSchedules();
      container = ProviderContainer.test(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          initialAuthStatusProvider.overrideWithValue(
            AuthSessionStatus.authenticated,
          ),
          getMyGroupsProvider.overrideWithValue(getMyGroups),
          getGroupProvider.overrideWithValue(getGroup),
          getGroupMembersProvider.overrideWithValue(getMembers),
          getSchedulesProvider.overrideWithValue(getSchedules),
        ],
        retry: (_, _) => null,
      );
      // App 이 앱이 켜져 있는 동안 구독하는 상태
      container.listen(accountScopedResetProvider, (_, _) {});
    });

    AuthSession session() => container.read(authSessionProvider.notifier);

    Future<void> signOut() async {
      await session().signOut(startedAt: session().generation);
    }

    Future<void> signInAsB() async {
      await session().signIn(_tokensB, startedAt: session().generation);
    }

    /// 모임 목록 조회를 시작하고 [groups] 로 응답을 끝냅니다.
    Future<void> loadGroups(List<CurrentGroup> groups) async {
      final load = container.read(groupProvider.notifier).loadGroups();
      getMyGroups.calls.last.complete(groups);
      await load;
    }

    List<CurrentGroup> shownGroups() => container.read(groupProvider).groups;

    test('로그아웃하면 이전 계정의 모임 목록을 비운다', () async {
      await loadGroups([_group(1, 'A 모임')]);

      await signOut();

      expect(shownGroups(), isEmpty);
    });

    test('로그아웃하면 모임 목록의 고정·보관 설정도 비운다', () async {
      container.read(groupListPreferencesProvider.notifier).togglePin(1);

      await signOut();

      expect(container.read(groupListPreferencesProvider).pinnedIds, isEmpty);
    });

    test('세션이 만료되면 이전 계정의 모임 목록을 비운다', () async {
      await loadGroups([_group(1, 'A 모임')]);

      session().expire();

      expect(shownGroups(), isEmpty);
    });

    test('다른 계정으로 로그인한 뒤 조회가 실패해도 이전 계정의 모임 목록이 보이지 않는다', () async {
      await loadGroups([_group(1, 'A 모임')]);
      await signOut();
      await signInAsB();

      final load = container.read(groupProvider.notifier).loadGroups();
      getMyGroups.calls.last.completeError(
        const GroupFailure(GroupFailureReason.unavailable),
      );
      await load;

      expect(shownGroups(), isEmpty);
    });

    test('이전 계정의 조회 응답이 로그아웃 뒤 늦게 도착해도 새 계정의 모임 목록을 덮지 않는다', () async {
      final oldLoad = container.read(groupProvider.notifier).loadGroups();
      final oldCall = getMyGroups.calls.last;
      await signOut();
      await signInAsB();
      await loadGroups([_group(2, 'B 모임')]);

      oldCall.complete([_group(1, 'A 모임')]);
      await oldLoad;

      expect(shownGroups().map((group) => group.group.id), [2]);
    });

    test('같은 계정에서 새로고침이 실패하면 기존 목록을 유지한다', () async {
      await loadGroups([_group(1, 'A 모임')]);

      final load = container.read(groupProvider.notifier).loadGroups();
      getMyGroups.calls.last.completeError(
        const GroupFailure(GroupFailureReason.unavailable),
      );
      await load;

      expect(shownGroups().map((group) => group.group.id), [1]);
    });

    test('토큰을 재발급해도 모임 목록을 비우지 않는다', () async {
      storage.tokens = const Jwt(
        accessToken: 'access-old',
        refreshToken: 'refresh-old',
      );
      final adapter = _RotatingAdapter();
      final dio = Dio()..httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(
          tokenStorage: storage,
          plainDio: Dio()..httpClientAdapter = adapter,
          onSessionExpired: () => session().expire(),
        ),
      );
      await loadGroups([_group(1, 'A 모임')]);

      await dio.get<dynamic>('/v1/ping');

      expect(storage.tokens?.accessToken, 'access-new');
      expect(shownGroups().map((group) => group.group.id), [1]);
    });

    test('토큰을 재발급해도 모임 목록의 고정·보관 설정을 비우지 않는다', () async {
      storage.tokens = const Jwt(
        accessToken: 'access-old',
        refreshToken: 'refresh-old',
      );
      final adapter = _RotatingAdapter();
      final dio = Dio()..httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(
          tokenStorage: storage,
          plainDio: Dio()..httpClientAdapter = adapter,
          onSessionExpired: () => session().expire(),
        ),
      );
      container.read(groupListPreferencesProvider.notifier).togglePin(1);

      await dio.get<dynamic>('/v1/ping');

      expect(container.read(groupListPreferencesProvider).pinnedIds, [1]);
    });

    test('로그아웃하면 열려 있던 모임의 내 역할을 다시 조회한다', () async {
      container.listen(groupMyRoleProvider(7), (_, _) {});
      await container.read(groupMyRoleProvider(7).future);
      expect(getGroup.calls, 1);

      await signOut();
      await container.read(groupMyRoleProvider(7).future);

      expect(getGroup.calls, 2);
    });

    test('로그아웃하면 열려 있던 모임의 구성원을 다시 조회한다', () async {
      container.listen(groupMembersProvider(7), (_, _) {});
      await pumpEventQueue();
      expect(getMembers.calls, 1);

      await signOut();
      await pumpEventQueue();

      expect(getMembers.calls, 2);
    });

    test('로그아웃하면 열려 있던 모임의 일정 목록을 다시 조회한다', () async {
      final request = ScheduleListRequest(
        meetingId: 7,
        startDate: DateTime(2026, 11),
        endDate: DateTime(2026, 11, 30),
      );
      container.listen(scheduleListProvider(request), (_, _) {});
      await pumpEventQueue();
      expect(getSchedules.calls, 1);

      await signOut();
      await pumpEventQueue();

      expect(getSchedules.calls, 2);
    });
  });

  group(GroupViewModel, () {
    late _GatedGetGroup getGroup;
    late _GatedCreateGroup createGroup;
    late ProviderContainer container;

    setUp(() {
      getGroup = _GatedGetGroup();
      createGroup = _GatedCreateGroup();
      container = ProviderContainer.test(
        overrides: [
          tokenStorageProvider.overrideWithValue(
            InMemoryTokenStorage(_tokensA),
          ),
          initialAuthStatusProvider.overrideWithValue(
            AuthSessionStatus.authenticated,
          ),
          getGroupProvider.overrideWithValue(getGroup),
          createGroupProvider.overrideWithValue(createGroup),
        ],
        retry: (_, _) => null,
      );
      // App 이 앱이 켜져 있는 동안 구독하는 상태
      container.listen(accountScopedResetProvider, (_, _) {});
    });

    AuthSession session() => container.read(authSessionProvider.notifier);

    /// A 계정에서 로그아웃하고 B 계정으로 로그인합니다.
    Future<void> switchToB() async {
      await session().signOut(startedAt: session().generation);
      await session().signIn(_tokensB, startedAt: session().generation);
    }

    GroupState shown() => container.read(groupProvider);

    /// B 계정이 [groupId] 모임을 선택해 둔 상태로 만듭니다.
    Future<void> selectAsB(int groupId) async {
      final select = container
          .read(groupProvider.notifier)
          .selectGroup(groupId);
      getGroup.calls.last.complete(_group(groupId, 'B 모임'));
      await select;
    }

    test('로그아웃하면 이전 계정에서 선택한 모임도 비운다', () async {
      final select = container.read(groupProvider.notifier).selectGroup(1);
      getGroup.calls.last.complete(_group(1, 'A 모임'));
      await select;
      expect(shown().currentGroup?.group.id, 1);

      await session().signOut(startedAt: session().generation);

      expect(shown().currentGroup, isNull);
    });

    test('이전 계정의 모임 선택 성공 응답이 늦게 도착해도 새 계정의 선택한 모임을 바꾸지 않는다', () async {
      final oldSelect = container.read(groupProvider.notifier).selectGroup(1);
      final oldCall = getGroup.calls.last;
      await switchToB();
      await selectAsB(2);

      oldCall.complete(_group(1, 'A 모임'));
      await oldSelect;

      expect(shown().currentGroup?.group.id, 2);
    });

    test('이전 계정의 모임 선택 실패 응답이 늦게 도착해도 새 계정에 오류를 남기지 않는다', () async {
      final oldSelect = container.read(groupProvider.notifier).selectGroup(1);
      final oldCall = getGroup.calls.last;
      await switchToB();
      await selectAsB(2);

      oldCall.completeError(const GroupFailure(GroupFailureReason.unavailable));
      await oldSelect;

      expect(shown().errorMessage, isNull);
      expect(shown().currentGroup?.group.id, 2);
    });

    test('이전 계정의 모임 만들기 성공 응답이 늦게 도착해도 새 계정의 선택한 모임을 바꾸지 않는다', () async {
      final oldCreate = container
          .read(groupProvider.notifier)
          .create(name: 'A 모임', description: '');
      final oldCall = createGroup.calls.last;
      await switchToB();
      await selectAsB(2);

      oldCall.complete(_group(1, 'A 모임'));
      final created = await oldCreate;

      expect(created, isNull);
      expect(shown().currentGroup?.group.id, 2);
    });

    test('이전 계정의 모임 만들기 실패 응답이 늦게 도착해도 새 계정에 오류를 남기지 않는다', () async {
      final oldCreate = container
          .read(groupProvider.notifier)
          .create(name: 'A 모임', description: '');
      final oldCall = createGroup.calls.last;
      await switchToB();
      await selectAsB(2);

      oldCall.completeError(const GroupFailure(GroupFailureReason.unavailable));
      await oldCreate;

      expect(shown().errorMessage, isNull);
      expect(shown().isSubmitting, isFalse);
    });
  });
}
