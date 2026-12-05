import 'package:freezed_annotation/freezed_annotation.dart';

import 'schedule_edit_status.dart';

part 'schedule_edit_state.freezed.dart';

/// 일정 수정 화면의 상태입니다. 현재 단계와 바뀐 값을 담습니다.
///
/// 바뀐 값은 화면이 원래 값과 비교해서 알려줍니다. 원래 값과 같으면 null 이고, null 인 값은 저장하지 않습니다.
/// 설명·장소를 지우면 `''` 이고, 원래 있던 종료 일시를 지우면 [clearEndAt] 이 true 입니다. 둘 다 서버에서 비웁니다.
@freezed
abstract class ScheduleEditState with _$ScheduleEditState {
  const factory ScheduleEditState({
    @Default(ScheduleEditStatus.initial) ScheduleEditStatus status,
    String? title,
    String? description,
    DateTime? startAt,
    DateTime? endAt,
    String? location,
    @Default(false) bool clearEndAt,

    /// [status] 가 failure 일 때 서버가 보낸 안내 문구입니다. 없으면 화면 기본 문구를 씁니다.
    String? errorMessage,
  }) = _ScheduleEditState;
}
