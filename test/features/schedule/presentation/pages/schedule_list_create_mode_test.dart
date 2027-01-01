import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/presentation/pages/schedule_list_page.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:moamoa/features/schedule/presentation/widgets/schedule_create_mode_sheet.dart';

import '../../fakes/fake_schedule_repository.dart';

void main() {
  final now = DateTime.now();
  final run = Schedule(
    id: 20,
    title: '정기 러닝',
    startAt: DateTime(now.year, now.month, now.day, 19),
  );
  late FakeScheduleRepository repository;

  /// 투표 만들기 화면 대신, 누르면 만든 일정 id(21)를 돌려주거나 그냥 닫는 화면입니다.
  Widget voteCreateStub(BuildContext context) => Scaffold(
    body: Column(
      children: [
        TextButton(
          onPressed: () => context.pop(21),
          child: const Text('투표 만들기 완료'),
        ),
        TextButton(
          onPressed: () => context.pop(),
          child: const Text('투표 만들기 닫기'),
        ),
      ],
    ),
  );

  Future<void> pumpList(WidgetTester tester) async {
    repository = FakeScheduleRepository(schedules: [run]);
    final router = GoRouter(
      initialLocation: '/meetings/1/schedules',
      routes: [
        GoRoute(
          path: '/meetings/1/schedules',
          builder: (_, _) =>
              const Scaffold(body: ScheduleListPage(meetingId: 1)),
          routes: [
            GoRoute(
              path: 'new',
              builder: (_, _) => const Scaffold(body: Text('일정 만들기 화면')),
            ),
            GoRoute(
              path: 'votes/new',
              builder: (context, _) => voteCreateStub(context),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          scheduleRepositoryProvider.overrideWithValue(repository),
          groupMyRoleProvider.overrideWith(
            (ref, groupId) async => MemberRole.admin,
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openModeSheet(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('schedule-add-button')));
    await tester.pumpAndSettle();
  }

  group('ScheduleListPage 일정 만들기 방식', () {
    testWidgets('일정 추가를 누르면 바로 정하기·투표로 정하기 방식 시트를 연다', (tester) async {
      await pumpList(tester);

      await openModeSheet(tester);

      expect(find.byType(ScheduleCreateModeSheet), findsOneWidget);
      expect(find.text('바로 정하기'), findsOneWidget);
      expect(find.text('투표로 정하기'), findsOneWidget);
    });

    testWidgets('일정 추가를 빠르게 두 번 눌러도 방식 시트는 하나만 연다', (tester) async {
      await pumpList(tester);

      await tester.tap(find.byKey(const Key('schedule-add-button')));
      // 첫 탭에서 시트가 바로 열려, 두 번째 탭은 버튼이 아니라 시트 뒤 barrier 에 닿습니다.
      await tester.tap(
        find.byKey(const Key('schedule-add-button')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(ScheduleCreateModeSheet, skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('바로 정하기를 고르면 일정 만들기 화면으로 간다', (tester) async {
      await pumpList(tester);
      await openModeSheet(tester);

      await tester.tap(find.text('바로 정하기'));
      await tester.pumpAndSettle();

      expect(find.text('일정 만들기 화면'), findsOneWidget);
    });

    testWidgets('투표로 정하기로 투표를 만들고 돌아오면 일정 목록을 다시 불러온다', (tester) async {
      await pumpList(tester);
      final before = repository.listCallCount;
      await openModeSheet(tester);

      await tester.tap(find.text('투표로 정하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('투표 만들기 완료'));
      await tester.pumpAndSettle();

      expect(find.byType(ScheduleListPage), findsOneWidget);
      expect(repository.listCallCount, before + 1);
    });

    testWidgets('투표 만들기를 그냥 닫고 돌아오면 일정 목록을 다시 불러오지 않는다', (tester) async {
      await pumpList(tester);
      final before = repository.listCallCount;
      await openModeSheet(tester);

      await tester.tap(find.text('투표로 정하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('투표 만들기 닫기'));
      await tester.pumpAndSettle();

      expect(find.byType(ScheduleListPage), findsOneWidget);
      expect(repository.listCallCount, before);
    });

    testWidgets('방식 시트를 그냥 닫으면 어느 화면으로도 가지 않는다', (tester) async {
      await pumpList(tester);
      await openModeSheet(tester);

      // 시트 바로 위(barrier)를 눌러 닫습니다. 시트 크기가 바뀌어도 시트 밖을 누르도록 시트 위치에서 계산합니다.
      final sheetTop = tester.getTopLeft(find.byType(ScheduleCreateModeSheet));
      await tester.tapAt(Offset(sheetTop.dx + 20, sheetTop.dy - 20));
      await tester.pumpAndSettle();

      expect(find.byType(ScheduleCreateModeSheet), findsNothing);
      expect(find.text('일정 만들기 화면'), findsNothing);
      expect(find.byType(ScheduleListPage), findsOneWidget);
    });
  });
}
