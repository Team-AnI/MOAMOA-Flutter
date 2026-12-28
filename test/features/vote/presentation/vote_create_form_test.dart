import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/vote/presentation/vote_create_form.dart';
import 'package:moamoa/features/vote/presentation/vote_format.dart';
import 'package:moamoa/features/vote/presentation/vote_time_range.dart';

void main() {
  final filled = VoteCreateForm(
    title: '10월 정기 모임',
    dates: [DateTime(2026, 10, 13)],
    voteDeadlineAt: DateTime(2026, 10, 12, 23, 59),
  );

  group(VoteCreateForm, () {
    test('아무것도 채우지 않으면 빈 항목 3개를 안내하고 시작할 수 없다', () {
      const form = VoteCreateForm();

      expect(form.missingCount, 3);
      expect(form.missingHint, '3개 항목을 채우면 투표를 시작할 수 있어요');
      expect(form.canSubmit, isFalse);
    });

    test('모든 항목을 채우면 안내 문구가 사라지고 시작할 수 있다', () {
      expect(filled.missingCount, 0);
      expect(filled.missingHint, isNull);
      expect(filled.canSubmit, isTrue);
    });

    test('일정 이름이 공백뿐이면 빈 항목으로 센다', () {
      final form = filled.copyWith(title: '   ');

      expect(form.missingCount, 1);
      expect(form.canSubmit, isFalse);
    });

    test('마감이 지났으면 다 채워도 시작할 수 없고 마감 오류 문구를 보여준다', () {
      final form = filled.copyWith(deadlinePassed: true);

      expect(form.canSubmit, isFalse);
      expect(form.deadlineError, '투표 마감은 지금 이후로 골라 주세요');
    });

    test('후보 시간 범위가 잘못됐으면 다 채워도 시작할 수 없다', () {
      final form = filled.copyWith(
        timeRange: const VoteTimeRange(end: Duration(hours: 18)),
      );

      expect(form.canSubmit, isFalse);
    });

    test('시작 버튼을 누르기 전에는 빈 항목이 있어도 오류 문구를 보여주지 않는다', () {
      const form = VoteCreateForm();

      expect(form.titleError, isNull);
      expect(form.datesError, isNull);
      expect(form.deadlineError, isNull);
    });

    test('시작 버튼을 누른 뒤에는 빈 항목마다 오류 문구를 보여준다', () {
      const form = VoteCreateForm(showErrors: true);

      expect(form.titleError, '일정 이름을 입력해 주세요');
      expect(form.datesError, '후보 날짜를 하나 이상 골라 주세요');
      expect(form.deadlineError, '투표 마감을 골라 주세요');
    });

    test('후보 날짜마다 후보 시각을 붙여 날짜 순, 같은 날은 시각 순으로 후보 시간을 만든다', () {
      final form = VoteCreateForm(
        dates: [DateTime(2026, 10, 13), DateTime(2026, 10, 14)],
        timeRange: const VoteTimeRange(
          start: Duration(hours: 18),
          end: Duration(hours: 19),
        ),
      );

      expect(form.meetingTimes, [
        DateTime(2026, 10, 13, 18),
        DateTime(2026, 10, 13, 18, 30),
        DateTime(2026, 10, 14, 18),
        DateTime(2026, 10, 14, 18, 30),
      ]);
    });

    test('후보 날짜를 고르지 않으면 날짜 문구가 없고 고르면 날짜를 점으로 이어 보여준다', () {
      final first = DateTime(2026, 10, 13);
      final second = DateTime(2026, 10, 14);

      expect(const VoteCreateForm().datesLabel, isNull);
      expect(
        VoteCreateForm(dates: [first, second]).datesLabel,
        '${first.shortDateLabel} · ${second.shortDateLabel}',
      );
    });
  });
}
