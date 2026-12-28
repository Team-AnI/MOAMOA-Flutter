import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_update_request.dart';

void main() {
  group(ScheduleUpdateRequest, () {
    test('종료 일시 비우기만 요청하면 종료 일시 없이 만들어진다', () {
      const request = ScheduleUpdateRequest(
        meetingId: 1,
        scheduleId: 20,
        clearEndAt: true,
      );

      expect(request.clearEndAt, isTrue);
      expect(request.endAt, isNull);
    });

    test('참석 응답 마감 비우기와 참석 응답 마감을 함께 넣으면 AssertionError 가 난다', () {
      expect(
        () => ScheduleUpdateRequest(
          meetingId: 1,
          scheduleId: 20,
          responseDeadlineAt: DateTime(DateTime.now().year + 1, 10, 10, 23, 59),
          clearResponseDeadlineAt: true,
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('종료 일시 비우기와 종료 일시를 함께 넣으면 AssertionError 가 난다', () {
      expect(
        () => ScheduleUpdateRequest(
          meetingId: 1,
          scheduleId: 20,
          endAt: DateTime(2030, 10, 20, 21),
          clearEndAt: true,
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
