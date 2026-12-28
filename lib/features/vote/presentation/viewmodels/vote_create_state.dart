import 'package:freezed_annotation/freezed_annotation.dart';

import '../vote_create_form.dart';
import 'vote_create_status.dart';

part 'vote_create_state.freezed.dart';

/// 투표 만들기 화면의 입력값과 제출 상태입니다.
@freezed
abstract class VoteCreateState with _$VoteCreateState {
  const factory VoteCreateState({
    @Default(VoteCreateForm()) VoteCreateForm form,
    @Default(VoteCreateStatus.initial) VoteCreateStatus status,

    /// [status] 가 success 일 때만 값이 있습니다. 투표로 만든 일정의 id 입니다.
    int? createdScheduleId,

    /// [status] 가 failure 일 때 보여줄 문구입니다.
    String? errorMessage,
  }) = _VoteCreateState;
}

extension VoteCreateStateX on VoteCreateState {
  bool get submitting => status == VoteCreateStatus.submitting;
}
