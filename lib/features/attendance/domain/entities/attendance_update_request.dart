import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_status.dart';

part 'attendance_update_request.freezed.dart';

/// 출석 처리 요청입니다. (API 6-1)
///
/// [statuses] 는 memberId 별 출석 상태입니다. 담은 구성원만 저장하거나 수정하고, 담지 않은 구성원은 그대로 둡니다.
/// memberId 를 키로 두어 같은 구성원을 두 번 담을 수 없고, 명세상 1명 이상이어야 해서 `@Assert` 로 막습니다.
@freezed
abstract class AttendanceUpdateRequest with _$AttendanceUpdateRequest {
  @Assert('statuses.isNotEmpty', '출석은 1명 이상 담아야 합니다.')
  factory AttendanceUpdateRequest({
    required int meetingId,
    required int scheduleId,
    required Map<int, AttendanceStatus> statuses,
  }) = _AttendanceUpdateRequest;
}
