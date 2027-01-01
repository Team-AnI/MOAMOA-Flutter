import 'package:freezed_annotation/freezed_annotation.dart';

import 'schedule_response_submit_status.dart';

part 'schedule_response_submit_state.freezed.dart';

/// 내 참석 응답 보내기 상태입니다.
@freezed
abstract class ScheduleResponseSubmitState with _$ScheduleResponseSubmitState {
  const factory ScheduleResponseSubmitState({
    @Default(ScheduleResponseSubmitStatus.initial)
    ScheduleResponseSubmitStatus status,

    /// [status] 가 failure 일 때 보여줄 문구입니다.
    String? errorMessage,
  }) = _ScheduleResponseSubmitState;
}
