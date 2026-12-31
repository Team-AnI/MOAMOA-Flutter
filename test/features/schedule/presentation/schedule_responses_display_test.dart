import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_respondent.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';
import 'package:moamoa/features/schedule/presentation/schedule_responder.dart';
import 'package:moamoa/features/schedule/presentation/schedule_responses_display.dart';

import '../fakes/fake_schedule_response_repository.dart';

void main() {
  final startAt = DateTime(DateTime.now().year + 1, 10, 10, 19);
  final schedule = Schedule(id: 20, title: '정모', startAt: startAt);
  const empty = FakeScheduleResponseRepository.emptyScheduleResponses;

  group('ScheduleResponsesDisplayX', () {
    test('참석자를 이름·프로필 색만 담은 프로필로 바꾼다', () {
      final responses = empty.copyWith(
        attendingMembers: const [
          ScheduleRespondent(
            memberId: 3,
            userName: '김모아',
            profileColor: ProfileColor.blue,
          ),
        ],
      );

      expect(responses.attendees, const [
        ScheduleResponder(userName: '김모아', profileColor: ProfileColor.blue),
      ]);
    });

    test('응답 전에는 참석할게요, 응답한 뒤에는 응답 바꾸기와 내 응답을 버튼에 보여준다', () {
      expect(empty.respondButtonLabel, '참석할게요');
      expect(
        empty
            .copyWith(myStatus: ScheduleResponseStatus.notAttending)
            .respondButtonLabel,
        '응답 바꾸기 · 불참',
      );
    });

    test('응답 마감을 정하지 않았으면 일정 시작 일시까지 응답할 수 있다', () {
      final deadline = startAt.subtract(const Duration(days: 1));

      expect(empty.deadlineFor(schedule), startAt);
      expect(
        empty.copyWith(responseDeadlineAt: deadline).deadlineFor(schedule),
        deadline,
      );
    });

    test('마감 전이면 응답할 수 있고, 마감이 지났거나 취소된 일정이면 이유를 돌려준다', () {
      final now = startAt.subtract(const Duration(hours: 1));

      expect(empty.blockedReasonFor(schedule, now: now), isNull);
      expect(empty.blockedReasonFor(schedule, now: startAt), '응답 마감이 지났어요');
      expect(
        empty.blockedReasonFor(
          schedule.copyWith(status: ScheduleStatus.canceled),
          now: now,
        ),
        '취소된 일정이라 응답할 수 없어요',
      );
    });

    test('시각을 주지 않으면 지금 시각으로 보아 이미 지난 마감이면 이유를 돌려준다', () {
      final passed = empty.copyWith(
        responseDeadlineAt: DateTime.now().subtract(const Duration(minutes: 1)),
      );

      expect(passed.blockedReasonFor(schedule), '응답 마감이 지났어요');
      expect(empty.blockedReasonFor(schedule), isNull);
    });
  });

  group('ScheduleResponseVisibilityX', () {
    test('투표 중인 일정만 참석 응답 영역을 보여주지 않고 취소된 일정은 보여준다', () {
      expect(schedule.showsResponses, isTrue);
      expect(
        schedule.copyWith(status: ScheduleStatus.voting).showsResponses,
        isFalse,
      );
      expect(
        schedule.copyWith(status: ScheduleStatus.canceled).showsResponses,
        isTrue,
      );
    });
  });
}
