import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';
import 'package:moamoa/features/schedule/presentation/schedule_visibility.dart';

void main() {
  final schedule = Schedule(id: 1, title: '정기 모임', startAt: DateTime.now());

  group('ScheduleVisibilityX.isShownOnCalendar', () {
    for (final (status, shown) in [
      (ScheduleStatus.scheduled, true),
      (ScheduleStatus.confirmed, true),
      (ScheduleStatus.voting, false),
      (ScheduleStatus.canceled, false),
      (ScheduleStatus.unknown, false),
    ]) {
      test('${status.name} 일정은 캘린더에 ${shown ? '보여준다' : '보여주지 않는다'}', () {
        expect(schedule.copyWith(status: status).isShownOnCalendar, shown);
      });
    }
  });

  group('ScheduleVisibilityX.isShownOnList', () {
    for (final (status, shown) in [
      (ScheduleStatus.scheduled, true),
      (ScheduleStatus.confirmed, true),
      (ScheduleStatus.voting, true),
      (ScheduleStatus.canceled, false),
      (ScheduleStatus.unknown, false),
    ]) {
      test('${status.name} 일정은 목록에 ${shown ? '보여준다' : '보여주지 않는다'}', () {
        expect(schedule.copyWith(status: status).isShownOnList, shown);
      });
    }
  });
}
