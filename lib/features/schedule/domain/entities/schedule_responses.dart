import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_respondent.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_summary.dart';

part 'schedule_responses.freezed.dart';

/// 일정의 참석 현황입니다. (API 2-7)
///
/// - [responseDeadlineAt]: 실제로 적용되는 응답 마감. 시작 일시가 없는 투표 중 일정은 null 입니다.
/// - [myStatus]: 내 응답. 아직 응답하지 않았으면 null 입니다.
/// - 응답별 구성원 목록은 현재 모임 구성원 기준이고 가입 순입니다.
@freezed
abstract class ScheduleResponses with _$ScheduleResponses {
  const factory ScheduleResponses({
    DateTime? responseDeadlineAt,
    ScheduleResponseStatus? myStatus,
    required ScheduleResponseSummary summary,
    required List<ScheduleRespondent> attendingMembers,
    required List<ScheduleRespondent> notAttendingMembers,
    required List<ScheduleRespondent> undecidedMembers,
    required List<ScheduleRespondent> noResponseMembers,
  }) = _ScheduleResponses;
}
