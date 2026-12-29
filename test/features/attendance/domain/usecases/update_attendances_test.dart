import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_status.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_update_request.dart';
import 'package:moamoa/features/attendance/domain/usecases/update_attendances.dart';

import '../../fakes/fake_attendance_repository.dart';

void main() {
  late FakeAttendanceRepository repository;
  late UpdateAttendances updateAttendances;

  setUp(() {
    repository = FakeAttendanceRepository();
    updateAttendances = UpdateAttendancesImpl(attendanceRepository: repository);
  });

  group('UpdateAttendances', () {
    test('구성원별 출석 상태를 요청 객체로 만들어 저장을 요청한다', () async {
      await updateAttendances(
        UpdateAttendancesParams(
          meetingId: 1,
          scheduleId: 20,
          statuses: const {
            3: AttendanceStatus.present,
            5: AttendanceStatus.late,
            7: AttendanceStatus.absent,
          },
        ),
      );

      expect(
        repository.updateCalls.single,
        AttendanceUpdateRequest(
          meetingId: 1,
          scheduleId: 20,
          statuses: const {
            3: AttendanceStatus.present,
            5: AttendanceStatus.late,
            7: AttendanceStatus.absent,
          },
        ),
      );
    });

    test('저장소가 실패하면 예외가 발생한다', () async {
      repository.error = Exception('network');

      expect(
        () => updateAttendances(
          UpdateAttendancesParams(
            meetingId: 1,
            scheduleId: 20,
            statuses: const {3: AttendanceStatus.present},
          ),
        ),
        throwsException,
      );
    });

    test('출석을 하나도 담지 않은 파라미터를 만들면 AssertionError 가 발생한다', () {
      expect(
        () => UpdateAttendancesParams(
          meetingId: 1,
          scheduleId: 20,
          statuses: const {},
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
