import 'package:freezed_annotation/freezed_annotation.dart';

import 'attendance_update_status.dart';

part 'attendance_update_state.freezed.dart';

/// 출석 저장 상태입니다.
@freezed
abstract class AttendanceUpdateState with _$AttendanceUpdateState {
  const factory AttendanceUpdateState({
    @Default(AttendanceUpdateStatus.initial) AttendanceUpdateStatus status,

    /// [status] 가 failure 일 때 보여줄 문구입니다.
    String? errorMessage,
  }) = _AttendanceUpdateState;
}
