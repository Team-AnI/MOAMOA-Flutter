import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:moamoa/features/schedule/presentation/schedule_id.dart';

import '../../fakes/fake_schedule_repository.dart';

void main() {
  late ProviderContainer container;

  final run = Schedule(
    id: 20,
    title: '10월 정기 러닝',
    startAt: DateTime(2026, 10, 11, 7),
  );

  setUp(() {
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        scheduleRepositoryProvider.overrideWithValue(
          FakeScheduleRepository(schedules: [run]),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  group('ScheduleDetailViewModel', () {
    test('일정 상세를 불러온다', () async {
      final schedule = await container.read(
        scheduleDetailProvider(const ScheduleId(meetingId: 1, scheduleId: 20))
            .future,
      );

      expect(schedule, run);
    });

    test('없는 일정이면 오류 상태가 된다', () async {
      await expectLater(
        container.read(
          scheduleDetailProvider(
            const ScheduleId(meetingId: 1, scheduleId: 999),
          ).future,
        ),
        throwsStateError,
      );
    });

    test('조회가 실패한 뒤 화면을 닫았다 다시 열면 새로 요청해 일정을 보여준다', () async {
      final repository = FakeScheduleRepository(schedules: [run])
        ..error = Exception('network');
      container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [scheduleRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      final provider = scheduleDetailProvider(
        const ScheduleId(meetingId: 1, scheduleId: 20),
      );

      final opened = container.listen(provider, (_, _) {});
      await expectLater(container.read(provider.future), throwsException);
      opened.close(); // 화면을 닫음
      await container.pump();
      repository.error = null;
      final reopened = container.listen(provider, (_, _) {});
      addTearDown(reopened.close);

      expect(await container.read(provider.future), run);
      expect(repository.detailCallCount, 2);
    });
  });
}
