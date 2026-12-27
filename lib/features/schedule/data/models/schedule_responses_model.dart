import 'package:freezed_annotation/freezed_annotation.dart';

import 'schedule_respondent_model.dart';
import 'schedule_response_summary_model.dart';

part 'schedule_responses_model.freezed.dart';
part 'schedule_responses_model.g.dart';

/// 참석 현황 조회(2-7) 응답. 현재 모임 구성원 기준이고, 목록은 가입 순입니다.
@freezed
abstract class ScheduleResponsesModel with _$ScheduleResponsesModel {
  const factory ScheduleResponsesModel({
    /// 실제로 적용되는 응답 마감. 시작 일시가 없는 투표 중 일정은 null 입니다.
    DateTime? responseDeadlineAt,

    /// 내 응답 ATTENDING · NOT_ATTENDING · UNDECIDED. 응답하지 않았으면 null 입니다.
    String? myStatus,
    required ScheduleResponseSummaryModel summary,
    required List<ScheduleRespondentModel> attendingMembers,
    required List<ScheduleRespondentModel> notAttendingMembers,
    required List<ScheduleRespondentModel> undecidedMembers,
    required List<ScheduleRespondentModel> noResponseMembers,
  }) = _ScheduleResponsesModel;

  factory ScheduleResponsesModel.fromJson(Map<String, dynamic> json) =>
      _$ScheduleResponsesModelFromJson(json);
}
