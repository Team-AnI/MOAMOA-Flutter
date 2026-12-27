import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/data/models/schedule_model.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';

void main() {
  test('상세 응답의 ISO-8601(KST) 일시를 DateTime 으로 바꿔 Entity 로 변환한다', () {
    final entity = ScheduleModel.fromJson(const {
      'scheduleId': 20,
      'title': '10월 정기 러닝',
      'description': '반포 한강공원 집합',
      'startAt': '2026-10-11T07:00:00+09:00',
      'endAt': '2026-10-11T09:00:00+09:00',
      'location': '반포 한강공원',
    }).toEntity();

    expect(
      entity,
      Schedule(
        id: 20,
        title: '10월 정기 러닝',
        description: '반포 한강공원 집합',
        startAt: DateTime.utc(2026, 10, 10, 22),
        endAt: DateTime.utc(2026, 10, 11),
        location: '반포 한강공원',
      ),
    );
  });

  test('목록 응답처럼 description, endAt, location 이 없어도 변환할 수 있다', () {
    final entity = ScheduleModel.fromJson(const {
      'scheduleId': 21,
      'title': '정모',
      'startAt': '2026-10-11T07:00:00+09:00',
      'endAt': null,
    }).toEntity();

    expect(entity.description, '');
    expect(entity.endAt, isNull);
    expect(entity.location, '');
  });

  test('서버가 설명과 장소를 null 로 내려줘도 빈 문자열로 변환한다', () {
    final entity = ScheduleModel.fromJson(const {
      'scheduleId': 22,
      'title': '정모',
      'description': null,
      'startAt': '2026-10-11T07:00:00+09:00',
      'location': null,
    }).toEntity();

    expect(entity.description, '');
    expect(entity.location, '');
  });

  group('ScheduleModel 준비물·참석 응답 마감', () {
    test('상세 응답의 준비물과 참석 응답 마감을 읽는다', () {
      final model = ScheduleModel.fromJson(const {
        'scheduleId': 20,
        'title': '10월 정기 러닝',
        'startAt': '2026-10-11T07:00:00+09:00',
        'preparation': '러닝화, 물',
        'responseDeadlineAt': '2026-10-10T23:59:00+09:00',
      });

      expect(model.preparation, '러닝화, 물');
      expect(model.responseDeadlineAt, DateTime.utc(2026, 10, 10, 14, 59));
    });

    test('목록 응답처럼 준비물과 참석 응답 마감이 없으면 빈 문자열과 null 로 읽는다', () {
      final model = ScheduleModel.fromJson(const {
        'scheduleId': 21,
        'title': '정모',
        'startAt': '2026-10-11T07:00:00+09:00',
      });

      expect(model.preparation, '');
      expect(model.responseDeadlineAt, isNull);
    });

    test('서버가 준비물과 참석 응답 마감을 null 로 내려줘도 빈 문자열과 null 로 읽는다', () {
      final model = ScheduleModel.fromJson(const {
        'scheduleId': 22,
        'title': '정모',
        'startAt': '2026-10-11T07:00:00+09:00',
        'preparation': null,
        'responseDeadlineAt': null,
      });

      expect(model.preparation, '');
      expect(model.responseDeadlineAt, isNull);
    });
  });

  group('ScheduleModel 상태 변환', () {
    ScheduleStatus statusOf(Object? status) => ScheduleModel.fromJson({
      'scheduleId': 20,
      'title': '정모',
      'startAt': '2026-10-11T07:00:00+09:00',
      'status': ?status,
    }).toEntity().status;

    test('서버 상태 값(SCHEDULED·VOTING·CONFIRMED·CANCELED)을 같은 일정 상태로 바꾼다', () {
      expect(['SCHEDULED', 'VOTING', 'CONFIRMED', 'CANCELED'].map(statusOf), [
        ScheduleStatus.scheduled,
        ScheduleStatus.voting,
        ScheduleStatus.confirmed,
        ScheduleStatus.canceled,
      ]);
    });

    test('앱이 모르는 상태 값이면 알 수 없음(unknown)으로 바꾼다', () {
      expect(statusOf('POSTPONED'), ScheduleStatus.unknown);
    });

    test('응답에 status 가 없으면 직접 만든 일정(scheduled)으로 읽는다', () {
      expect(statusOf(null), ScheduleStatus.scheduled);
    });
  });
}
