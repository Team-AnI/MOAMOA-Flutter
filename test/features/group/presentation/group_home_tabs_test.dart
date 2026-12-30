import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/app/meeting/meeting_header.dart';
import 'package:moamoa/app/meeting/meeting_shell.dart';
import 'package:moamoa/app/meeting/meeting_tab.dart';
import 'package:moamoa/app/meeting/meeting_tabs.dart';
import 'package:moamoa/app/router/app_router.dart';
import 'package:moamoa/app/theme/app_theme.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/widgets/moa_app_bar.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/presentation/pages/group_home_page.dart';
import 'package:moamoa/features/group/presentation/pages/group_members_page.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';
import 'package:moamoa/features/group/presentation/widgets/group_design.dart';
import 'package:moamoa/features/group/presentation/widgets/group_role_retry_button.dart';
import 'package:moamoa/features/notice/domain/entities/notice_exception.dart';
import 'package:moamoa/features/notice/domain/entities/notice_list_result.dart';
import 'package:moamoa/features/notice/presentation/pages/notice_detail_page.dart';
import 'package:moamoa/features/notice/presentation/pages/notice_list_page.dart';
import 'package:moamoa/features/notice/presentation/pages/notice_write_page.dart';
import 'package:moamoa/features/notice/presentation/providers/notice_providers.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_list_request.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';
import 'package:moamoa/features/schedule/presentation/pages/schedule_detail_page.dart';
import 'package:moamoa/features/schedule/presentation/pages/schedule_list_page.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';

import '../../notice/fakes/fake_notice_repository.dart';
import '../../schedule/fakes/fake_schedule_repository.dart';
import '../../schedule/fakes/fake_schedule_response_repository.dart';
import '../fake_group_repository.dart';
import 'group_list_design_test.dart' show capture;

class _Schedules extends FakeScheduleRepository {
  final requestedIds = <int>[];

  @override
  Future<List<Schedule>> getSchedules(ScheduleListRequest request) {
    requestedIds.add(request.meetingId);
    return super.getSchedules(request);
  }
}

class _Notices extends FakeNoticeRepository {
  final requestedIds = <int>[];

  @override
  Future<NoticeListResult> getNotices({
    required int meetingId,
    required int page,
    required int size,
  }) {
    requestedIds.add(meetingId);
    return super.getNotices(meetingId: meetingId, page: page, size: size);
  }
}

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Pretendard',
    )..addFont(rootBundle.load('assets/fonts/PretendardVariable.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  late ProviderContainer container;
  late _Schedules schedules;
  late _Notices notices;

  Future<(GoRouter, GlobalKey)> open(
    WidgetTester tester, {
    MemberRole role = MemberRole.member,
    int groupId = 7,
    double width = 393,
    bool selected = true,
    bool scheduleFailure = false,
    Future<MemberRole> Function(int)? loadRole,
    String location = '/groups/home',
  }) async {
    tester.view.physicalSize = Size(width, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    schedules = _Schedules()
      ..schedules = [Schedule(id: 31, title: '연결된 일정', startAt: DateTime.now())]
      ..error = scheduleFailure ? const UnexpectedFailure() : null;
    notices = _Notices()..notices.add(buildNotice(41, title: '연결된 공지'));
    final group = makeGroup(role);
    final groups = FakeGroupRepository()
      ..groups = [
        group.copyWith(
          group: group.group.copyWith(id: groupId, name: '스터디 모아'),
          membership: group.membership.copyWith(groupId: groupId),
        ),
        if (groupId != 19)
          group.copyWith(
            group: group.group.copyWith(id: 19, name: '주소의 모임'),
            membership: group.membership.copyWith(groupId: 19),
          ),
      ];
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        groupRepositoryProvider.overrideWithValue(groups),
        scheduleRepositoryProvider.overrideWithValue(schedules),
        scheduleResponseRepositoryProvider.overrideWithValue(
          FakeScheduleResponseRepository(
            responses: FakeScheduleResponseRepository.emptyScheduleResponses,
          ),
        ),
        noticeRepositoryProvider.overrideWithValue(notices),
        if (loadRole != null)
          groupMyRoleProvider.overrideWith((ref, groupId) => loadRole(groupId)),
      ],
    );
    addTearDown(container.dispose);
    if (selected) {
      await container.read(groupProvider.notifier).selectGroup(groupId);
    }
    final router = container.read(appRouterProvider);
    router.go(location);
    final boundary = GlobalKey();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(
          key: boundary,
          child: MaterialApp.router(
            theme: AppTheme.light,
            debugShowCheckedModeBanner: false,
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (router, boundary);
  }

  group(GroupHomePage, () {
    for (final width in [393.0, 320.0]) {
      testWidgets('${width.toInt()}px 일정 조회 오류 화면에서도 하단 홈 탭으로 나간다', (
        tester,
      ) async {
        await open(tester, width: width, scheduleFailure: true);
        await tester.tap(find.byTooltip('공지'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('일정'));
        await tester.pumpAndSettle();
        expect(find.text('일정을 불러오지 못했어요'), findsOneWidget);
        expect(find.byType(MeetingTabs), findsOneWidget);
        expect(find.byType(MeetingHeader), findsNothing);
        expect(
          tester.widget<MeetingTabs>(find.byType(MeetingTabs)).selectedTab,
          MeetingTab.schedule,
        );
        await tester.tap(find.byTooltip('홈'));
        await tester.pumpAndSettle();
        expect(find.byType(GroupHomePage), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('일정 목록과 캘린더가 비어 있어도 하단 공지 탭으로 이동한다', (tester) async {
      await open(tester);
      schedules.schedules.clear();
      await tester.tap(find.byTooltip('일정'));
      await tester.pumpAndSettle();
      expect(find.text('등록된 일정이 없어요'), findsOneWidget);
      await tester.tap(find.text('캘린더'));
      await tester.pumpAndSettle();
      expect(find.text('선택한 날짜에 일정이 없어요'), findsOneWidget);
      expect(find.byType(MeetingTabs), findsOneWidget);
      await tester.tap(find.byTooltip('공지'));
      await tester.pumpAndSettle();
      expect(find.byType(NoticeListPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('일정 표시 기준을 유지하면서 목록·캘린더와 하단 탭을 이동한다', (tester) async {
      await open(tester);
      final schedule = schedules.schedules.single;
      schedules.schedules = [
        schedule,
        schedule.copyWith(
          id: 32,
          title: '투표로 시간 정하기',
          status: ScheduleStatus.voting,
        ),
        schedule.copyWith(
          id: 33,
          title: '취소한 일정',
          status: ScheduleStatus.canceled,
        ),
        schedule.copyWith(
          id: 34,
          title: '알 수 없는 일정',
          status: ScheduleStatus.unknown,
        ),
      ];

      await tester.tap(find.byTooltip('일정'));
      await tester.pumpAndSettle();
      expect(find.text('연결된 일정'), findsOneWidget);
      expect(find.text('투표로 시간 정하기'), findsOneWidget);
      expect(find.text('취소한 일정'), findsNothing);
      expect(find.text('알 수 없는 일정'), findsNothing);
      expect(find.byType(MeetingTabs), findsOneWidget);
      expect(find.byType(MeetingHeader), findsNothing);

      await tester.tap(find.text('캘린더'));
      await tester.pumpAndSettle();
      expect(find.text('연결된 일정'), findsOneWidget);
      expect(find.text('투표로 시간 정하기'), findsNothing);
      expect(find.text('취소한 일정'), findsNothing);
      expect(find.text('알 수 없는 일정'), findsNothing);
      expect(find.byType(MeetingTabs), findsOneWidget);

      await tester.tap(find.byTooltip('공지'));
      await tester.pumpAndSettle();
      expect(find.byType(NoticeListPage), findsOneWidget);
      await tester.tap(find.byTooltip('홈'));
      await tester.pumpAndSettle();
      expect(find.byType(GroupHomePage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('다른 모임 일정 주소에서 홈 탭을 누르면 주소의 모임 홈을 연다', (tester) async {
      await open(tester, location: '/meetings/19/schedules');
      expect(find.byType(MeetingHeader), findsNothing);
      await tester.tap(find.byTooltip('홈'));
      await tester.pumpAndSettle();
      expect(container.read(groupProvider).currentGroup!.group.id, 19);
      expect(find.text('주소의 모임'), findsOneWidget);
      expect(find.byType(GroupHomePage), findsOneWidget);
    });

    for (final path in [
      '/meetings/7/schedules/31',
      '/meetings/7/schedules/new',
      '/meetings/7/schedules/31/edit',
    ]) {
      testWidgets('$path 직접 진입 후 화면 뒤로 버튼으로 일정 목록과 탭에 복귀한다', (tester) async {
        await open(tester, location: path, role: MemberRole.admin);
        expect(find.byType(MeetingTabs), findsNothing);
        expect(find.byType(MoaAppBar), findsOneWidget);
        await tester.tap(
          find
              .descendant(
                of: find.byType(MoaAppBar),
                matching: find.byType(IconButton),
              )
              .first,
        );
        await tester.pumpAndSettle();
        if (path.endsWith('/edit')) {
          expect(find.byType(ScheduleDetailPage), findsOneWidget);
          expect(find.byType(MeetingTabs), findsNothing);
          await tester.tap(
            find
                .descendant(
                  of: find.byType(MoaAppBar),
                  matching: find.byType(IconButton),
                )
                .first,
          );
          await tester.pumpAndSettle();
        }
        expect(find.byType(ScheduleListPage), findsOneWidget);
        expect(find.byType(MeetingTabs), findsOneWidget);
        expect(find.byType(MeetingHeader), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    for (final (roleLabel, role) in [
      ('관리자', MemberRole.admin),
      ('일반 구성원', MemberRole.member),
    ]) {
      for (final (width, groupId) in [(393.0, 7), (320.0, 19)]) {
        for (final tab in ['일정', '공지']) {
          testWidgets(
            '$roleLabel 역할로 ${width.toInt()}px 홈의 $tab 탭을 누르면 선택 모임 목록을 열고 뒤로 돌아온다',
            (tester) async {
              final (router, boundary) = await open(
                tester,
                role: role,
                groupId: groupId,
                width: width,
              );
              if (role == MemberRole.admin && tab == '일정') {
                await capture(tester, boundary, 'home-tabs-${width.toInt()}');
              }
              await tester.tap(find.text(tab));
              await tester.pumpAndSettle();
              if (tab == '일정') {
                expect(find.byType(ScheduleListPage), findsOneWidget);
                expect(schedules.requestedIds, [groupId]);
                expect(find.text('연결된 일정'), findsOneWidget);
                expect(
                  find.byKey(const Key('schedule-add-button')),
                  role == MemberRole.admin ? findsOneWidget : findsNothing,
                );
              } else {
                expect(find.byType(NoticeListPage), findsOneWidget);
                expect(notices.requestedIds, [groupId]);
                expect(find.text('연결된 공지'), findsOneWidget);
                expect(
                  find.byTooltip('공지 작성'),
                  role == MemberRole.admin ? findsOneWidget : findsNothing,
                );
              }
              if (role == MemberRole.admin) {
                await capture(
                  tester,
                  boundary,
                  '${tab == '일정' ? 'schedules' : 'notices'}-entry-${width.toInt()}',
                );
              }
              await tester.binding.handlePopRoute();
              await tester.pumpAndSettle();
              expect(find.byType(GroupHomePage), findsOneWidget);
              expect(
                router.routeInformationProvider.value.uri.path,
                '/groups/home',
              );
              expect(
                container.read(groupProvider).currentGroup?.group.id,
                groupId,
              );
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
    for (final width in [393.0, 320.0]) {
      testWidgets('${width.toInt()}px 공지 탭에서 공통 헤더·선택 표시를 유지하고 홈으로 이동한다', (
        tester,
      ) async {
        final (router, _) = await open(
          tester,
          width: width,
          role: MemberRole.admin,
        );
        final header = tester.element(find.byType(MeetingHeader));
        final tabs = tester.element(find.byType(MeetingTabs));
        await tester.tap(find.byTooltip('공지'));
        await tester.pumpAndSettle();
        expect(find.byType(MeetingShell, skipOffstage: false), findsOneWidget);
        expect(
          identical(header, tester.element(find.byType(MeetingHeader))),
          isTrue,
        );
        expect(
          identical(tabs, tester.element(find.byType(MeetingTabs))),
          isTrue,
        );
        expect(find.text('스터디 모아'), findsOneWidget);
        expect(find.byTooltip('모임 설정'), findsOneWidget);
        expect(
          tester.widget<MeetingTabs>(find.byType(MeetingTabs)).selectedTab,
          MeetingTab.notice,
        );
        final calls = notices.getNoticesCallCount;
        await tester.tap(find.byTooltip('공지'));
        await tester.pumpAndSettle();
        expect(notices.getNoticesCallCount, calls);
        await tester.tap(find.byTooltip('홈'));
        await tester.pumpAndSettle();
        expect(router.routeInformationProvider.value.uri.path, '/groups/home');
        expect(find.byType(GroupHomePage), findsOneWidget);
        expect(
          tester.widget<MeetingTabs>(find.byType(MeetingTabs)).selectedTab,
          MeetingTab.home,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('공지 조회에 실패해도 하단 홈 탭으로 나갈 수 있다', (tester) async {
      await open(tester);
      notices.error = const NoticeException('공지 조회 실패');
      await tester.tap(find.byTooltip('공지'));
      await tester.pumpAndSettle();
      expect(find.text('다시 시도'), findsOneWidget);
      expect(find.byType(MeetingTabs), findsOneWidget);
      await tester.tap(find.byTooltip('홈'));
      await tester.pumpAndSettle();
      expect(find.byType(GroupHomePage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('공지 탭에서 일정으로 이동해도 하단 공지 탭으로 복귀한다', (tester) async {
      await open(tester, groupId: 19);
      await tester.tap(find.byTooltip('공지'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('일정'));
      await tester.pumpAndSettle();
      expect(schedules.requestedIds, [19]);
      expect(find.byType(ScheduleListPage), findsOneWidget);
      expect(find.byType(MeetingTabs), findsOneWidget);
      expect(find.byType(MeetingHeader), findsNothing);
      await tester.tap(find.byTooltip('공지'));
      await tester.pumpAndSettle();
      expect(find.byType(NoticeListPage), findsOneWidget);
      expect(find.byType(MeetingTabs), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('공지 상세·작성은 쉘을 덮고 닫으면 공지 목록과 하단 탭을 복원한다', (tester) async {
      final (router, _) = await open(tester, role: MemberRole.admin);
      await tester.tap(find.byTooltip('공지'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('연결된 공지'));
      await tester.pumpAndSettle();
      expect(find.byType(NoticeDetailPage), findsOneWidget);
      expect(find.byType(MeetingTabs), findsNothing);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(MeetingTabs), findsOneWidget);
      await tester.tap(find.byTooltip('공지 작성'));
      await tester.pumpAndSettle();
      expect(find.byType(NoticeWritePage), findsOneWidget);
      expect(find.byType(MeetingTabs), findsNothing);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(NoticeListPage), findsOneWidget);
      expect(find.byType(MeetingTabs), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('공지 상세 주소로 바로 진입해도 뒤로 가면 목록 쉘이 표시된다', (tester) async {
      final (router, _) = await open(
        tester,
        location: '/meetings/7/notices/41',
      );
      expect(find.byType(NoticeDetailPage), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(NoticeListPage), findsOneWidget);
      expect(find.byType(MeetingTabs), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('다른 모임의 공지 주소로 진입하면 이전 모임의 이름·설정을 표시하지 않는다', (tester) async {
      final (router, _) = await open(
        tester,
        role: MemberRole.admin,
        location: '/meetings/19/notices',
      );
      expect(notices.requestedIds, [19]);
      expect(find.text('스터디 모아'), findsNothing);
      expect(find.byTooltip('모임 설정'), findsNothing);
      await tester.tap(find.byTooltip('홈'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/groups/home');
      expect(find.byType(GroupHomePage), findsOneWidget);
      expect(container.read(groupProvider).currentGroup!.group.id, 19);
      expect(find.text('주소의 모임'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('선택한 모임 없이 공지 주소로 진입해도 해당 모임 홈으로 이동한다', (tester) async {
      final (router, _) = await open(
        tester,
        selected: false,
        location: '/meetings/19/notices',
      );
      expect(find.byType(NoticeListPage), findsOneWidget);
      expect(find.byType(MeetingTabs), findsOneWidget);
      await tester.tap(find.byTooltip('홈'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/groups/home');
      expect(container.read(groupProvider).currentGroup!.group.id, 19);
      expect(find.text('주소의 모임'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('공지 수정 주소로 직접 진입하면 뒤로 상세와 목록 쉘에 복귀한다', (tester) async {
      final (router, _) = await open(
        tester,
        role: MemberRole.admin,
        location: '/meetings/7/notices/41/edit',
      );
      expect(find.byType(NoticeWritePage), findsOneWidget);
      expect(find.byType(MeetingTabs), findsNothing);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(NoticeDetailPage), findsOneWidget);
      expect(find.byType(MeetingTabs), findsNothing);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(NoticeListPage), findsOneWidget);
      expect(find.byType(MeetingTabs), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('공지·일정 탭 왕복과 재클릭을 반복하면 화면 스택 깊이가 일정하게 유지된다', (tester) async {
      final (router, _) = await open(tester);
      int rootPageCount() =>
          router.configuration.navigatorKey.currentState!.widget.pages.length;
      for (var cycle = 0; cycle < 30; cycle++) {
        expect(rootPageCount(), 1);
        await tester.tap(find.byTooltip('공지'));
        await tester.pumpAndSettle();
        expect(rootPageCount(), 1);
        expect(find.byType(MeetingShell, skipOffstage: false), findsOneWidget);
        for (var repeated = 0; repeated < 3; repeated++) {
          await tester.tap(find.byTooltip('공지'));
          await tester.pumpAndSettle();
          expect(rootPageCount(), 1);
          expect(
            find.byType(MeetingShell, skipOffstage: false),
            findsOneWidget,
          );
        }
        await tester.tap(find.byTooltip('일정'));
        await tester.pumpAndSettle();
        expect(rootPageCount(), 1);
        expect(find.byType(MeetingTabs), findsOneWidget);
        final nested = tester
            .widgetList<Navigator>(find.byType(Navigator, skipOffstage: false))
            .where(
              (navigator) => navigator.key != router.configuration.navigatorKey,
            );
        expect(nested.single.pages.length, 1);
        final calls = schedules.listCallCount;
        await tester.tap(find.byTooltip('일정'));
        await tester.pumpAndSettle();
        expect(schedules.listCallCount, calls);
        await tester.tap(find.byTooltip('공지'));
        await tester.pumpAndSettle();
        expect(find.byType(NoticeListPage), findsOneWidget);
        expect(rootPageCount(), 1);
        await tester.tap(find.byTooltip('홈'));
        await tester.pumpAndSettle();
        expect(find.byType(GroupHomePage), findsOneWidget);
        expect(find.byType(NoticeListPage, skipOffstage: false), findsNothing);
        expect(
          find.byType(ScheduleListPage, skipOffstage: false),
          findsNothing,
        );
        expect(rootPageCount(), 1);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('준비 중 탭은 이동하지 않고 미선택 모임 안내와 구분한다', (tester) async {
      final (router, _) = await open(tester);
      for (final label in ['회비', '내 정보']) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(router.routeInformationProvider.value.uri.path, '/groups/home');
        await tester.longPress(find.text(label));
        await tester.pumpAndSettle();
        expect(find.text('$label · 준비 중'), findsOneWidget);
        expect(find.text('모임을 선택해주세요'), findsNothing);
        await tester.tapAt(const Offset(10, 100));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('선택한 모임이 없으면 일정·공지 탭을 눌러도 홈에 머문다', (tester) async {
      await open(tester, selected: false);
      for (final tab in ['일정', '공지']) {
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        expect(find.byType(GroupHomePage), findsOneWidget);
        await tester.longPress(find.text(tab));
        await tester.pumpAndSettle();
        expect(find.text('모임을 선택해주세요'), findsOneWidget);
        expect(find.text('$tab · 준비 중'), findsNothing);
        await tester.tapAt(const Offset(10, 100));
        await tester.pumpAndSettle();
      }
      expect(schedules.requestedIds, isEmpty);
      expect(notices.requestedIds, isEmpty);
    });
    testWidgets('홈 진입 후 모임을 선택하면 공지 탭이 활성화되어 선택 모임으로 이동한다', (tester) async {
      await open(tester, selected: false, groupId: 19);
      await container.read(groupProvider.notifier).selectGroup(19);
      await tester.pumpAndSettle();

      expect(find.byTooltip('공지'), findsOneWidget);
      await tester.tap(find.text('공지'));
      await tester.pumpAndSettle();

      expect(find.byType(NoticeListPage), findsOneWidget);
      expect(notices.requestedIds, [19]);
      expect(find.byTooltip('공지 작성'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('선택 모임이 없는 홈에서 모임을 선택하면 구성원 요약과 목록 진입이 표시된다', (tester) async {
      await open(tester, selected: false);
      expect(find.text('내 모임 목록에서 모임을 선택해주세요.'), findsOneWidget);
      expect(find.byTooltip('구성원 목록'), findsNothing);
      final groups =
          container.read(groupRepositoryProvider) as FakeGroupRepository;
      groups.groups = groups.groups
          .map(
            (entry) => entry.group.id == 19
                ? entry.copyWith(group: entry.group.copyWith(memberCount: 8))
                : entry,
          )
          .toList();

      await container.read(groupProvider.notifier).selectGroup(19);
      await tester.pumpAndSettle();

      expect(find.text('내 모임 목록에서 모임을 선택해주세요.'), findsNothing);
      expect(find.text('8명'), findsOneWidget);
      await tester.tap(find.byTooltip('구성원 목록'));
      await tester.pumpAndSettle();
      expect(find.byType(GroupMembersPage), findsOneWidget);
      expect(
        tester.widget<GroupMembersPage>(find.byType(GroupMembersPage)).groupId,
        19,
      );
      expect(tester.takeException(), isNull);
    });

    for (final width in [393.0, 320.0]) {
      testWidgets('${width.toInt()}px 홈에서 모임을 바꾸면 새 모임의 구성원 수와 목록을 표시한다', (
        tester,
      ) async {
        await open(tester, width: width);
        final groups =
            container.read(groupRepositoryProvider) as FakeGroupRepository;
        groups.groups = groups.groups
            .map(
              (entry) => entry.copyWith(
                group: entry.group.copyWith(
                  memberCount: entry.group.id == 7 ? 3 : 9,
                ),
              ),
            )
            .toList();
        await container.read(groupProvider.notifier).loadGroups();
        await tester.pumpAndSettle();
        expect(find.text('3명'), findsOneWidget);

        await container.read(groupProvider.notifier).selectGroup(19);
        await tester.pumpAndSettle();

        expect(find.text('3명'), findsNothing);
        expect(find.text('9명'), findsOneWidget);
        await tester.tap(find.byTooltip('구성원 목록'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<GroupMembersPage>(find.byType(GroupMembersPage))
              .groupId,
          19,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('같은 모임을 새로 조회하면 구성원 수와 역할에 따른 표시색을 갱신한다', (tester) async {
      await open(tester, role: MemberRole.admin);
      final groups =
          container.read(groupRepositoryProvider) as FakeGroupRepository;
      groups.groups = groups.groups
          .map(
            (entry) => entry.group.id == 7
                ? entry.copyWith(group: entry.group.copyWith(memberCount: 8))
                : entry,
          )
          .toList();
      await container.read(groupProvider.notifier).loadGroups();
      await tester.pumpAndSettle();
      expect(find.text('8명'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('8명')).style?.color,
        GroupDesign.blue,
      );

      groups.groups = groups.groups
          .map(
            (entry) => entry.group.id == 7
                ? entry.copyWith(
                    membership: entry.membership.copyWith(
                      role: MemberRole.member,
                    ),
                  )
                : entry,
          )
          .toList();
      await container.read(groupProvider.notifier).loadGroups();
      await tester.pumpAndSettle();

      expect(find.text('8명'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('8명')).style?.color,
        GroupDesign.ink,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('새 목록에서 선택 모임이 사라지면 구성원 영역 대신 모임 선택 안내를 표시한다', (tester) async {
      await open(tester);
      expect(find.byTooltip('구성원 목록'), findsOneWidget);
      final groups =
          container.read(groupRepositoryProvider) as FakeGroupRepository;
      groups.groups = groups.groups
          .where((entry) => entry.group.id != 7)
          .toList();

      await container.read(groupProvider.notifier).loadGroups();
      await tester.pumpAndSettle();

      expect(container.read(groupProvider).currentGroup, isNull);
      expect(find.text('내 모임 목록에서 모임을 선택해주세요.'), findsOneWidget);
      expect(find.byTooltip('구성원 목록'), findsNothing);
      expect(find.text('구성원'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('일정 역할 조회 중에는 만들기를 숨기고 관리자 확인 후 하단 탭과 함께 표시한다', (tester) async {
      final role = Completer<MemberRole>();
      await open(
        tester,
        location: '/meetings/7/schedules',
        loadRole: (_) => role.future,
      );
      expect(find.byKey(const Key('schedule-add-button')), findsNothing);
      expect(find.byType(GroupRoleRetryButton), findsNothing);
      expect(find.byType(MeetingTabs), findsOneWidget);

      role.complete(MemberRole.admin);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('schedule-add-button')), findsOneWidget);
      expect(find.byType(MeetingTabs), findsOneWidget);
      expect(find.byType(MeetingHeader), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('일정 역할 조회가 실패하면 하단 탭을 유지하고 재시도 성공 후 관리자 만들기를 표시한다', (
      tester,
    ) async {
      var shouldFail = true;
      var requests = 0;
      await open(
        tester,
        location: '/meetings/7/schedules',
        loadRole: (_) async {
          requests++;
          if (shouldFail) throw Exception('역할 조회 실패');
          return MemberRole.admin;
        },
      );
      expect(find.byKey(const Key('schedule-add-button')), findsNothing);
      expect(find.byType(GroupRoleRetryButton), findsOneWidget);
      expect(find.byType(MeetingTabs), findsOneWidget);
      expect(requests, 1);

      shouldFail = false;
      await tester.tap(find.byType(GroupRoleRetryButton));
      await tester.pumpAndSettle();

      expect(requests, 2);
      expect(find.byType(GroupRoleRetryButton), findsNothing);
      expect(find.byKey(const Key('schedule-add-button')), findsOneWidget);
      expect(find.byType(MeetingTabs), findsOneWidget);
      await tester.tap(find.byTooltip('홈'));
      await tester.pumpAndSettle();
      expect(find.byType(GroupHomePage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('일정을 불러오지 못하면 기존 오류 화면을 표시하고 홈으로 돌아온다', (tester) async {
      await open(tester, scheduleFailure: true);
      await tester.tap(find.text('일정'));
      await tester.pumpAndSettle();
      expect(find.byType(ScheduleListPage), findsOneWidget);
      expect(find.text('다시 시도'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(GroupHomePage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
