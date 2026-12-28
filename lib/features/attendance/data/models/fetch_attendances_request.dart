import 'package:freezed_annotation/freezed_annotation.dart';

part 'fetch_attendances_request.freezed.dart';

/// 출석 현황 조회(6-2) 요청. 요청 본문은 없고 경로에만 씁니다.
@freezed
abstract class FetchAttendancesRequest with _$FetchAttendancesRequest {
  const factory FetchAttendancesRequest({
    required int meetingId,
    required int scheduleId,
  }) = _FetchAttendancesRequest;
}
