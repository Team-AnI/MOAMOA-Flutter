import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/domain/repositories/group_repository.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';

void main() {
  group('groupRoleAccessProvider', () {
    const roleError = GroupFailure(GroupFailureReason.unavailable);

    /// 역할 조회를 [role] 로 대신하고, 요청받은 모임 ID 를 [requested] 에 남깁니다.
    ProviderContainer containerWith(
      Future<MemberRole> Function() role, {
      List<int>? requested,
    }) {
      final container = ProviderContainer(
        overrides: [
          groupMyRoleProvider.overrideWith((ref, groupId) {
            requested?.add(groupId);
            return role();
          }),
        ],
        retry: (_, _) => null,
      );
      addTearDown(container.dispose);
      // 화면이 구독하는 것처럼 유지한다. (autoDispose)
      container.listen(groupRoleAccessProvider(1), (_, _) {});
      return container;
    }

    /// 역할 조회가 끝나기를 기다린다. (실패해도 끝난 것으로 본다)
    Future<void> settleRole(ProviderContainer container) async {
      try {
        await container.read(groupMyRoleProvider(1).future);
      } on Object {
        // 실패 상태도 확인 대상이라 여기서는 삼킨다.
      }
    }

    test('관리자이면 공지·일정 권한이 있고 다시 시도 동작은 없다', () async {
      final container = containerWith(() async => MemberRole.admin);
      await settleRole(container);

      final access = container.read(groupRoleAccessProvider(1));

      expect(access.role, MemberRole.admin);
      expect(access.canWriteNotices, isTrue);
      expect(access.canCreateSchedules, isTrue);
      expect(access.retryRole, isNull);
    });

    test('일반 구성원이면 공지·일정 권한이 없고 다시 시도 동작은 없다', () async {
      final container = containerWith(() async => MemberRole.member);
      await settleRole(container);

      final access = container.read(groupRoleAccessProvider(1));

      expect(access.role, MemberRole.member);
      expect(access.canWriteNotices, isFalse);
      expect(access.canCreateSchedules, isFalse);
      expect(access.retryRole, isNull);
    });

    test('역할을 확인하는 동안에는 역할이 없고 다시 시도 동작도 없다', () {
      final pending = Completer<MemberRole>();
      final container = containerWith(() => pending.future);

      final access = container.read(groupRoleAccessProvider(1));

      expect(access.role, isNull);
      expect(access.canCreateSchedules, isFalse);
      expect(access.retryRole, isNull);
    });

    test('역할 조회에 실패하면 역할이 없고 다시 시도 동작이 생긴다', () async {
      final container = containerWith(() async => throw roleError);
      await settleRole(container);

      final access = container.read(groupRoleAccessProvider(1));

      expect(access.role, isNull);
      expect(access.canWriteNotices, isFalse);
      expect(access.retryRole, isNotNull);
    });

    test('다시 시도하면 역할을 다시 조회해 성공 시 관리자 권한이 생긴다', () async {
      Object? error = roleError;
      final requested = <int>[];
      final container = containerWith(() async {
        if (error case final error?) throw error;
        return MemberRole.admin;
      }, requested: requested);
      await settleRole(container);
      error = null;

      container.read(groupRoleAccessProvider(1)).retryRole!();
      await settleRole(container);

      expect(requested, [1, 1]);
      final access = container.read(groupRoleAccessProvider(1));
      expect(access.canCreateSchedules, isTrue);
      expect(access.retryRole, isNull);
    });

    group('관리자로 확인된 뒤 역할을 다시 조회할 때', () {
      test('응답을 기다리는 동안에는 이전 관리자 값이 있어도 역할이 없다', () async {
        Completer<MemberRole>? pending;
        final container = containerWith(
          () => pending?.future ?? Future.value(MemberRole.admin),
        );
        await settleRole(container);
        expect(
          container.read(groupRoleAccessProvider(1)).role,
          MemberRole.admin,
        );

        pending = Completer<MemberRole>();
        container.invalidate(groupMyRoleProvider(1));

        final access = container.read(groupRoleAccessProvider(1));
        expect(access.role, isNull);
        expect(access.retryRole, isNull);
        pending.complete(MemberRole.admin);
        await settleRole(container);
        expect(
          container.read(groupRoleAccessProvider(1)).role,
          MemberRole.admin,
        );
      });

      test('재조회에 실패하면 이전 관리자 값이 있어도 역할이 없고 다시 시도 동작이 생긴다', () async {
        Object? error;
        final container = containerWith(() async {
          if (error case final error?) throw error;
          return MemberRole.admin;
        });
        await settleRole(container);

        error = roleError;
        container.invalidate(groupMyRoleProvider(1));
        await settleRole(container);

        final access = container.read(groupRoleAccessProvider(1));
        expect(access.role, isNull);
        expect(access.retryRole, isNotNull);
      });

      test('재조회 결과가 일반 구성원이면 권한이 없다', () async {
        var role = MemberRole.admin;
        final container = containerWith(() async => role);
        await settleRole(container);

        role = MemberRole.member;
        container.invalidate(groupMyRoleProvider(1));
        await settleRole(container);

        final access = container.read(groupRoleAccessProvider(1));
        expect(access.canCreateSchedules, isFalse);
        expect(access.retryRole, isNull);
      });
    });
  });
}
