import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_list_request.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_member.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_status.dart';
import 'package:moamoa/features/attendance/domain/usecases/get_attendances.dart';

import '../../fakes/fake_attendance_repository.dart';

void main() {
  late FakeAttendanceRepository repository;
  late GetAttendances getAttendances;

  setUp(() {
    repository = FakeAttendanceRepository();
    getAttendances = GetAttendancesImpl(attendanceRepository: repository);
  });

  group('GetAttendances', () {
    test('모임과 일정을 요청 객체로 만들어 조회하고 저장소가 준 순서 그대로 돌려준다', () async {
      repository.attendances = const [
        AttendanceMember(
          memberId: 3,
          userName: '김모아',
          profileColor: ProfileColor.lightBlue,
          status: AttendanceStatus.present,
        ),
        AttendanceMember(memberId: 9, profileColor: ProfileColor.blue),
      ];

      final attendances = await getAttendances(
        const GetAttendancesParams(meetingId: 1, scheduleId: 20),
      );

      expect(
        repository.listCalls.single,
        const AttendanceListRequest(meetingId: 1, scheduleId: 20),
      );
      expect(attendances, repository.attendances);
    });

    test('저장소가 실패하면 예외가 발생한다', () async {
      repository.error = Exception('network');

      expect(
        () => getAttendances(
          const GetAttendancesParams(meetingId: 1, scheduleId: 20),
        ),
        throwsException,
      );
    });
  });
}
