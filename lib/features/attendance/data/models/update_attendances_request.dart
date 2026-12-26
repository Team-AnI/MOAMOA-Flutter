import 'package:freezed_annotation/freezed_annotation.dart';

import 'attendance_update.dart';

part 'update_attendances_request.freezed.dart';
part 'update_attendances_request.g.dart';

/// 출석 처리(6-1) 요청. [toJson] 은 요청 본문(attendances)이 됩니다.
///
/// 담은 구성원만 저장하거나 수정하고, 담지 않은 구성원의 출석은 그대로 둡니다.
/// 명세상 1명 이상이어야 하고 같은 구성원을 두 번 담을 수 없어 `@Assert` 로 막습니다.
@freezed
abstract class UpdateAttendancesRequest with _$UpdateAttendancesRequest {
  @Assert('attendances.isNotEmpty', '출석은 1명 이상 담아야 합니다.')
  @Assert(
    'attendances.map((a) => a.memberId).toSet().length == attendances.length',
    '같은 구성원을 두 번 담을 수 없습니다.',
  )
  factory UpdateAttendancesRequest({
    @JsonKey(includeToJson: false) required int meetingId,
    @JsonKey(includeToJson: false) required int scheduleId,
    @JsonKey(toJson: _attendancesToJson)
    required List<AttendanceUpdate> attendances,
  }) = _UpdateAttendancesRequest;

  factory UpdateAttendancesRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateAttendancesRequestFromJson(json);
}

/// 본문의 attendances 를 항목마다 { memberId, status } 로 바꿉니다.
List<Map<String, dynamic>> _attendancesToJson(
  List<AttendanceUpdate> attendances,
) => [for (final attendance in attendances) attendance.toJson()];
