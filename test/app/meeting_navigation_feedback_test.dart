import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/app/app.dart';
import 'package:moamoa/app/meeting/meeting_header.dart';
import 'package:moamoa/app/meeting/meeting_shell.dart';
import 'package:moamoa/app/meeting/meeting_tab.dart';
import 'package:moamoa/app/meeting/meeting_tabs.dart';
import 'package:moamoa/app/router/app_router.dart';
import 'package:moamoa/core/network/auth_session.dart';
import 'package:moamoa/features/auth/presentation/providers/auth_providers.dart';
import 'package:moamoa/features/group/domain/entities/current_group.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/domain/repositories/group_repository.dart';
import 'package:moamoa/features/group/presentation/pages/group_home_page.dart';
import 'package:moamoa/features/group/presentation/pages/group_list_page.dart';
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
    bool admin = false,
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
        initialAuthStatusProvider.overrideWithValue(
          AuthSessionStatus.authenticated,
        ),
        groupRepositoryProvider.overrideWithValue(groups),
        FakeGroupMyRole(role: admin ? MemberRole.admin : MemberRole.member)
            .override,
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
    testWidgets('공지 작성 중에는 iOS 스와이프로 입력 화면을 버리지 않는다', (tester) async {
      final router = await open(
        tester,
        location: '/meetings/19/notices/new',
        admin: true,
      );
      await tester.enterText(find.byType(TextField).first, '작성 중인 공지');
      await tester.pumpAndSettle();
      final route = ModalRoute.of(tester.element(find.byType(Scaffold).last))!;
      expect(route.popGestureEnabled, isFalse);
      await tester.dragFrom(const Offset(1, 300), const Offset(600, 0));
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        '/meetings/19/notices/new',
      );
      expect(find.text('작성 중인 공지'), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
    for (final feature in ['schedules', 'notices']) {
      for (final suffix in ['1', 'new', '1/edit']) {
        testWidgets(
          '$feature/$suffix 직접 진입 후 iOS 가장자리를 끌면 뒤의 탭을 유지하고 이전 화면으로 복귀한다',
          (tester) async {
            final location = '/meetings/19/$feature/$suffix';
            final router = await open(tester, location: location, admin: true);
            final route = ModalRoute.of(
              tester.element(find.byType(Scaffold).last),
            )!;
            expect(route.settings, isA<MaterialPage<void>>());
            final gesture = await tester.startGesture(const Offset(1, 300));
            await gesture.moveBy(const Offset(40, 0));
            await tester.pump(const Duration(milliseconds: 100));
            await gesture.moveBy(
              Offset(tester.view.physicalSize.width * .7, 0),
            );
            await tester.pump(const Duration(milliseconds: 100));
            expect(route.popGestureInProgress, isTrue);
            expect(
              tester
                  .widget<MeetingShell>(
                    find.byType(MeetingShell, skipOffstage: false),
                  )
                  .selectedTab,
              feature == 'schedules' ? MeetingTab.schedule : MeetingTab.notice,
            );
            await gesture.up();
            await tester.pumpAndSettle();
            expect(
              router.routeInformationProvider.value.uri.path,
              suffix == '1/edit'
                  ? '/meetings/19/$feature/1'
                  : '/meetings/19/$feature',
            );
            expect(tester.takeException(), isNull);
          },
          variant: TargetPlatformVariant.only(TargetPlatform.iOS),
        );
        testWidgets('$feature/$suffix 주소로 직접 진입하면 뒤의 목록 탭과 헤더를 유지한다', (
          tester,
        ) async {
          final router = await open(
            tester,
            location: '/meetings/19/$feature/$suffix',
            admin: true,
          );
          final expectedTab = feature == 'schedules'
              ? MeetingTab.schedule
              : MeetingTab.notice;
          final shellFinder = find.byType(MeetingShell, skipOffstage: false);
          final shell = tester.widget<MeetingShell>(shellFinder);
          expect(shell.selectedTab, expectedTab);
          final tabs = tester.widget<MeetingTabs>(
            find.byType(MeetingTabs, skipOffstage: false),
          );
          expect(tabs.selectedTab, expectedTab);
          expect(
            find.byType(MeetingHeader, skipOffstage: false),
            feature == 'schedules' ? findsNothing : findsOneWidget,
          );
          expect(
            router.routeInformationProvider.value.uri.path,
            '/meetings/19/$feature/$suffix',
          );
          while (router.canPop()) {
            router.pop();
            await tester.pumpAndSettle();
          }
          expect(
            router.routeInformationProvider.value.uri.path,
            '/meetings/19/$feature',
          );
          expect(
            tester.widget<MeetingShell>(find.byType(MeetingShell)).selectedTab,
            expectedTab,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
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

    for (final feature in ['schedules', 'notices']) {
      for (final selected in [true, false]) {
        testWidgets(
          '${selected ? '다른 모임을 선택한' : '선택한 모임이 없는'} $feature 주소에서 홈 모임 조회가 실패하면 목록으로 복귀하고 다른 모임을 연다',
          (tester) async {
            final router = await open(
              tester,
              selected: selected,
              location: '/meetings/19/$feature',
            );
            groups.failures[19] = const GroupFailure(
              GroupFailureReason.forbidden,
            );
            await tester.tap(find.byTooltip('홈'));
            await tester.pumpAndSettle();

            expect(router.routeInformationProvider.value.uri.path, '/groups');
            expect(find.byType(GroupListPage), findsOneWidget);
            expect(find.byType(MeetingShell), findsNothing);
            expect(
              find.text('모임 정보를 불러오지 못해 내 모임 목록으로 이동했어요.'),
              findsOneWidget,
            );
            expect(groups.requestedIds, [19]);
            await tester.pump(const Duration(seconds: 4));
            await tester.pumpAndSettle();
            await tester.tap(find.text('이전 모임'));
            await tester.pumpAndSettle();
            expect(
              router.routeInformationProvider.value.uri.path,
              '/groups/home',
            );
            expect(find.byType(GroupHomePage), findsOneWidget);
            expect(container.read(groupProvider).currentGroup!.group.id, 7);
          },
        );
      }

      testWidgets('$feature 시스템 뒤로가기에서 홈 모임 조회가 실패하면 목록으로 복귀한다', (
        tester,
      ) async {
        final router = await open(tester, location: '/meetings/19/$feature');
        groups.failures[19] = const GroupFailure(GroupFailureReason.notFound);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(router.routeInformationProvider.value.uri.path, '/groups');
        expect(find.byType(GroupListPage), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('모임 선택 실패로 목록에 복귀한 첫 프레임에는 스낵바만 표시한다', (tester) async {
      final router = await open(tester, location: '/meetings/19/schedules');
      final response = groups.pending[19] = Completer<CurrentGroup>();
      await tester.tap(find.byTooltip('홈'));
      await tester.pump();
      response.completeError(const GroupFailure(GroupFailureReason.forbidden));
      await tester.pump(const Duration(milliseconds: 16));

      expect(router.routeInformationProvider.value.uri.path, '/groups');
      expect(find.byType(GroupListPage), findsOneWidget);
      expect(find.text('모임 정보를 불러오지 못해 내 모임 목록으로 이동했어요.'), findsOneWidget);
      expect(find.text('모임 관리자 권한이 필요합니다.'), findsNothing);
      expect(find.text('다시 시도'), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('목록 진입 후 모임 선택이 늦게 실패해도 목록 오류를 표시하지 않는다', (tester) async {
      final router = await open(tester);
      final response = groups.pending[19] = Completer<CurrentGroup>();
      await tester.tap(find.byTooltip('홈'));
      await tester.pump();
      router.go('/groups');
      await tester.pump();
      expect(find.byType(GroupListPage), findsOneWidget);

      response.completeError(const GroupFailure(GroupFailureReason.forbidden));
      await tester.pumpAndSettle();

      expect(find.byType(GroupListPage), findsOneWidget);
      expect(find.text('모임 관리자 권한이 필요합니다.'), findsNothing);
      expect(find.text('다시 시도'), findsNothing);
    });

    testWidgets('모임 선택 실패 후 실제 목록 조회가 실패하면 목록을 다시 불러올 수 있다', (tester) async {
      final router = await open(tester, location: '/meetings/19/schedules');
      groups.failures[19] = const GroupFailure(GroupFailureReason.forbidden);
      groups.loadFailure = const GroupFailure(GroupFailureReason.unavailable);
      await tester.tap(find.byTooltip('홈'));
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/groups');
      expect(find.text('요청을 완료하지 못했습니다. 다시 시도해주세요.'), findsOneWidget);
      groups.loadFailure = null;
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();

      expect(find.text('이전 모임'), findsOneWidget);
      expect(find.text('다시 시도'), findsNothing);
    });

    for (final destination in ['/meetings/30/notices', '/groups']) {
      testWidgets('$destination 이동 뒤 도착한 조회 실패는 화면을 바꾸거나 안내를 표시하지 않는다', (
        tester,
      ) async {
        final router = await open(tester);
        final response = groups.pending[19] = Completer<CurrentGroup>();
        await tester.tap(find.byTooltip('홈'));
        await tester.pump();
        router.go(destination);
        await tester.pump();
        response.completeError(
          const GroupFailure(GroupFailureReason.forbidden),
        );
        await tester.pumpAndSettle();

        expect(router.routeInformationProvider.value.uri.path, destination);
        expect(find.text('모임 정보를 불러오지 못해 내 모임 목록으로 이동했어요.'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('화면을 닫은 뒤 도착한 조회 실패는 경로를 바꾸거나 오류를 발생시키지 않는다', (tester) async {
      final router = await open(tester);
      final response = groups.pending[19] = Completer<CurrentGroup>();
      await tester.tap(find.byTooltip('홈'));
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      response.completeError(const GroupFailure(GroupFailureReason.forbidden));
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        '/meetings/19/notices',
      );
      expect(tester.takeException(), isNull);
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

    testWidgets('모임 선택 중 Error가 발생하면 이전 상태를 복구하고 호출자에게 전달한다', (tester) async {
      await open(tester);
      final previous = container.read(groupProvider);
      final pending = groups.pending[19] = Completer<CurrentGroup>();
      final selection = container.read(groupProvider.notifier).selectGroup(19);
      final error = StateError('unexpected');
      pending.completeError(error);
      await expectLater(selection, throwsA(same(error)));
      expect(container.read(groupProvider), previous);
    });

    testWidgets('공지 뒤로가기 중 Error가 발생하면 보고하고 목록으로 복귀한다', (tester) async {
      final router = await open(tester);
      final pending = groups.pending[19] = Completer<CurrentGroup>();
      await tester.binding.handlePopRoute();
      final error = StateError('unexpected');
      pending.completeError(error);
      await tester.pump();
      expect(tester.takeException(), same(error));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/groups');
      expect(find.byType(GroupListPage), findsOneWidget);
      expect(find.text('모임 정보를 불러오지 못해 내 모임 목록으로 이동했어요.'), findsOneWidget);
      expect(container.read(groupProvider).currentGroup!.group.id, 7);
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
