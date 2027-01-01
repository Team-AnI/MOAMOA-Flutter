import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/widgets/moa_app_bar.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/domain/repositories/group_repository.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';
import 'package:moamoa/features/schedule/presentation/pages/schedule_create_page.dart';
import 'package:moamoa/features/schedule/presentation/pages/schedule_detail_page.dart';
import 'package:moamoa/features/schedule/presentation/pages/schedule_list_page.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:moamoa/features/schedule/presentation/widgets/schedule_calendar.dart';

import '../../fakes/fake_schedule_repository.dart';
import '../../fakes/fake_schedule_response_repository.dart';

void main() {
  final now = DateTime.now();
  final today7pm = DateTime(now.year, now.month, now.day, 19);
  final run = Schedule(
    id: 20,
    title: '10월 정기 러닝',
    description: '반포 한강공원 집합',
    startAt: today7pm,
    endAt: today7pm.add(const Duration(hours: 2)),
    location: '반포 한강공원',
  );

  late FakeScheduleRepository repository;

  /// 값이 있으면 내 역할 조회가 이 오류로 실패합니다.
  Object? roleError;

  FilledButton submitButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, '일정 만들기'));

  setUp(() {
    repository = FakeScheduleRepository(schedules: [run]);
    roleError = null;
  });

  Future<void> pumpPage(
    WidgetTester tester,
    Widget page, {
    bool isAdmin = true,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          scheduleRepositoryProvider.overrideWithValue(repository),
          scheduleResponseRepositoryProvider.overrideWithValue(
            FakeScheduleResponseRepository(
              responses: FakeScheduleResponseRepository.emptyScheduleResponses,
            ),
          ),
          groupMyRoleProvider.overrideWith((ref, groupId) async {
            if (roleError case final error?) throw error;
            return isAdmin ? MemberRole.admin : MemberRole.member;
          }),
        ],
        child: MaterialApp(
          home: page is ScheduleListPage ? Scaffold(body: page) : page,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('일정 목록', () {
    testWidgets('일정 카드에 제목, 장소, 상태를 보여준다', (tester) async {
      await pumpPage(tester, const ScheduleListPage(meetingId: 1));

      expect(find.text('10월 정기 러닝'), findsOneWidget);
      expect(find.text('반포 한강공원'), findsOneWidget);
      expect(find.text('${today7pm.month}월'), findsOneWidget);
      expect(find.text('${today7pm.day}'), findsOneWidget);
      expect(find.textContaining('19:00'), findsOneWidget); // 요일과 함께 표시
    });

    testWidgets('투표 중 일정은 날짜 대신 투표 배지와 투표 중 라벨을 보여주고 임시 시작 시각은 숨긴다', (
      tester,
    ) async {
      repository.schedules = [run.copyWith(status: ScheduleStatus.voting)];
      await pumpPage(tester, const ScheduleListPage(meetingId: 1));

      expect(find.text('투표'), findsOneWidget);
      expect(find.text('투표 중'), findsOneWidget);
      expect(find.text('확정'), findsNothing);
      expect(find.text('${today7pm.day}'), findsNothing);
      expect(find.textContaining('19:00'), findsNothing);
      expect(find.text('반포 한강공원'), findsOneWidget);
    });

    testWidgets('일정이 없으면 안내 문구를 보여준다', (tester) async {
      repository.schedules = [];

      await pumpPage(tester, const ScheduleListPage(meetingId: 1));

      expect(find.text('등록된 일정이 없어요'), findsOneWidget);
    });

    testWidgets('취소·알 수 없는 상태의 일정은 목록에 보여주지 않고 투표 중 일정은 보여준다', (tester) async {
      repository.schedules = [
        run,
        run.copyWith(id: 21, title: '취소한 모임', status: ScheduleStatus.canceled),
        run.copyWith(
          id: 22,
          title: '모르는 상태 모임',
          status: ScheduleStatus.unknown,
        ),
        run.copyWith(id: 23, title: '시간 투표 모임', status: ScheduleStatus.voting),
      ];
      await pumpPage(tester, const ScheduleListPage(meetingId: 1));

      expect(find.text('10월 정기 러닝'), findsOneWidget);
      expect(find.text('시간 투표 모임'), findsOneWidget);
      expect(find.text('취소한 모임'), findsNothing);
      expect(find.text('모르는 상태 모임'), findsNothing);
    });

    testWidgets('취소·알 수 없는 상태의 일정만 있으면 목록에 일정이 없다고 안내한다', (tester) async {
      repository.schedules = [
        run.copyWith(status: ScheduleStatus.canceled),
        run.copyWith(id: 21, status: ScheduleStatus.unknown),
      ];
      await pumpPage(tester, const ScheduleListPage(meetingId: 1));

      expect(find.text('등록된 일정이 없어요'), findsOneWidget);
      expect(find.text('10월 정기 러닝'), findsNothing);
    });

    testWidgets('관리자에게만 일정 만들기 버튼을 보여준다', (tester) async {
      await pumpPage(tester, const ScheduleListPage(meetingId: 1));
      expect(find.byKey(const Key('schedule-add-button')), findsOneWidget);

      // pumpWidget 은 기존 ProviderScope 를 그대로 다시 쓰고, 이때 overrideWith 로 넘긴 새 값은
      // 반영되지 않는다. 그래서 화면을 비워 스코프를 없앤 뒤 새로 띄운다.
      await tester.pumpWidget(const SizedBox());
      await pumpPage(
        tester,
        const ScheduleListPage(meetingId: 1),
        isAdmin: false,
      );
      expect(find.byKey(const Key('schedule-add-button')), findsNothing);
    });

    testWidgets('역할 조회에 실패하면 일정 만들기 버튼 대신 다시 시도 버튼을 보여준다', (tester) async {
      roleError = const GroupFailure(GroupFailureReason.unavailable);

      await pumpPage(tester, const ScheduleListPage(meetingId: 1));

      expect(find.byKey(const Key('schedule-add-button')), findsNothing);
      expect(find.byKey(const Key('group-role-retry-button')), findsOneWidget);
    });

    testWidgets('다시 시도해 관리자로 확인되면 일정 만들기 버튼을 보여준다', (tester) async {
      roleError = const GroupFailure(GroupFailureReason.unavailable);
      await pumpPage(tester, const ScheduleListPage(meetingId: 1));

      roleError = null;
      await tester.tap(find.byKey(const Key('group-role-retry-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('schedule-add-button')), findsOneWidget);
      expect(find.byKey(const Key('group-role-retry-button')), findsNothing);
    });

    testWidgets('캘린더 탭에서 선택한 날짜의 일정을 보여준다', (tester) async {
      await pumpPage(tester, const ScheduleListPage(meetingId: 1));

      await tester.tap(find.text('캘린더'));
      await tester.pumpAndSettle();

      expect(find.text('${now.year}년 ${now.month}월'), findsOneWidget);
      expect(find.text('19:00'), findsOneWidget);
      expect(find.text('2시간'), findsOneWidget);
      expect(find.text('10월 정기 러닝'), findsOneWidget);
    });
    testWidgets('캘린더 탭에서 불러오지 못하면 오류 문구를 보여준다', (tester) async {
      repository.error = Exception('network');
      await pumpPage(tester, const ScheduleListPage(meetingId: 1));

      await tester.tap(find.text('캘린더'));
      await tester.pumpAndSettle();

      expect(find.text('일정을 불러오지 못했어요'), findsOneWidget);
      expect(find.text('다시 시도'), findsOneWidget);
    });

    testWidgets('캘린더 탭에서 선택한 날짜에 일정이 없으면 안내 문구를 보여준다', (tester) async {
      repository.schedules = [];
      await pumpPage(tester, const ScheduleListPage(meetingId: 1));

      await tester.tap(find.text('캘린더'));
      await tester.pumpAndSettle();

      expect(find.text('선택한 날짜에 일정이 없어요'), findsOneWidget);
    });

    testWidgets('캘린더는 투표 중·취소·알 수 없는 상태의 일정만 있는 날짜에 점을 찍지 않는다', (tester) async {
      repository.schedules = [
        run.copyWith(status: ScheduleStatus.voting),
        run.copyWith(id: 21, status: ScheduleStatus.canceled),
        run.copyWith(id: 22, status: ScheduleStatus.unknown),
      ];
      await pumpPage(tester, const ScheduleListPage(meetingId: 1));

      await tester.tap(find.text('캘린더'));
      await tester.pumpAndSettle();

      final calendar = tester.widget<ScheduleCalendar>(
        find.byType(ScheduleCalendar),
      );
      expect(calendar.markedDays, isEmpty);
    });

    testWidgets('캘린더에서 선택한 날짜에 투표 중·취소·알 수 없는 상태의 일정만 있으면 일정이 없다고 안내한다', (
      tester,
    ) async {
      repository.schedules = [
        run.copyWith(status: ScheduleStatus.voting),
        run.copyWith(id: 21, status: ScheduleStatus.canceled),
        run.copyWith(id: 22, status: ScheduleStatus.unknown),
      ];
      await pumpPage(tester, const ScheduleListPage(meetingId: 1));

      await tester.tap(find.text('캘린더'));
      await tester.pumpAndSettle();

      expect(find.text('10월 정기 러닝'), findsNothing);
      expect(find.text('선택한 날짜에 일정이 없어요'), findsOneWidget);
    });

    testWidgets('캘린더는 투표로 확정한 일정을 선택한 날짜 아래에 보여준다', (tester) async {
      repository.schedules = [run.copyWith(status: ScheduleStatus.confirmed)];
      await pumpPage(tester, const ScheduleListPage(meetingId: 1));

      await tester.tap(find.text('캘린더'));
      await tester.pumpAndSettle();

      expect(find.text('10월 정기 러닝'), findsOneWidget);
    });

    testWidgets('캘린더에서 월을 바꾸면 선택 날짜도 그 달로 옮긴다', (tester) async {
      await pumpPage(tester, const ScheduleListPage(meetingId: 1));
      await tester.tap(find.text('캘린더'));
      await tester.pumpAndSettle();
      final next = DateTime(now.year, now.month + 1);

      await tester.tap(find.byKey(const Key('calendar-next-month')));
      await tester.pumpAndSettle();

      // 다음 달로 가면 그 달 1일이 선택된다. (이전 달 날짜가 남아 있으면 안 된다)
      expect(find.textContaining('${next.month}월 1일 '), findsOneWidget);

      await tester.tap(find.byKey(const Key('calendar-prev-month')));
      await tester.pumpAndSettle();

      // 이번 달로 돌아오면 오늘이 선택된다.
      expect(find.textContaining('${now.month}월 ${now.day}일 '), findsOneWidget);
    });
    testWidgets('목록과 캘린더를 오가도 보던 달과 선택 날짜가 유지된다', (tester) async {
      await pumpPage(tester, const ScheduleListPage(meetingId: 1));
      final next = DateTime(now.year, now.month + 1);
      await tester.tap(find.text('캘린더'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('calendar-next-month')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('목록'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('캘린더'));
      await tester.pumpAndSettle();

      expect(find.text('${next.year}년 ${next.month}월'), findsOneWidget);
      expect(find.textContaining('${next.month}월 1일 '), findsOneWidget);
    });
  });

  group('일정 만들기', () {
    /// 시작 일시로 다음 달 15일을 고릅니다. 시작 일시는 지금 이후여야 합니다.
    Future<void> pickNextMonthStart(WidgetTester tester) async {
      await tester.tap(find.text('날짜와 시간을 선택해 주세요').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }

    testWidgets('상단 바는 AppBar 를 사용한다', (tester) async {
      await pumpPage(tester, const ScheduleCreatePage(meetingId: 1));

      expect(find.byType(MoaAppBar), findsOneWidget);
    });

    testWidgets('필수 입력이 없으면 만들기 버튼이 비활성화된다', (tester) async {
      await pumpPage(tester, const ScheduleCreatePage(meetingId: 1));

      expect(submitButton(tester).onPressed, isNull);

      await tester.enterText(find.byType(TextField).first, '정모');
      await tester.pump();
      expect(submitButton(tester).onPressed, isNull);
    });

    testWidgets('이름과 시작 일시를 입력하면 만들기 버튼이 활성화된다', (tester) async {
      await pumpPage(tester, const ScheduleCreatePage(meetingId: 1));

      await tester.enterText(find.byType(TextField).first, '정모');
      await pickNextMonthStart(tester);

      expect(submitButton(tester).onPressed, isNotNull);
    });

    testWidgets('시작 일시가 지금보다 이르면 오류 문구를 보여주고 만들 수 없다', (tester) async {
      await pumpPage(tester, const ScheduleCreatePage(meetingId: 1));

      await tester.enterText(find.byType(TextField).first, '정모');
      await tester.tap(find.text('날짜와 시간을 선택해 주세요').first);
      await tester.pumpAndSettle();
      // 오늘 날짜 + 지금 시각(분 단위)은 이미 지난 시각입니다.
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.text('시작 일시는 지금 이후로 골라 주세요'), findsOneWidget);
      expect(submitButton(tester).onPressed, isNull);
    });

    testWidgets('일정 이름은 50자를 넘겨 입력할 수 없다', (tester) async {
      await pumpPage(tester, const ScheduleCreatePage(meetingId: 1));

      await tester.enterText(find.byType(TextField).first, '가' * 60);
      await tester.pump();

      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        '가' * 50,
      );
    });

    testWidgets('이모지로 서버 기준 50자를 넘는 일정 이름은 오류 문구를 보여주고 만들 수 없다', (
      tester,
    ) async {
      await pumpPage(tester, const ScheduleCreatePage(meetingId: 1));

      // 화면 글자로는 50자라 입력 칸 제한을 통과하지만, 서버(UTF-16)로는 52자입니다.
      await tester.enterText(find.byType(TextField).first, '${'가' * 48}🎉🎉');
      await pickNextMonthStart(tester);

      expect(find.textContaining('일정 이름은 50자 이하로'), findsOneWidget);
      expect(submitButton(tester).onPressed, isNull);
    });

    testWidgets('이모지로 서버 기준 255자를 넘는 장소는 오류 문구를 보여주고 만들 수 없다', (tester) async {
      await pumpPage(tester, const ScheduleCreatePage(meetingId: 1));

      await tester.enterText(find.byType(TextField).first, '정모');
      await pickNextMonthStart(tester);
      // 화면 글자로는 255자라 입력 칸 제한을 통과하지만, 서버(UTF-16)로는 256자입니다.
      await tester.enterText(find.byType(TextField).at(1), '${'가' * 254}🎉');
      await tester.pump();

      expect(find.textContaining('장소는 255자 이하로'), findsOneWidget);
      expect(submitButton(tester).onPressed, isNull);
    });
  });

  testWidgets('달력은 month 가 1일이 아니어도 1일의 요일 위치가 같다', (tester) async {
    Future<Offset> firstDayPosition(DateTime month) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScheduleCalendar(
              month: month,
              selected: DateTime(2026, 10, 20),
              markedDays: const {},
              onMonthChanged: (_) {},
              onSelected: (_) {},
            ),
          ),
        ),
      );
      return tester.getTopLeft(find.text('1'));
    }

    final fromFirst = await firstDayPosition(DateTime(2026, 10));
    final fromMiddle = await firstDayPosition(DateTime(2026, 10, 16));

    expect(fromMiddle, fromFirst);
  });

  testWidgets('일정 상세에 제목, 일시, 장소, 설명을 보여준다', (tester) async {
    await pumpPage(
      tester,
      const ScheduleDetailPage(meetingId: 1, scheduleId: 20),
    );

    expect(find.byType(MoaAppBar), findsOneWidget);
    expect(find.text('10월 정기 러닝'), findsOneWidget);
    expect(find.textContaining('오후 7:00'), findsOneWidget);
    expect(find.text('반포 한강공원'), findsOneWidget);
    expect(find.text('반포 한강공원 집합'), findsOneWidget);
  });
}
