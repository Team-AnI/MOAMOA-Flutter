import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/features/vote/presentation/providers/vote_providers.dart';
import 'package:moamoa/features/vote/presentation/viewmodels/vote_create_state.dart';
import 'package:moamoa/features/vote/presentation/viewmodels/vote_create_status.dart';
import 'package:moamoa/features/vote/presentation/viewmodels/vote_create_view_model.dart';
import 'package:moamoa/features/vote/presentation/vote_create_form.dart';
import 'package:moamoa/features/vote/presentation/vote_slot_interval.dart';
import 'package:moamoa/features/vote/presentation/vote_time_range.dart';

import '../../fakes/fake_vote_repository.dart';

/// 투표 만들기가 [completer] 가 끝날 때까지 끝나지 않는 저장소입니다.
class _SlowVoteRepository extends FakeVoteRepository {
  final completer = Completer<void>();

  @override
  Future<int> createVote({
    required int meetingId,
    required String title,
    required DateTime voteDeadlineAt,
    required List<DateTime> meetingTimes,
  }) async {
    await completer.future;
    return super.createVote(
      meetingId: meetingId,
      title: title,
      voteDeadlineAt: voteDeadlineAt,
      meetingTimes: meetingTimes,
    );
  }
}

void main() {
  final nextYear = DateTime.now().year + 1;
  late FakeVoteRepository repository;
  late ProviderContainer container;

  ProviderContainer containerWith(FakeVoteRepository fake) {
    repository = fake;
    final created = ProviderContainer(
      overrides: [voteRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(created.dispose);
    // autoDispose 라 듣는 쪽이 없으면 상태가 사라집니다.
    created.listen(voteCreateProvider(1), (_, _) {});
    return created;
  }

  VoteCreateViewModel viewModel() =>
      container.read(voteCreateProvider(1).notifier);

  VoteCreateState state() => container.read(voteCreateProvider(1));

  void fill() {
    viewModel()
      ..changeTitle('10월 정기 모임')
      ..changeDates([DateTime(nextYear, 10, 13)])
      ..changeTimeRange(
        const VoteTimeRange(
          start: Duration(hours: 18),
          end: Duration(hours: 20),
          interval: VoteSlotInterval.oneHour,
        ),
      )
      ..changeDeadline(DateTime(nextYear, 10, 12, 23, 59));
  }

  setUp(() => container = containerWith(FakeVoteRepository()));

  group(VoteCreateViewModel, () {
    test('입력값을 바꾸면 폼에 반영되고 제출 상태는 처음 그대로이다', () {
      fill();

      expect(state().form.title, '10월 정기 모임');
      expect(state().form.dates, [DateTime(nextYear, 10, 13)]);
      expect(state().form.timeRange.interval, VoteSlotInterval.oneHour);
      expect(state().form.voteDeadlineAt, DateTime(nextYear, 10, 12, 23, 59));
      expect(state().form.deadlinePassed, isFalse);
      expect(state().status, VoteCreateStatus.initial);
    });

    test('지금 이전의 마감을 고르면 마감이 지났다고 표시된다', () {
      viewModel().changeDeadline(
        DateTime.now().subtract(const Duration(minutes: 1)),
      );

      expect(state().form.deadlinePassed, isTrue);
      expect(state().form.deadlineError, '투표 마감은 지금 이후로 골라 주세요');
    });

    test('빈 항목이 있는데 제출하면 오류 문구를 켜고 투표를 만들지 않는다', () async {
      await viewModel().submit();

      expect(state().form.showErrors, isTrue);
      expect(state().status, VoteCreateStatus.initial);
      expect(repository.createCalls, isEmpty);
    });

    test('모든 항목을 채워 제출하면 후보 날짜마다 후보 시각을 붙여 만들고 만든 일정 id 로 성공 상태가 된다', () async {
      fill();

      await viewModel().submit();

      expect(repository.createCalls.single, {
        'meetingId': 1,
        'title': '10월 정기 모임',
        'voteDeadlineAt': DateTime(nextYear, 10, 12, 23, 59),
        'meetingTimes': [
          DateTime(nextYear, 10, 13, 18),
          DateTime(nextYear, 10, 13, 19),
        ],
      });
      expect(state().status, VoteCreateStatus.success);
      expect(state().createdScheduleId, 21);
    });

    test('서버가 거절하면 서버 문구로 실패 상태가 되고 입력값은 그대로 남는다', () async {
      container = containerWith(
        FakeVoteRepository()
          ..error = const AppFailure.validation(message: '후보 시간은 마감 이후여야 합니다.'),
      );
      fill();

      await viewModel().submit();

      expect(state().status, VoteCreateStatus.failure);
      expect(state().errorMessage, '후보 시간은 마감 이후여야 합니다.');
      expect(state().form.title, '10월 정기 모임');
    });

    test('AppFailure 가 아닌 예외로 실패하면 공통 문구로 실패 상태가 된다', () async {
      container = containerWith(FakeVoteRepository()..error = StateError('x'));
      fill();

      await viewModel().submit();

      expect(state().status, VoteCreateStatus.failure);
      expect(state().errorMessage, AppFailureMessageX.commonMessage);
    });

    test('만드는 중에 다시 제출하면 무시하고 한 번만 만든다', () async {
      final slow = _SlowVoteRepository();
      container = containerWith(slow);
      fill();

      final first = viewModel().submit();
      expect(state().status, VoteCreateStatus.submitting);
      await viewModel().submit();
      slow.completer.complete();
      await first;

      expect(slow.createCalls, hasLength(1));
      expect(state().status, VoteCreateStatus.success);
    });
  });
}
