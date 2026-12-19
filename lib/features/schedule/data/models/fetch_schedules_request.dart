import 'package:freezed_annotation/freezed_annotation.dart';

part 'fetch_schedules_request.freezed.dart';

/// 일정 목록 조회(2-2) 요청. [from]~[to](포함, yyyy-MM-dd) 기간과 겹치는 일정을 조회합니다.
@freezed
abstract class FetchSchedulesRequest with _$FetchSchedulesRequest {
  const FetchSchedulesRequest._();

  const factory FetchSchedulesRequest({
    required int meetingId,
    required String from,
    required String to,
  }) = _FetchSchedulesRequest;

  /// 요청 Query Parameter (from, to)
  Map<String, String> toQueryParameters() => {'from': from, 'to': to};
}
