import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:moamoa/features/schedule/presentation/schedule_id.dart';

import '../../fakes/fake_schedule_repository.dart';

void main() {
  late FakeScheduleRepository repository;
  late ProviderContainer container;

  final run = Schedule(
    id: 20,
    title: '10월 정기 러닝',
    startAt: DateTime(2026, 10, 11, 7),
  );

  setUp(() {
    repository = FakeScheduleRepository(schedules: [run]);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [scheduleRepositoryProvider.overrideWithValue(repository)],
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

    test('불러오는 중에 화면을 닫아도 오류 없이 끝나고, 다시 열면 결과를 새로 요청한다', () async {
      repository.detailCompleter = Completer<void>();
      final provider = scheduleDetailProvider(
        const ScheduleId(meetingId: 1, scheduleId: 20),
      );

      final opened = container.listen(provider, (_, _) {});
      final loading = container.read(provider.future);
      opened.close(); // 화면을 닫음
      await container.pump();
      // 정리된 뒤 이 future 가 값으로 끝날지 오류로 끝날지는 Riverpod 이 정하는 부분이라 결과는 보지 않습니다.
      // 오류로 끝나도 테스트가 처리되지 않은 오류로 실패하지 않게 무시합니다.
      loading.ignore();
      repository.detailCompleter!.complete();
      await container.pump();
      expect(repository.detailCallCount, 1);

      repository.detailCompleter = null;
      final reopened = container.listen(provider, (_, _) {});
      addTearDown(reopened.close);
      expect(await container.read(provider.future), run);
      expect(repository.detailCallCount, 2);
    });

    test('조회가 실패한 뒤 화면을 닫았다 다시 열면 새로 요청해 일정을 보여준다', () async {
      repository.error = Exception('network');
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
