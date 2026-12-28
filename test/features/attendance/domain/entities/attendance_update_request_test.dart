import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_update_request.dart';

void main() {
  group('AttendanceUpdateRequest', () {
    test('출석을 하나도 담지 않으면 AssertionError 가 발생한다', () {
      expect(
        () => AttendanceUpdateRequest(
          meetingId: 1,
          scheduleId: 20,
          statuses: const {},
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
