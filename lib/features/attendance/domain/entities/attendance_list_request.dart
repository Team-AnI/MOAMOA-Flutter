import 'package:freezed_annotation/freezed_annotation.dart';

part 'attendance_list_request.freezed.dart';

/// 일정의 출석 현황 조회 요청입니다. (API 6-2)
@freezed
abstract class AttendanceListRequest with _$AttendanceListRequest {
  const factory AttendanceListRequest({
    required int meetingId,
    required int scheduleId,
  }) = _AttendanceListRequest;
}
