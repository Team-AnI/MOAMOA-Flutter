import 'package:moamoa/features/attendance/domain/entities/attendance_update_request.dart';

import 'fake_attendance_repository.dart';

/// 저장하면 받은 출석 상태를 현황에 반영하는 저장소입니다(서버 대신). 화면에서 칩을 눌러 바뀌는지 볼 때 씁니다.
class ApplyingAttendanceRepository extends FakeAttendanceRepository {
  @override
  Future<void> updateAttendances(AttendanceUpdateRequest request) async {
    await super.updateAttendances(request);
    attendances = [
      for (final member in attendances)
        member.copyWith(
          status: request.statuses[member.memberId] ?? member.status,
        ),
    ];
  }
}
