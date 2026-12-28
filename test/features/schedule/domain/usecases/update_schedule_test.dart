import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_update_request.dart';
import 'package:moamoa/features/schedule/domain/usecases/update_schedule.dart';

import '../../fakes/fake_schedule_repository.dart';

void main() {
  late FakeScheduleRepository repository;
  late UpdateSchedule updateSchedule;

  setUp(() {
    repository = FakeScheduleRepository();
    updateSchedule = UpdateScheduleImpl(scheduleRepository: repository);
  });

  group('UpdateSchedule', () {
    test('받은 필드를 요청 객체로 만들어 수정을 요청한다', () async {
      await updateSchedule(
        const UpdateScheduleParams(
          meetingId: 1,
          scheduleId: 20,
          title: '11월 정기 러닝',
          location: '잠실 공원',
        ),
      );

      expect(
        repository.updateCalls.single,
        const ScheduleUpdateRequest(
          meetingId: 1,
          scheduleId: 20,
          title: '11월 정기 러닝',
          location: '잠실 공원',
        ),
      );
    });

    test('종료 일시 비우기를 요청 객체에 그대로 넘기고, 주지 않으면 false 가 된다', () async {
      await updateSchedule(
        const UpdateScheduleParams(
          meetingId: 1,
          scheduleId: 20,
          clearEndAt: true,
        ),
      );
      await updateSchedule(
        const UpdateScheduleParams(meetingId: 1, scheduleId: 20, title: '정모'),
      );

      expect(repository.updateCalls.first.clearEndAt, isTrue);
      expect(repository.updateCalls.last.clearEndAt, isFalse);
    });

    test('준비물과 참석 응답 마감을 요청 객체에 그대로 넘긴다', () async {
      final deadline = DateTime(DateTime.now().year + 1, 10, 10, 23, 59);

      await updateSchedule(
        UpdateScheduleParams(
          meetingId: 1,
          scheduleId: 20,
          preparation: '',
          responseDeadlineAt: deadline,
        ),
      );

      expect(
        repository.updateCalls.single,
        ScheduleUpdateRequest(
          meetingId: 1,
          scheduleId: 20,
          preparation: '',
          responseDeadlineAt: deadline,
        ),
      );
    });

    test('참석 응답 마감 비우기를 요청 객체에 그대로 넘기고, 주지 않으면 false 가 된다', () async {
      await updateSchedule(
        const UpdateScheduleParams(
          meetingId: 1,
          scheduleId: 20,
          clearResponseDeadlineAt: true,
        ),
      );
      await updateSchedule(
        const UpdateScheduleParams(meetingId: 1, scheduleId: 20, title: '정모'),
      );

      expect(repository.updateCalls.first.clearResponseDeadlineAt, isTrue);
      expect(repository.updateCalls.last.clearResponseDeadlineAt, isFalse);
    });

    test('참석 응답 마감 비우기와 참석 응답 마감을 함께 넣으면 AssertionError 가 난다', () {
      expect(
        () => UpdateScheduleParams(
          meetingId: 1,
          scheduleId: 20,
          responseDeadlineAt: DateTime(DateTime.now().year + 1, 10, 10, 23, 59),
          clearResponseDeadlineAt: true,
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('종료 일시 비우기와 종료 일시를 함께 넣으면 AssertionError 가 난다', () {
      expect(
        () => UpdateScheduleParams(
          meetingId: 1,
          scheduleId: 20,
          endAt: DateTime(2030, 10, 20, 21),
          clearEndAt: true,
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
