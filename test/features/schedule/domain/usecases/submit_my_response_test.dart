import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_submit_request.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_summary.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses.dart';
import 'package:moamoa/features/schedule/domain/usecases/submit_my_response.dart';

import '../../fakes/fake_schedule_response_repository.dart';

void main() {
  late FakeScheduleResponseRepository repository;
  late SubmitMyResponse submitMyResponse;

  setUp(() {
    repository = FakeScheduleResponseRepository(
      responses: const ScheduleResponses(
        summary: ScheduleResponseSummary(
          attendingCount: 0,
          notAttendingCount: 0,
          undecidedCount: 0,
          noResponseCount: 0,
          totalCount: 0,
        ),
        attendingMembers: [],
        notAttendingMembers: [],
        undecidedMembers: [],
        noResponseMembers: [],
      ),
    );
    submitMyResponse = SubmitMyResponseImpl(
      scheduleResponseRepository: repository,
    );
  });

  group('SubmitMyResponse', () {
    for (final status in ScheduleResponseStatus.values) {
      test('${status.name} 응답을 요청 객체로 만들어 저장을 요청한다', () async {
        await submitMyResponse(
          SubmitMyResponseParams(meetingId: 1, scheduleId: 20, status: status),
        );

        expect(
          repository.submitCalls.single,
          ScheduleResponseSubmitRequest(
            meetingId: 1,
            scheduleId: 20,
            status: status,
          ),
        );
      });
    }

    test('저장소가 실패하면 예외가 발생한다', () async {
      repository.error = Exception('deadline');

      expect(
        () => submitMyResponse(
          const SubmitMyResponseParams(
            meetingId: 1,
            scheduleId: 20,
            status: ScheduleResponseStatus.attending,
          ),
        ),
        throwsException,
      );
    });
  });
}
