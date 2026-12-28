import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/features/vote/domain/usecases/create_vote.dart';

import '../providers/vote_providers.dart';
import '../vote_create_form.dart';
import '../vote_time_range.dart';
import 'vote_create_state.dart';
import 'vote_create_status.dart';

/// 투표 만들기 ViewModel 입니다. [meetingId] 모임에 만들 투표의 입력값을 들고 있다가 [submit] 으로 투표를 만듭니다.
class VoteCreateViewModel extends Notifier<VoteCreateState> {
  VoteCreateViewModel({required this.meetingId});

  final int meetingId;

  @override
  VoteCreateState build() => const VoteCreateState();

  void _changeForm(VoteCreateForm form) => state = state.copyWith(form: form);

  void changeTitle(String title) =>
      _changeForm(state.form.copyWith(title: title));

  /// [dates] 는 화면이 시각 없이 오름차순으로 정리해 넘깁니다.
  void changeDates(List<DateTime> dates) =>
      _changeForm(state.form.copyWith(dates: dates));

  void changeTimeRange(VoteTimeRange timeRange) =>
      _changeForm(state.form.copyWith(timeRange: timeRange));

  void changeDeadline(DateTime voteDeadlineAt) => _changeForm(
    state.form.copyWith(
      voteDeadlineAt: voteDeadlineAt,
      deadlinePassed: _hasPassed(voteDeadlineAt),
    ),
  );

  /// 서버는 마감이 지금 이후여야 받습니다. (API 5-1)
  static bool _hasPassed(DateTime time) => !time.isAfter(DateTime.now());

  /// 빈 항목이 있거나 마감이 지났으면 오류 문구만 보여주고, 아니면 투표를 만듭니다.
  Future<void> submit() async {
    if (state.submitting) return; // 중복 탭 방지
    // 고른 뒤 시간이 흘러 마감이 지났을 수 있어 제출할 때 한 번 더 확인합니다.
    if (state.form.voteDeadlineAt case final deadline?
        when _hasPassed(deadline)) {
      _changeForm(state.form.copyWith(deadlinePassed: true));
    }
    if (!state.form.canSubmit) {
      _changeForm(state.form.copyWith(showErrors: true));
      return;
    }
    final form = state.form;
    state = state.copyWith(
      status: VoteCreateStatus.submitting,
      errorMessage: null,
    );

    try {
      final scheduleId = await ref.read(createVoteProvider)(
        CreateVoteParams(
          meetingId: meetingId,
          title: form.title,
          voteDeadlineAt: form.voteDeadlineAt!,
          meetingTimes: form.meetingTimes,
        ),
      );
      if (!ref.mounted) return; // 제출 중에 화면이 닫힌 경우
      state = state.copyWith(
        status: VoteCreateStatus.success,
        createdScheduleId: scheduleId,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: VoteCreateStatus.failure,
        errorMessage: error is AppFailure
            ? error.userMessage
            : const AppFailure.unexpected().userMessage,
      );
    }
  }
}
