import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/app/app.dart';
import 'package:moamoa/app/meeting/meeting_shell.dart';
import 'package:moamoa/app/router/app_router.dart';
import 'package:moamoa/features/group/domain/entities/current_group.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/domain/repositories/group_repository.dart';
import 'package:moamoa/features/group/presentation/pages/group_home_page.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';
import 'package:moamoa/features/notice/presentation/pages/notice_list_page.dart';
import 'package:moamoa/features/notice/presentation/providers/notice_providers.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';

import '../features/group/fake_group_repository.dart';
import '../features/notice/fakes/fake_group_my_role.dart';
import '../features/notice/fakes/fake_notice_repository.dart';
import '../features/schedule/fakes/fake_schedule_repository.dart';

class _Groups extends FakeGroupRepository {
  final requestedIds = <int>[];
  final pending = <int, Completer<CurrentGroup>>{};
  final failures = <int, GroupFailure>{};

  @override
  Future<CurrentGroup> getGroup(int groupId) async {
    requestedIds.add(groupId);
    if (failures[groupId] case final failure?) throw failure;
    if (pending[groupId] case final response?) return response.future;
    for (final group in groups) {
      if (group.group.id == groupId) return group;
    }
    throw const GroupFailure(GroupFailureReason.notFound);
  }
}

CurrentGroup _group(int id, String name) {
  final group = makeGroup(MemberRole.member);
  return group.copyWith(
    group: group.group.copyWith(id: id, name: name),
    membership: group.membership.copyWith(groupId: id),
  );
}

void main() {
  late ProviderContainer container;
  late _Groups groups;

  Future<GoRouter> open(
    WidgetTester tester, {
    bool selected = true,
    String location = '/meetings/19/notices',
  }) async {
    groups = _Groups()
      ..groups = [
        _group(7, '이전 모임'),
        _group(19, '대상 모임'),
        _group(30, '다른 대상 모임'),
      ];
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        groupRepositoryProvider.overrideWithValue(groups),
        FakeGroupMyRole().override,
        noticeRepositoryProvider.overrideWithValue(FakeNoticeRepository()),
        scheduleRepositoryProvider.overrideWithValue(FakeScheduleRepository()),
      ],
    );
    addTearDown(container.dispose);
    if (selected) await container.read(groupProvider.notifier).selectGroup(7);
    groups.requestedIds.clear();
    final router = container.read(appRouterProvider)..go(location);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.pumpAndSettle();
    return router;
  }

  group(MeetingShell, () {
    for (final selected in [true, false]) {
      testWidgets(
        '${selected ? '다른 모임을 선택한' : '선택한 모임이 없는'} 상태에서 공지의 홈을 누르면 주소의 모임 홈을 연다',
        (tester) async {
          final router = await open(tester, selected: selected);
          expect(find.text('이전 모임'), findsNothing);
          await tester.tap(find.byTooltip('홈'));
          await tester.pumpAndSettle();

          expect(
            router.routeInformationProvider.value.uri.path,
            '/groups/home',
          );
          expect(find.byType(GroupHomePage), findsOneWidget);
          expect(find.text('대상 모임'), findsOneWidget);
          expect(container.read(groupProvider).currentGroup!.group.id, 19);
          expect(groups.requestedIds, [19]);
        },
      );
    }

    testWidgets('홈 모임을 조회하는 동안 중복 탭을 막고 한 번만 요청한다', (tester) async {
      await open(tester);
      final response = Completer<CurrentGroup>();
      groups.pending[19] = response;
      await tester.tap(find.byTooltip('홈'));
      await tester.pump();
      expect(find.byTooltip('모임 정보를 불러오는 중'), findsOneWidget);
      await tester.tap(find.text('홈'));
      await tester.pump();

      expect(groups.requestedIds, [19]);
      response.complete(_group(19, '대상 모임'));
      await tester.pumpAndSettle();
      expect(find.byType(GroupHomePage), findsOneWidget);
    });

    testWidgets('홈 모임 조회 실패 시 공지에 남아 안내하고 다시 누르면 조회한다', (tester) async {
      final router = await open(tester);
      groups.failures[19] = const GroupFailure(GroupFailureReason.forbidden);
      await tester.tap(find.byTooltip('홈'));
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        '/meetings/19/notices',
      );
      expect(find.byType(NoticeListPage), findsOneWidget);
      expect(find.text('이전 모임'), findsNothing);
      expect(find.text('모임 정보를 불러오지 못했어요. 다시 시도해주세요.'), findsOneWidget);
      groups.failures.clear();
      // 공통 안내가 사라진 뒤 실제로 노출된 홈 탭으로 재시도한다.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('홈'));
      await tester.pumpAndSettle();
      expect(find.byType(GroupHomePage), findsOneWidget);
      expect(container.read(groupProvider).currentGroup!.group.id, 19);
    });

    testWidgets('다른 모임 주소로 이동한 뒤 도착한 조회 응답은 이전 홈으로 보내지 않는다', (tester) async {
      final router = await open(tester);
      final response = Completer<CurrentGroup>();
      groups.pending[19] = response;
      await tester.tap(find.byTooltip('홈'));
      await tester.pump();
      router.go('/meetings/30/notices');
      await tester.pump();
      response.complete(_group(19, '대상 모임'));
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        '/meetings/30/notices',
      );
      expect(find.byType(NoticeListPage), findsOneWidget);
      expect(find.text('대상 모임'), findsNothing);
    });

    testWidgets('홈과 공지 탭 전환은 쉘 안의 페이지를 하나만 유지한다', (tester) async {
      final router = await open(tester, location: '/groups/home');
      for (var cycle = 0; cycle < 5; cycle++) {
        await tester.tap(find.byTooltip('공지'));
        await tester.pumpAndSettle();
        final nestedNavigators = tester
            .widgetList<Navigator>(find.byType(Navigator, skipOffstage: false))
            .where(
              (navigator) => navigator.key != router.configuration.navigatorKey,
            );
        expect(nestedNavigators.single.pages.length, 1);
        await tester.tap(find.byTooltip('홈'));
        await tester.pumpAndSettle();
        expect(find.byType(GroupHomePage), findsOneWidget);
      }
    });

    testWidgets('공지에서 시스템 뒤로가기를 누르면 주소의 모임 홈으로 돌아간다', (tester) async {
      final router = await open(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/groups/home');
      expect(container.read(groupProvider).currentGroup!.group.id, 19);
      expect(find.byType(GroupHomePage), findsOneWidget);
    });
  });
}
