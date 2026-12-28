import 'package:moamoa/features/attendance/domain/entities/attendance_list_request.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_member.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_update_request.dart';

abstract interface class AttendanceRepository {
  /// 모임 구성원 전체의 출석 상태를 구성원 목록(1-7)과 같은 순서로 돌려줍니다.
  Future<List<AttendanceMember>> getAttendances(AttendanceListRequest request);

  /// 요청에 담은 구성원의 출석을 저장하거나 수정합니다.
  Future<void> updateAttendances(AttendanceUpdateRequest request);
}
