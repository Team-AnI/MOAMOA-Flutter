import 'package:freezed_annotation/freezed_annotation.dart';

import 'schedule_delete_status.dart';

part 'schedule_delete_state.freezed.dart';

/// 일정 취소 상태입니다. 현재 단계와 실패했을 때의 안내 문구를 담습니다.
@freezed
abstract class ScheduleDeleteState with _$ScheduleDeleteState {
  const factory ScheduleDeleteState({
    @Default(ScheduleDeleteStatus.initial) ScheduleDeleteStatus status,

    /// [status] 가 failure 일 때 서버가 보낸 안내 문구입니다. 없으면 화면 기본 문구를 씁니다.
    String? errorMessage,
  }) = _ScheduleDeleteState;
}
