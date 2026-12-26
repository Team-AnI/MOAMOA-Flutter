import '../models/attendance_member_model.dart';
import '../models/fetch_attendances_request.dart';

/// 출석 API 호출 (API 명세 6장)
abstract interface class AttendanceRemoteDataSource {
  /// GET /v1/meetings/{meetingId}/schedules/{scheduleId}/attendances. 모임 구성원 전체의 출석 상태를 구성원 목록(1-7)과 같은 순서로 돌려줍니다.
  ///
  /// 응답의 scheduleId 는 요청한 값과 같아 돌려주지 않습니다.
  Future<List<AttendanceMemberModel>> fetchAttendances(
    FetchAttendancesRequest request,
  );
}
