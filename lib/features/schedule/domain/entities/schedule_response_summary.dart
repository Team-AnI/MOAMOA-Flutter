import 'package:freezed_annotation/freezed_annotation.dart';

part 'schedule_response_summary.freezed.dart';

/// 참석 현황(2-7)의 응답별 인원입니다. [totalCount] 는 현재 모임 구성원 수입니다.
@freezed
abstract class ScheduleResponseSummary with _$ScheduleResponseSummary {
  const factory ScheduleResponseSummary({
    required int attendingCount,
    required int notAttendingCount,
    required int undecidedCount,
    required int noResponseCount,
    required int totalCount,
  }) = _ScheduleResponseSummary;
}
