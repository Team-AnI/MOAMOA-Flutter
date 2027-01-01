import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_summary.dart';

part 'schedule_response_summary_model.freezed.dart';
part 'schedule_response_summary_model.g.dart';

/// 참석 현황(2-7)의 summary. 응답별 인원과 현재 구성원 수입니다.
@freezed
abstract class ScheduleResponseSummaryModel
    with _$ScheduleResponseSummaryModel {
  const factory ScheduleResponseSummaryModel({
    required int attendingCount,
    required int notAttendingCount,
    required int undecidedCount,
    required int noResponseCount,
    required int totalCount,
  }) = _ScheduleResponseSummaryModel;

  factory ScheduleResponseSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$ScheduleResponseSummaryModelFromJson(json);
}

extension ScheduleResponseSummaryModelX on ScheduleResponseSummaryModel {
  ScheduleResponseSummary toEntity() => ScheduleResponseSummary(
    attendingCount: attendingCount,
    notAttendingCount: notAttendingCount,
    undecidedCount: undecidedCount,
    noResponseCount: noResponseCount,
    totalCount: totalCount,
  );
}
