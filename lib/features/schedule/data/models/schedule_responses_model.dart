import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_respondent.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses.dart';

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

extension ScheduleResponsesModelX on ScheduleResponsesModel {
  ScheduleResponses toEntity() => ScheduleResponses(
    responseDeadlineAt: responseDeadlineAt,
    myStatus: _myStatus,
    summary: summary.toEntity(),
    attendingMembers: _entities(attendingMembers),
    notAttendingMembers: _entities(notAttendingMembers),
    undecidedMembers: _entities(undecidedMembers),
    noResponseMembers: _entities(noResponseMembers),
  );

  /// 응답하지 않았으면 null 입니다. 모르는 값이면 FormatException 을 던져 Repository 가 `UnexpectedFailure` 로 바꾸게 합니다.
  ScheduleResponseStatus? get _myStatus => switch (myStatus) {
    null => null,
    'ATTENDING' => ScheduleResponseStatus.attending,
    'NOT_ATTENDING' => ScheduleResponseStatus.notAttending,
    'UNDECIDED' => ScheduleResponseStatus.undecided,
    final unknown => throw FormatException('알 수 없는 참석 응답입니다: $unknown'),
  };
}

List<ScheduleRespondent> _entities(List<ScheduleRespondentModel> members) => [
  for (final member in members) member.toEntity(),
];
