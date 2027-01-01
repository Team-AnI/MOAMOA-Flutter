import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/features/vote/domain/entities/vote_candidate.dart';
import 'package:moamoa/features/vote/domain/entities/vote_member_response.dart';
import 'package:moamoa/features/vote/domain/entities/vote_responses.dart';
import 'package:moamoa/features/vote/domain/entities/vote_status.dart';
import 'package:moamoa/features/vote/presentation/vote_display.dart';

import '../fakes/vote_fixtures.dart';

void main() {
  group('VoteDisplayX', () {
    test('후보를 날짜 열과 하루 중 시각 줄로 나눠 오름차순으로 돌려준다', () {
      final vote = sampleVote();

      expect(vote.candidateDates, [
        DateTime(voteYear, 10, 13),
        DateTime(voteYear, 10, 14),
      ]);
      expect(vote.candidateTimes, [
        const Duration(hours: 18),
        const Duration(hours: 19),
      ]);
      expect(
        vote.candidateAt(DateTime(voteYear, 10, 14), const Duration(hours: 19)),
        vote.candidates.last,
      );
    });

    test('그 날짜·시각에 후보가 없으면 칸 후보는 null 이 된다', () {
      final vote = sampleVote().copyWith(
        candidates: [sampleVote().candidates.first],
      );

      expect(
        vote.candidateAt(DateTime(voteYear, 10, 14), const Duration(hours: 19)),
        isNull,
      );
    });

    const heats = {0: 0, 1: 1, 2: 1, 3: 2, 4: 2, 5: 3, 6: 3, 7: 4, 8: 4};

    for (final MapEntry(key: count, value: heat) in heats.entries) {
      test('8명 중 $count명이 가능하면 $heat단계 색이 된다', () {
        final candidate = VoteCandidate(
          meetingTime: DateTime(voteYear, 10, 13, 18),
          availableCount: count,
          selectedByMe: false,
        );

        expect(sampleVote().heatOf(candidate), heat);
      });
    }

    test('확정 시트 후보는 가능 인원이 많은 순, 같으면 이른 시간 순이 된다', () {
      final vote = sampleVote().copyWith(
        candidates: [
          for (final (day, count) in [(14, 3), (13, 5), (12, 5)])
            VoteCandidate(
              meetingTime: DateTime(voteYear, 10, day, 19),
              availableCount: count,
              selectedByMe: false,
            ),
        ],
      );

      expect(
        [for (final c in vote.rankedCandidates) c.meetingTime.day],
        [12, 13, 14],
      );
    });

    test('서버에 저장된 내 선택은 내가 고른 후보 시간만 모은다', () {
      expect(sampleVote().mineTimes, {DateTime(voteYear, 10, 13, 19)});
    });

    test('투표 중이면 마감 뒤에도 확정할 수 있고, 확정·취소된 투표는 확정할 수 없다', () {
      expect(sampleVote().canConfirm, isTrue);
      expect(sampleVote(votingOpen: false).canConfirm, isTrue);
      expect(sampleVote(status: VoteStatus.confirmed).canConfirm, isFalse);
      expect(sampleVote(status: VoteStatus.canceled).canConfirm, isFalse);
    });

    test('확정할 수 있는 투표라도 일정 확정하기는 관리자만 볼 수 있다', () {
      expect(sampleVote().canConfirmFor(isAdmin: true), isTrue);
      expect(sampleVote().canConfirmFor(isAdmin: false), isFalse);
      expect(
        sampleVote(status: VoteStatus.confirmed).canConfirmFor(isAdmin: true),
        isFalse,
      );
    });
  });

  group('VoteDisplayX 상태별 표시', () {
    final open = sampleVote();
    final closed = sampleVote(votingOpen: false);
    final confirmed = sampleVote(
      status: VoteStatus.confirmed,
      votingOpen: false,
    );
    final canceled = sampleVote(status: VoteStatus.canceled, votingOpen: false);
    final mine = open.candidates.firstWhere((c) => c.selectedByMe);
    final others = open.candidates.firstWhere((c) => !c.selectedByMe);

    test('알약 문구는 마감 뒤에만 관리자에게 "확정 전" 을 덧붙인다', () {
      expect(open.statusLabelFor(isAdmin: true), '투표 중 · 9월 20일 마감');
      expect(closed.statusLabelFor(isAdmin: false), '투표 마감');
      expect(closed.statusLabelFor(isAdmin: true), '투표 마감 · 확정 전');
      expect(confirmed.statusLabelFor(isAdmin: true), '확정');
      expect(canceled.statusLabelFor(isAdmin: false), '취소된 투표');
    });

    test('투표 중·확정이면 파란 알약, 마감·취소이면 회색 알약으로 표시한다', () {
      for (final vote in [open, confirmed]) {
        expect(vote.statusPillBackground, MoaColors.accentTint);
        expect(vote.statusPillForeground, MoaColors.accentText);
      }
      for (final vote in [closed, canceled]) {
        expect(vote.statusPillBackground, MoaColors.fill);
        expect(vote.statusPillForeground, MoaColors.textSecondary);
      }
    });

    test('고른 후보 시간을 고른 순서와 관계없이 후보 순서대로 돌려주고 후보가 아닌 시간은 뺀다', () {
      final vote = sampleVote();
      final picked = {
        DateTime(voteYear, 10, 14, 19),
        DateTime(voteYear, 1, 1, 9), // 후보가 아님
        DateTime(voteYear, 10, 13, 18),
      };

      expect(vote.timesInOrder(picked), [
        DateTime(voteYear, 10, 13, 18),
        DateTime(voteYear, 10, 14, 19),
      ]);
      expect(vote.timesInOrder({}), isEmpty);
    });

    test('마감된 투표에서 구성원만 확정을 기다린다는 안내를 본다', () {
      expect(closed.waitingConfirmFor(isAdmin: false), isTrue);
      expect(closed.waitingConfirmFor(isAdmin: true), isFalse);
      expect(open.waitingConfirmFor(isAdmin: false), isFalse);
      expect(confirmed.waitingConfirmFor(isAdmin: false), isFalse);
    });

    test('제목 아래 안내 문구는 상태마다 다르고, 투표 중에는 가능한 시간을 누르라고 안내한다', () {
      expect(open.subtitleFor(isAdmin: false), '가능한 시간을 모두 눌러 주세요.');
      expect(closed.subtitleFor(isAdmin: false), '투표가 끝났어요.');
      expect(closed.subtitleFor(isAdmin: true), '투표가 끝났어요. 일정을 확정해 주세요.');
      expect(confirmed.subtitleFor(isAdmin: false), '투표로 정한 일정이에요.');
      expect(canceled.subtitleFor(isAdmin: true), '관리자가 투표를 취소했어요.');
    });

    test('마감 뒤 구성원은 내가 고른 칸만 진하게 보고, 관리자는 모두 진하게 본다', () {
      expect(closed.cellOpacityOf(mine, isAdmin: false), 1);
      expect(closed.cellOpacityOf(others, isAdmin: false), 0.6);
      expect(closed.cellOpacityOf(others, isAdmin: true), 1);
    });

    test('확정되면 모든 칸을 흐리게 하고, 취소되면 칸이 아니라 표 전체를 흐리게 한다', () {
      expect(confirmed.cellOpacityOf(mine, isAdmin: false), 0.4);
      expect(canceled.cellOpacityOf(mine, isAdmin: false), 1);
      expect(canceled.tableOpacity, 0.4);
      expect(open.tableOpacity, 1);
    });

    test('날짜가 3개를 넘거나 시각 줄이 6개를 넘으면 표를 넘겨 봐야 하고 안내 문구가 붙는다', () {
      VoteCandidate at(int day, int hour) => VoteCandidate(
        meetingTime: DateTime(voteYear, 10, day, hour),
        availableCount: 1,
        selectedByMe: false,
      );
      final fourDates = open.copyWith(
        candidates: [for (var d = 1; d <= 4; d++) at(d, 19)],
      );
      final sevenTimes = open.copyWith(
        candidates: [for (var h = 12; h < 19; h++) at(1, h)],
      );
      final threeByThree = open.copyWith(
        candidates: [
          for (var d = 1; d <= 3; d++)
            for (var h = 18; h <= 20; h++) at(d, h),
        ],
      );

      expect(fourDates.isTableScrollable, isTrue);
      expect(sevenTimes.isTableScrollable, isTrue);
      expect(threeByThree.isTableScrollable, isFalse);
      expect(
        fourDates.subtitleFor(isAdmin: false),
        '날짜는 옆으로, 시간은 위아래로 넘겨 보세요.',
      );
      expect(threeByThree.subtitleFor(isAdmin: false), '가능한 시간을 모두 눌러 주세요.');
    });
  });

  group('VoteDisplayX 응답 현황 숫자', () {
    test('응답 현황을 불러오지 못했으면 투표의 응답 수로 센다', () {
      final counts = sampleVote().responseCountsWith(null);

      expect(counts.label, '7/8명');
      expect(counts.responded, 7);
      expect(counts.unresponded, 1);
    });

    test('응답 현황을 불러왔으면 투표보다 늦게 받은 그 결과로 센다', () {
      final counts = sampleVote().responseCountsWith(
        const VoteResponses(memberCount: 9, respondedCount: 8, members: []),
      );

      expect(counts.label, '8/9명');
      expect(counts.responded, 8);
      expect(counts.unresponded, 1);
    });
  });

  group('VoteResponsesResultX', () {
    final loaded = sampleResponses();

    test('응답 현황을 받았으면 실패가 아니고 그 값을 쓴다', () {
      final result = AsyncValue.data(loaded);

      expect(result.failed, isFalse);
      expect(result.shown, loaded);
    });

    test('불러오는 중이거나 구성원이라 조회하지 않으면 쓸 값이 없고 실패도 아니다', () {
      const AsyncValue<VoteResponses> loading = AsyncValue.loading();
      const AsyncValue<VoteResponses>? none = null;

      expect(loading.failed, isFalse);
      expect(loading.shown, isNull);
      expect(none.failed, isFalse);
      expect(none.shown, isNull);
    });

    test('조회에 실패하면 실패이고 쓸 값이 없다', () {
      final failed = AsyncValue<VoteResponses>.error(
        Exception('network'),
        StackTrace.empty,
      );

      expect(failed.failed, isTrue);
      expect(failed.shown, isNull);
    });
  });

  group('VoteResponsesDisplayX', () {
    test('응답하지 않은 구성원 이름을 모아 보여주고, 이름이 없으면 기본 문구로 바꾼다', () {
      final responses = sampleResponses().copyWith(
        members: [
          ...sampleResponses().members,
          const VoteMemberResponse(
            memberId: 9,
            userName: '최민아',
            responded: false,
          ),
        ],
      );

      expect(responses.unrespondedNamesLabel, '미응답 이름 미설정, 최민아');
    });

    test('모두 응답했으면 미응답 이름 문구가 없다', () {
      const responses = VoteResponses(
        memberCount: 1,
        respondedCount: 1,
        members: [VoteMemberResponse(memberId: 1, responded: true)],
      );

      expect(responses.unrespondedNamesLabel, isNull);
    });
  });
}
