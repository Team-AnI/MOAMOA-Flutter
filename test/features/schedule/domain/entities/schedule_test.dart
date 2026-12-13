import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';

void main() {
  group(Schedule, () {
    test('설명과 장소는 입력하지 않으면 빈 문자열이 되고, 종료 일시만 null 이 된다', () {
      final schedule = Schedule(
        id: 1,
        title: '정모',
        startAt: DateTime(2026, 10, 11, 7),
      );

      expect(schedule.description, '');
      expect(schedule.location, '');
      expect(schedule.endAt, isNull);
    });

    test('상태를 주지 않으면 바로 만든 일정이 되고, 투표 중일 때만 isVoting 이 true 가 된다', () {
      final startAt = DateTime(2026, 10, 11, 7);

      expect(
        Schedule(id: 1, title: '정모', startAt: startAt).status,
        ScheduleStatus.scheduled,
      );
      for (final status in ScheduleStatus.values) {
        final schedule = Schedule(
          id: 1,
          title: '정모',
          startAt: startAt,
          status: status,
        );
        expect(schedule.isVoting, status == ScheduleStatus.voting);
      }
    });
  });
}
