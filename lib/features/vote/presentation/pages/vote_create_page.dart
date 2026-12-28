import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/core/utils/moa_snack_bar.dart';

import '../providers/vote_providers.dart';
import '../viewmodels/vote_create_state.dart';
import '../viewmodels/vote_create_status.dart';
import '../widgets/vote_create_view.dart';

/// 투표로 일정 만들기 화면 (관리자). [VoteCreateView] 를 [voteCreateProvider] 와 잇습니다.
///
/// - 만들면 만든 일정 id 를 돌려주며 화면을 닫습니다. 일정 목록 갱신은 이 화면을 연 쪽이 돌려받은 id 를 보고 합니다.
/// - 실패하면 서버 문구를 하단 안내(SnackBar)로 보여주고, 입력값은 그대로 두어 다시 제출할 수 있습니다.
///
/// [meetingId] 는 투표를 만들 모임입니다.
class VoteCreatePage extends ConsumerWidget {
  const VoteCreatePage({super.key, required this.meetingId});

  final int meetingId;

  /// 제출 상태가 바뀌면: 성공이면 만든 일정 id 를 돌려주며 닫고, 실패하면 안내합니다.
  void _onStateChanged(
    BuildContext context,
    VoteCreateState? previous,
    VoteCreateState next,
  ) {
    if (previous?.status == next.status) return;
    if (next.status == VoteCreateStatus.success) {
      context.pop(next.createdScheduleId);
    } else if (next.status == VoteCreateStatus.failure) {
      showMoaSnackBar(context, message: next.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = voteCreateProvider(meetingId);
    ref.listen(
      provider,
      (previous, next) => _onStateChanged(context, previous, next),
    );
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);

    return VoteCreateView(
      form: state.form,
      submitting: state.submitting,
      onTitleChanged: viewModel.changeTitle,
      onDatesChanged: viewModel.changeDates,
      onTimeRangeChanged: viewModel.changeTimeRange,
      onDeadlineChanged: viewModel.changeDeadline,
      onSubmit: viewModel.submit,
    );
  }
}
