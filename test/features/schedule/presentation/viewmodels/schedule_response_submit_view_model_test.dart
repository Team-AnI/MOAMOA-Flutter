import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_submit_request.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:moamoa/features/schedule/presentation/schedule_id.dart';
import 'package:moamoa/features/schedule/presentation/viewmodels/schedule_response_submit_status.dart';

import '../../fakes/fake_schedule_response_repository.dart';

/// 응답 보내기가 [completer] 가 끝날 때까지 끝나지 않는 저장소입니다.
class _SlowRepository extends FakeScheduleResponseRepository {
  _SlowRepository()
    : super(responses: FakeScheduleResponseRepository.emptyScheduleResponses);

  final completer = Completer<void>();

  @override
  Future<void> submitMyResponse(ScheduleResponseSubmitRequest request) async {
    await completer.future;
    return super.submitMyResponse(request);
  }
}

/// 응답 보내기만 응답 마감이 지났다고 거절하는 저장소입니다. 현황 조회는 그대로 됩니다.
class _RejectingRepository extends FakeScheduleResponseRepository {
  _RejectingRepository()
    : super(responses: FakeScheduleResponseRepository.emptyScheduleResponses);

  @override
  Future<void> submitMyResponse(ScheduleResponseSubmitRequest request) async {
    submitCalls.add(request);
    throw const AppFailure.unprocessable(message: '응답 마감이 지났습니다.');
  }
}

void main() {
  const id = ScheduleId(meetingId: 1, scheduleId: 20);
  late FakeScheduleResponseRepository repository;
  late ProviderContainer container;

  void start(FakeScheduleResponseRepository fake) {
    repository = fake;
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [scheduleResponseRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    // 상세 화면처럼 현황과 보내기 상태를 듣고 있게 합니다.
    container.listen(scheduleResponsesProvider(id), (_, _) {});
    container.listen(scheduleResponseSubmitProvider(id), (_, _) {});
  }

  group('ScheduleResponseSubmitViewModel', () {
    test('고른 답을 보내면 성공 상태가 되고 참석 현황을 다시 불러온다', () async {
      start(
        FakeScheduleResponseRepository(
          responses: FakeScheduleResponseRepository.emptyScheduleResponses,
        ),
      );
      await container.read(scheduleResponsesProvider(id).future);

      await container
          .read(scheduleResponseSubmitProvider(id).notifier)
          .submit(ScheduleResponseStatus.undecided);
      await container.read(scheduleResponsesProvider(id).future);

      expect(
        repository.submitCalls.single,
        const ScheduleResponseSubmitRequest(
          meetingId: 1,
          scheduleId: 20,
          status: ScheduleResponseStatus.undecided,
        ),
      );
      expect(
        container.read(scheduleResponseSubmitProvider(id)).status,
        ScheduleResponseSubmitStatus.success,
      );
      expect(repository.listCalls, hasLength(2));
    });

    test('응답 마감이 지나 거절되면 서버 문구로 실패 상태가 되고 참석 현황을 다시 불러온다', () async {
      start(_RejectingRepository());
      await container.read(scheduleResponsesProvider(id).future);

      await container
          .read(scheduleResponseSubmitProvider(id).notifier)
          .submit(ScheduleResponseStatus.attending);
      await container.read(scheduleResponsesProvider(id).future);

      final state = container.read(scheduleResponseSubmitProvider(id));
      expect(state.status, ScheduleResponseSubmitStatus.failure);
      expect(state.errorMessage, '응답 마감이 지났습니다.');
      expect(repository.listCalls, hasLength(2));
    });

    test('보내는 중에 다시 보내면 무시하고 한 번만 보낸다', () async {
      final slow = _SlowRepository();
      start(slow);

      final first = container
          .read(scheduleResponseSubmitProvider(id).notifier)
          .submit(ScheduleResponseStatus.attending);
      expect(
        container.read(scheduleResponseSubmitProvider(id)).status,
        ScheduleResponseSubmitStatus.submitting,
      );
      await container
          .read(scheduleResponseSubmitProvider(id).notifier)
          .submit(ScheduleResponseStatus.notAttending);
      slow.completer.complete();
      await first;

      expect(slow.submitCalls, hasLength(1));
    });
  });
}
