import '../models/attendance_member_model.dart';
import '../models/fetch_attendances_request.dart';
import '../models/update_attendances_request.dart';

/// 출석 API 호출 (API 명세 6장)
abstract interface class AttendanceRemoteDataSource {
  /// PATCH /v1/meetings/{meetingId}/schedules/{scheduleId}/attendances. 담은 구성원의 출석을 저장하거나 수정합니다.
  ///
  /// 응답으로 오는 저장된 출석 목록은 보낸 값과 같아 돌려주지 않습니다.
  Future<void> updateAttendances(UpdateAttendancesRequest request);

  /// GET /v1/meetings/{meetingId}/schedules/{scheduleId}/attendances. 모임 구성원 전체의 출석 상태를 구성원 목록(1-7)과 같은 순서로 돌려줍니다.
  ///
  /// 응답의 scheduleId 는 요청한 값과 같아 돌려주지 않습니다.
  Future<List<AttendanceMemberModel>> fetchAttendances(
    FetchAttendancesRequest request,
  );
}
