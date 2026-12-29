import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/core/constants/profile_color.dart';

part 'schedule_respondent.freezed.dart';

/// 참석 현황(2-7)의 구성원 한 명입니다.
///
/// [memberId] 는 구성원 목록(1-7)의 memberId 입니다. [respondedAt] 은 마지막으로 응답한 일시이고, 미응답 구성원은 null 입니다.
@freezed
abstract class ScheduleRespondent with _$ScheduleRespondent {
  const factory ScheduleRespondent({
    required int memberId,
    String? userName,
    required ProfileColor profileColor,
    DateTime? respondedAt,
  }) = _ScheduleRespondent;
}
