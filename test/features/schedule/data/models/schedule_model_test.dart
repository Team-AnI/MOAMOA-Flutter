import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/data/models/schedule_model.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';

void main() {
  group(ScheduleModel, () {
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

    const statuses = {
      'SCHEDULED': ScheduleStatus.scheduled,
      'VOTING': ScheduleStatus.voting,
      'CONFIRMED': ScheduleStatus.confirmed,
      'CANCELED': ScheduleStatus.canceled,
    };

    for (final MapEntry(key: value, value: status) in statuses.entries) {
      test('상태가 $value 이면 Entity 상태는 ${status.name} 이 된다', () {
        final entity = ScheduleModel.fromJson({
          'scheduleId': 23,
          'title': '정모',
          'startAt': '2026-10-11T07:00:00+09:00',
          'status': value,
        }).toEntity();

        expect(entity.status, status);
      });
    }

    test('상태가 없으면 직접 만든 일정(SCHEDULED)으로 본다', () {
      final entity = ScheduleModel.fromJson(const {
        'scheduleId': 24,
        'title': '정모',
        'startAt': '2026-10-11T07:00:00+09:00',
      }).toEntity();

      expect(entity.status, ScheduleStatus.scheduled);
    });

    test('모르는 상태 값이면 FormatException 예외가 발생한다', () {
      final model = ScheduleModel.fromJson(const {
        'scheduleId': 25,
        'title': '정모',
        'startAt': '2026-10-11T07:00:00+09:00',
        'status': 'DRAFT',
      });

      expect(model.toEntity, throwsFormatException);
    });
  });
}
