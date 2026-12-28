import 'package:freezed_annotation/freezed_annotation.dart';

import 'schedule_status.dart';

part 'schedule.freezed.dart';

@freezed
abstract class Schedule with _$Schedule {
  const factory Schedule({
    required int id,
    required String title,
    @Default('') String description,
    required DateTime startAt,
    DateTime? endAt,
    @Default('') String location,

    /// 준비물. 없으면 빈 문자열입니다. 상세 조회(2-3)에만 있고 목록에서는 빈 문자열입니다.
    @Default('') String preparation,

    /// 참석 응답 마감. 정하지 않았으면 null 이고, 그때는 시작 일시까지 응답할 수 있습니다. 상세 조회(2-3)에만 있습니다.
    DateTime? responseDeadlineAt,
    @Default(ScheduleStatus.scheduled) ScheduleStatus status,
  }) = _Schedule;
}

extension ScheduleX on Schedule {
  /// 투표로 시간을 정하는 중인 일정입니다. [startAt] 은 가장 이른 후보 시간이 임시로 들어 있습니다.
  bool get isVoting => status == ScheduleStatus.voting;
}
