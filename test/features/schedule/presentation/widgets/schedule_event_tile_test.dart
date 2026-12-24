import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';
import 'package:moamoa/features/schedule/presentation/widgets/schedule_event_tile.dart';

void main() {
  final nextWeek = DateTime.now().add(const Duration(days: 7));
  final schedule = Schedule(
    id: 1,
    title: '정기 러닝',
    startAt: DateTime(nextWeek.year, nextWeek.month, nextWeek.day, 19),
    location: '반포 한강공원',
  );

  Future<void> pumpTile(WidgetTester tester, Schedule schedule) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ScheduleEventTile(schedule: schedule)),
      ),
    );
  }

  group(ScheduleEventTile, () {
    testWidgets('투표 중 일정이면 상태 라벨에 "투표 중" 이 보인다', (tester) async {
      await pumpTile(tester, schedule.copyWith(status: ScheduleStatus.voting));

      expect(find.text('투표 중'), findsOneWidget);
      expect(find.text('확정'), findsNothing);
    });

    testWidgets('시작 전인 확정 일정이면 상태 라벨에 "확정" 이 보인다', (tester) async {
      await pumpTile(tester, schedule);

      expect(find.text('확정'), findsOneWidget);
    });
  });
}
