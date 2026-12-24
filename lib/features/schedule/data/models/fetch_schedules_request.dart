import 'package:freezed_annotation/freezed_annotation.dart';

part 'fetch_schedules_request.freezed.dart';
part 'fetch_schedules_request.g.dart';

/// 일정 목록 조회(2-2) 요청. [toJson] 은 Query Parameter(from, to)가 됩니다.
/// [from]~[to](포함) 기간과 겹치는 일정을 조회합니다. 날짜는 기기 시간대의 날짜 그대로 yyyy-MM-dd 로 보냅니다.
@freezed
abstract class FetchSchedulesRequest with _$FetchSchedulesRequest {
  const factory FetchSchedulesRequest({
    @JsonKey(includeToJson: false) required int meetingId,
    @JsonKey(toJson: _dateString) required DateTime from,
    @JsonKey(toJson: _dateString) required DateTime to,
  }) = _FetchSchedulesRequest;

  factory FetchSchedulesRequest.fromJson(Map<String, dynamic> json) =>
      _$FetchSchedulesRequestFromJson(json);
}

String _dateString(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
