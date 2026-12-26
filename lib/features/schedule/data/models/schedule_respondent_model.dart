import 'package:freezed_annotation/freezed_annotation.dart';

part 'schedule_respondent_model.freezed.dart';
part 'schedule_respondent_model.g.dart';

/// 참석 현황(2-7)의 attendingMembers · notAttendingMembers · undecidedMembers · noResponseMembers 항목
@freezed
abstract class ScheduleRespondentModel with _$ScheduleRespondentModel {
  const factory ScheduleRespondentModel({
    required int memberId,
    String? userName,

    /// LIGHT_BLUE · GRAY · BLUE · DARK
    String? profileColor,

    /// 마지막으로 응답한 일시. noResponseMembers 항목에는 없습니다.
    DateTime? respondedAt,
  }) = _ScheduleRespondentModel;

  factory ScheduleRespondentModel.fromJson(Map<String, dynamic> json) =>
      _$ScheduleRespondentModelFromJson(json);
}
