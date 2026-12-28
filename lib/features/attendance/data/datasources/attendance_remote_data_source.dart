import '../models/update_attendances_request.dart';

/// 출석 API 호출 (API 명세 6장)
abstract interface class AttendanceRemoteDataSource {
  /// PATCH /v1/meetings/{meetingId}/schedules/{scheduleId}/attendances. 담은 구성원의 출석을 저장하거나 수정합니다.
  ///
  /// 응답으로 오는 저장된 출석 목록은 보낸 값과 같아 돌려주지 않습니다.
  Future<void> updateAttendances(UpdateAttendancesRequest request);
}
