import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_list_request.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';

import '../../fakes/fake_schedule_repository.dart';

void main() {
  late FakeScheduleRepository repository;
  late ProviderContainer container;

  final run = Schedule(
    id: 20,
    title: '10월 정기 러닝',
    startAt: DateTime(2026, 10, 11, 7),
  );
  final args = ScheduleListRequest(
    meetingId: 1,
    startDate: DateTime(2026, 10),
    endDate: DateTime(2026, 10, 31),
  );

  setUp(() {
    repository = FakeScheduleRepository(schedules: [run]);
    container = ProviderContainer(
      // 테스트에서는 실패한 Provider 의 자동 재시도를 꺼서 오류 상태를 바로 확인한다.
      retry: (_, _) => null,
      overrides: [scheduleRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  group('ScheduleListViewModel', () {
    test('일정 목록을 불러온다', () async {
      final schedules = await container.read(scheduleListProvider(args).future);

      expect(schedules, [run]);
    });

    test('refresh 하면 최신 목록으로 갱신된다', () async {
      // autoDispose 라 화면처럼 구독해 두어야 읽기 사이에 정리되지 않고 refresh 경로를 탑니다.
      final opened = container.listen(scheduleListProvider(args), (_, _) {});
      addTearDown(opened.close);
      await container.read(scheduleListProvider(args).future);
      final added = Schedule(
        id: 21,
        title: '정모',
        startAt: DateTime(2026, 10, 18, 14),
      );
      repository.schedules = [run, added];

      await container.read(scheduleListProvider(args).notifier).refresh();

      expect(container.read(scheduleListProvider(args)).value, [run, added]);
      expect(repository.listCallCount, 2); // 처음 1번 + refresh 1번
    });

    test('refresh 를 연속으로 호출해도 한 번만 조회한다', () async {
      final opened = container.listen(scheduleListProvider(args), (_, _) {});
      addTearDown(opened.close);
      await container.read(scheduleListProvider(args).future);
      final notifier = container.read(scheduleListProvider(args).notifier);
      final before = repository.listCallCount;

      await Future.wait([notifier.refresh(), notifier.refresh()]);

      expect(repository.listCallCount, before + 1);
    });

    test('불러오지 못하면 오류 상태가 된다', () async {
      repository.error = Exception('network');

      await expectLater(
        container.read(scheduleListProvider(args).future),
        throwsException,
      );
    });

    test('다시 불러오는 중에 목록 화면을 닫으면 끝난 뒤 상태를 쓰지 않고 오류 없이 끝난다', () async {
      final provider = scheduleListProvider(args);
      final opened = container.listen(provider, (_, _) {});
      await container.read(provider.future);
      repository.listCompleter = Completer<void>();

      final refreshing = container.read(provider.notifier).refresh();
      opened.close(); // 화면을 닫음
      await container.pump();
      repository.listCompleter!.complete();

      await expectLater(refreshing, completes);
      // 처음 불러오기 1번 + 다시 불러오기 1번. 다시 불러오기는 요청까지 하고 결과만 버립니다.
      expect(repository.listCallCount, 2);
    });

    test('조회가 실패한 뒤 목록 화면을 닫았다 다시 열면 새로 요청해 일정을 보여준다', () async {
      repository.error = Exception('network');
      final provider = scheduleListProvider(args);

      final opened = container.listen(provider, (_, _) {});
      await expectLater(container.read(provider.future), throwsException);
      opened.close(); // 화면을 닫음
      await container.pump();
      repository.error = null;
      final reopened = container.listen(provider, (_, _) {});
      addTearDown(reopened.close);

      expect(await container.read(provider.future), [run]);
      expect(repository.listCallCount, 2);
    });
  });
}
