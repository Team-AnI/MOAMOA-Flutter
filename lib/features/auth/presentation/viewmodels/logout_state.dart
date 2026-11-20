import 'package:freezed_annotation/freezed_annotation.dart';

import 'logout_status.dart';

part 'logout_state.freezed.dart';

/// 로그아웃 상태. 현재 단계와 실패 원인을 담습니다.
@freezed
abstract class LogoutState with _$LogoutState {
  const factory LogoutState({
    @Default(LogoutStatus.initial) LogoutStatus status,

    /// [status] 가 failure 일 때만 값이 있습니다.
    Object? error,
  }) = _LogoutState;
}

extension LogoutStateX on LogoutState {
  bool get isSubmitting => status == LogoutStatus.submitting;
}
