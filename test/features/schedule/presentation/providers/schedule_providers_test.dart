import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/domain/repositories/group_repository.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';

void main() {
  test('API 구현체가 연결되기 전에는 Repository 를 override 하지 않으면 읽을 수 없다', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      () => container.read(scheduleRepositoryProvider),
      throwsA(
        isA<ProviderException>().having(
          (e) => e.exception,
          'exception',
          isA<UnimplementedError>(),
        ),
      ),
    );
  });

  group('scheduleAdminProvider', () {
    ProviderContainer containerWith(Future<MemberRole> Function() role) {
      final container = ProviderContainer(
        overrides: [groupMyRoleProvider.overrideWith((ref, groupId) => role())],
        retry: (_, _) => null,
      );
      addTearDown(container.dispose);
      // 화면이 구독하는 것처럼 유지한다. (autoDispose)
      container.listen(scheduleAdminProvider(1), (_, _) {});
      return container;
    }

    test('모임 관리자이면 true 가 된다', () async {
      final container = containerWith(() async => MemberRole.admin);

      await container.read(groupMyRoleProvider(1).future);

      expect(container.read(scheduleAdminProvider(1)), isTrue);
    });

    test('일반 구성원이면 false 가 된다', () async {
      final container = containerWith(() async => MemberRole.member);

      await container.read(groupMyRoleProvider(1).future);

      expect(container.read(scheduleAdminProvider(1)), isFalse);
    });

    test('역할을 확인하는 중이면 false 로 보고 버튼을 숨긴다', () {
      final pending = Completer<MemberRole>();
      final container = containerWith(() => pending.future);

      expect(container.read(scheduleAdminProvider(1)), isFalse);
    });

    group('관리자로 확인된 뒤 역할을 다시 조회할 때', () {
      const roleError = GroupFailure(GroupFailureReason.unavailable);

      test('응답을 기다리는 동안에는 이전 관리자 값이 있어도 false 로 본다', () async {
        Completer<MemberRole>? pending;
        final container = containerWith(
          () => pending?.future ?? Future.value(MemberRole.admin),
        );
        await container.read(groupMyRoleProvider(1).future);
        expect(container.read(scheduleAdminProvider(1)), isTrue);

        pending = Completer<MemberRole>();
        container.invalidate(groupMyRoleProvider(1));

        expect(container.read(scheduleAdminProvider(1)), isFalse);
        pending.complete(MemberRole.admin);
        await container.read(groupMyRoleProvider(1).future);
        expect(container.read(scheduleAdminProvider(1)), isTrue);
      });

      test('재조회에 실패하면 이전 관리자 값이 있어도 false 로 본다', () async {
        Object? error;
        final container = containerWith(() async {
          if (error != null) throw error;
          return MemberRole.admin;
        });
        await container.read(groupMyRoleProvider(1).future);
        expect(container.read(scheduleAdminProvider(1)), isTrue);

        error = roleError;
        container.invalidate(groupMyRoleProvider(1));
        await expectLater(
          container.read(groupMyRoleProvider(1).future),
          throwsA(roleError),
        );

        expect(container.read(scheduleAdminProvider(1)), isFalse);
      });

      test('실패 뒤 재조회에 성공하면 다시 true 가 된다', () async {
        Object? error = roleError;
        final container = containerWith(() async {
          if (error != null) throw error;
          return MemberRole.admin;
        });
        await expectLater(
          container.read(groupMyRoleProvider(1).future),
          throwsA(roleError),
        );
        expect(container.read(scheduleAdminProvider(1)), isFalse);

        error = null;
        container.invalidate(groupMyRoleProvider(1));
        await container.read(groupMyRoleProvider(1).future);

        expect(container.read(scheduleAdminProvider(1)), isTrue);
      });
    });
  });
}
