import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_respondent.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_summary.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses_request.dart';
import 'package:moamoa/features/schedule/domain/usecases/get_schedule_responses.dart';

import '../../fakes/fake_schedule_response_repository.dart';

void main() {
  final deadline = DateTime(DateTime.now().year + 1, 10, 10, 23, 59);
  final responses = ScheduleResponses(
    responseDeadlineAt: deadline,
    myStatus: ScheduleResponseStatus.attending,
    summary: const ScheduleResponseSummary(
      attendingCount: 1,
      notAttendingCount: 0,
      undecidedCount: 0,
      noResponseCount: 1,
      totalCount: 2,
    ),
    attendingMembers: [
      ScheduleRespondent(
        memberId: 3,
        userName: '김모아',
        profileColor: ProfileColor.lightBlue,
        respondedAt: deadline.subtract(const Duration(days: 1)),
      ),
    ],
    notAttendingMembers: const [],
    undecidedMembers: const [],
    noResponseMembers: const [
      ScheduleRespondent(memberId: 9, profileColor: ProfileColor.blue),
    ],
  );

  late FakeScheduleResponseRepository repository;
  late GetScheduleResponses getScheduleResponses;

  setUp(() {
    repository = FakeScheduleResponseRepository(responses: responses);
    getScheduleResponses = GetScheduleResponsesImpl(
      scheduleResponseRepository: repository,
    );
  });

  group('GetScheduleResponses', () {
    test('모임과 일정을 요청 객체로 만들어 조회하고 저장소가 준 참석 현황을 돌려준다', () async {
      final result = await getScheduleResponses(
        const GetScheduleResponsesParams(meetingId: 1, scheduleId: 20),
      );

      expect(
        repository.listCalls.single,
        const ScheduleResponsesRequest(meetingId: 1, scheduleId: 20),
      );
      expect(result, responses);
    });

    test('저장소가 실패하면 예외가 발생한다', () async {
      repository.error = Exception('network');

      expect(
        () => getScheduleResponses(
          const GetScheduleResponsesParams(meetingId: 1, scheduleId: 20),
        ),
        throwsException,
      );
    });
  });
}
