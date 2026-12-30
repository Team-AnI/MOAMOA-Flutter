import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';
import 'package:moamoa/features/schedule/data/datasources/schedule_remote_data_source_impl.dart';
import 'package:moamoa/features/schedule/data/repositories/schedule_repository_impl.dart';
import 'package:moamoa/features/schedule/domain/entities/created_schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_create_request.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_delete_request.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_detail_request.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_list_request.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_update_request.dart';

/// 서버 대신 정해 둔 응답을 돌려주고, 받은 요청을 기록하는 Dio 어댑터
class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.statusCode, this.body);

  final int statusCode;
  final String body;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// 응답을 받지 못한 경우(연결 실패)를 흉내 내는 Dio 어댑터
class _OfflineAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => throw DioException.connectionError(
    requestOptions: options,
    reason: 'offline',
  );

  @override
  void close({bool force = false}) {}
}

const _detailBody = '''
  {"success": true, "error": null,
   "data": {"scheduleId": 20, "title": "10월 정기 러닝", "description": "한강 5km",
            "startAt": "2026-10-11T07:00:00+09:00", "endAt": "2026-10-11T09:00:00+09:00",
            "location": "여의나루역", "status": "CONFIRMED"}}
''';

void main() {
  late _StubAdapter adapter;
  late ScheduleRepositoryImpl repository;

  void respond(int statusCode, String body) {
    adapter = _StubAdapter(statusCode, body);
    repository = ScheduleRepositoryImpl(
      scheduleRemoteDataSource: ScheduleRemoteDataSourceImpl(
        dio: Dio()
          ..httpClientAdapter = adapter
          ..interceptors.add(const ApiResponseInterceptor()),
      ),
    );
  }

  final startAt = DateTime.utc(2026, 10, 10, 22);

  group('ScheduleRepositoryImpl.createSchedule', () {
    test('설명·장소가 비어 있으면 본문에서 빼고, 만든 일정 id 와 보낸 제목·시작 일시를 돌려준다', () async {
      respond(201, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "title": "10월 정기 러닝",
                  "startAt": "2026-10-11T07:00:00+09:00"}}
      ''');

      final created = await repository.createSchedule(
        ScheduleCreateRequest(
          meetingId: 3,
          title: '10월 정기 러닝',
          startAt: startAt,
        ),
      );

      expect(
        created,
        CreatedSchedule(id: 20, title: '10월 정기 러닝', startAt: startAt),
      );
      expect(adapter.request!.method, 'POST');
      expect(adapter.request!.path, '/v1/meetings/3/schedules');
      expect(adapter.request!.data, {
        'title': '10월 정기 러닝',
        'startAt': '2026-10-10T22:00:00.000Z',
      });
    });

    test('설명·종료 일시·장소가 있으면 본문에 담아 보낸다', () async {
      respond(201, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 21, "title": "정모",
                  "startAt": "2026-10-11T07:00:00+09:00"}}
      ''');

      await repository.createSchedule(
        ScheduleCreateRequest(
          meetingId: 3,
          title: '정모',
          description: '한강 5km',
          startAt: startAt,
          endAt: startAt.add(const Duration(hours: 2)),
          location: '여의나루역',
        ),
      );

      expect(adapter.request!.data, {
        'title': '정모',
        'description': '한강 5km',
        'startAt': '2026-10-10T22:00:00.000Z',
        'endAt': '2026-10-11T00:00:00.000Z',
        'location': '여의나루역',
      });
    });
  });

  group('ScheduleRepositoryImpl.createSchedule 준비물·참석 응답 마감', () {
    test('준비물과 참석 응답 마감이 있으면 본문에 담고 마감은 UTC 문자열로 보낸다', () async {
      respond(201, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 22, "title": "정모",
                  "startAt": "2026-10-11T07:00:00+09:00"}}
      ''');

      await repository.createSchedule(
        ScheduleCreateRequest(
          meetingId: 3,
          title: '정모',
          startAt: startAt,
          preparation: '러닝화, 물',
          responseDeadlineAt: DateTime.utc(2026, 10, 10, 14, 59),
        ),
      );

      expect(adapter.request!.data, {
        'title': '정모',
        'startAt': '2026-10-10T22:00:00.000Z',
        'preparation': '러닝화, 물',
        'responseDeadlineAt': '2026-10-10T14:59:00.000Z',
      });
    });
  });

  group('ScheduleRepositoryImpl.getSchedules', () {
    test('기간을 yyyy-MM-dd 로 보내고, 받은 일정을 상태까지 Entity 로 바꾼다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"schedules": [
           {"scheduleId": 20, "title": "10월 정기 러닝",
            "startAt": "2026-10-11T07:00:00+09:00", "status": "VOTING"},
           {"scheduleId": 21, "title": "뒤풀이", "startAt": "2026-10-11T19:00:00+09:00",
            "endAt": "2026-10-11T21:00:00+09:00", "location": "망원", "status": "SCHEDULED"}
         ]}}
      ''');

      final schedules = await repository.getSchedules(
        ScheduleListRequest(
          meetingId: 3,
          startDate: DateTime(2026, 10),
          endDate: DateTime(2026, 10, 31),
        ),
      );

      expect(adapter.request!.path, '/v1/meetings/3/schedules');
      expect(adapter.request!.queryParameters, {
        'from': '2026-10-01',
        'to': '2026-10-31',
      });
      expect(schedules.map((s) => s.id), [20, 21]);
      expect(schedules.map((s) => s.status), [
        ScheduleStatus.voting,
        ScheduleStatus.scheduled,
      ]);
      expect(schedules[1].location, '망원');
      expect(
        schedules[1].endAt!.isAtSameMomentAs(DateTime.utc(2026, 10, 11, 12)),
        isTrue,
      );
    });
  });

  group('ScheduleRepositoryImpl.getSchedule', () {
    test('일정 경로로 조회하고 설명까지 담은 Entity 로 바꾼다', () async {
      respond(200, _detailBody);

      final schedule = await repository.getSchedule(
        const ScheduleDetailRequest(meetingId: 3, scheduleId: 20),
      );

      expect(adapter.request!.method, 'GET');
      expect(adapter.request!.path, '/v1/meetings/3/schedules/20');
      expect(schedule.id, 20);
      expect(schedule.description, '한강 5km');
      expect(schedule.location, '여의나루역');
      expect(schedule.status, ScheduleStatus.confirmed);
    });

    test('준비물이 빈 문자열이고 참석 응답 마감이 없으면 두 키를 본문에서 뺀다', () async {
      respond(201, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 23, "title": "정모",
                  "startAt": "2026-10-11T07:00:00+09:00"}}
      ''');

      await repository.createSchedule(
        ScheduleCreateRequest(
          meetingId: 3,
          title: '정모',
          startAt: startAt,
          preparation: '',
        ),
      );

      expect(adapter.request!.data, {
        'title': '정모',
        'startAt': '2026-10-10T22:00:00.000Z',
      });
    });
  });

  group('ScheduleRepositoryImpl.getSchedule 준비물·참석 응답 마감', () {
    test('상세 응답의 준비물과 참석 응답 마감을 Entity 에 담는다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "title": "10월 정기 러닝",
                  "startAt": "2026-10-11T07:00:00+09:00",
                  "preparation": "러닝화, 물",
                  "responseDeadlineAt": "2026-10-10T23:59:00+09:00",
                  "status": "SCHEDULED"}}
      ''');

      final schedule = await repository.getSchedule(
        const ScheduleDetailRequest(meetingId: 3, scheduleId: 20),
      );

      expect(schedule.preparation, '러닝화, 물');
      expect(
        schedule.responseDeadlineAt!.isAtSameMomentAs(
          DateTime.utc(2026, 10, 10, 14, 59),
        ),
        isTrue,
      );
    });

    test('준비물과 참석 응답 마감이 없으면 빈 문자열과 null 로 둔다', () async {
      respond(200, _detailBody);

      final schedule = await repository.getSchedule(
        const ScheduleDetailRequest(meetingId: 3, scheduleId: 20),
      );

      expect(schedule.preparation, '');
      expect(schedule.responseDeadlineAt, isNull);
    });
  });

  group('ScheduleRepositoryImpl.updateSchedule', () {
    test('바뀐 값만 보내고, 빈 설명·장소와 종료 일시 비우기는 null 로 보낸다', () async {
      respond(
        200,
        '{"success": true, "error": null, "data": {"scheduleId": 20}}',
      );

      await repository.updateSchedule(
        const ScheduleUpdateRequest(
          meetingId: 3,
          scheduleId: 20,
          description: '',
          location: '',
          clearEndAt: true,
        ),
      );

      expect(adapter.request!.method, 'PATCH');
      expect(adapter.request!.path, '/v1/meetings/3/schedules/20');
      expect(adapter.request!.data, {
        'description': null,
        'endAt': null,
        'location': null,
      });
    });

    test('값이 있는 필드는 그대로 보내고 일시는 UTC 문자열로 보낸다', () async {
      respond(
        200,
        '{"success": true, "error": null, "data": {"scheduleId": 20}}',
      );

      await repository.updateSchedule(
        ScheduleUpdateRequest(
          meetingId: 3,
          scheduleId: 20,
          title: '11월 정기 러닝',
          description: '한강 10km',
          startAt: startAt,
          endAt: startAt.add(const Duration(hours: 1)),
          location: '잠실',
        ),
      );

      expect(adapter.request!.data, {
        'title': '11월 정기 러닝',
        'description': '한강 10km',
        'startAt': '2026-10-10T22:00:00.000Z',
        'endAt': '2026-10-10T23:00:00.000Z',
        'location': '잠실',
      });
    });
  });

  group('ScheduleRepositoryImpl.updateSchedule 준비물·참석 응답 마감', () {
    test('빈 준비물과 참석 응답 마감 비우기는 null 로 보낸다', () async {
      respond(
        200,
        '{"success": true, "error": null, "data": {"scheduleId": 20}}',
      );

      await repository.updateSchedule(
        const ScheduleUpdateRequest(
          meetingId: 3,
          scheduleId: 20,
          preparation: '',
          clearResponseDeadlineAt: true,
        ),
      );

      expect(adapter.request!.data, {
        'preparation': null,
        'responseDeadlineAt': null,
      });
    });

    test('준비물과 참석 응답 마감 값이 있으면 그대로 보내고 마감은 UTC 문자열로 보낸다', () async {
      respond(
        200,
        '{"success": true, "error": null, "data": {"scheduleId": 20}}',
      );

      await repository.updateSchedule(
        ScheduleUpdateRequest(
          meetingId: 3,
          scheduleId: 20,
          preparation: '우비',
          responseDeadlineAt: DateTime.utc(2026, 10, 10, 14, 59),
        ),
      );

      expect(adapter.request!.data, {
        'preparation': '우비',
        'responseDeadlineAt': '2026-10-10T14:59:00.000Z',
      });
    });
  });

  group('ScheduleRepositoryImpl.deleteSchedule', () {
    test('일정 경로로 DELETE 를 보낸다', () async {
      respond(
        200,
        '{"success": true, "error": null, "data": {"scheduleId": 20}}',
      );

      await repository.deleteSchedule(
        const ScheduleDeleteRequest(meetingId: 3, scheduleId: 20),
      );

      expect(adapter.request!.method, 'DELETE');
      expect(adapter.request!.path, '/v1/meetings/3/schedules/20');
    });
  });

  group('ScheduleRepositoryImpl 실패 변환', () {
    const detail = ScheduleDetailRequest(meetingId: 3, scheduleId: 20);

    test('404 실패 응답이면 서버 문구를 담은 NotFoundFailure 를 던진다', () async {
      respond(404, '''
        {"success": false, "data": null,
         "error": {"code": "NOT_FOUND", "message": "일정을 찾을 수 없습니다."}}
      ''');

      await expectLater(
        repository.getSchedule(detail),
        throwsA(const NotFoundFailure(message: '일정을 찾을 수 없습니다.')),
      );
    });

    test('입력 검증 실패 응답이면 항목별 이유를 담은 ValidationFailure 를 던진다', () async {
      respond(400, '''
        {"success": false, "data": null,
         "error": {"code": "VALIDATION_ERROR", "message": "입력값을 확인해 주세요.",
                   "details": [{"field": "startAt", "reason": "현재 이후여야 합니다."}]}}
      ''');

      await expectLater(
        repository.createSchedule(
          ScheduleCreateRequest(meetingId: 3, title: '정모', startAt: startAt),
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.reasonFor('startAt'),
            'startAt 이유',
            '현재 이후여야 합니다.',
          ),
        ),
      );
    });

    test('응답을 받지 못하면 UnexpectedFailure 를 던진다', () async {
      repository = ScheduleRepositoryImpl(
        scheduleRemoteDataSource: ScheduleRemoteDataSourceImpl(
          dio: Dio()..httpClientAdapter = _OfflineAdapter(),
        ),
      );

      await expectLater(
        repository.getSchedule(detail),
        throwsA(isA<UnexpectedFailure>()),
      );
    });

    test('응답 data 에 일정 목록이 없으면 UnexpectedFailure 를 던진다', () async {
      respond(200, '{"success": true, "error": null, "data": {}}');

      await expectLater(
        repository.getSchedules(
          ScheduleListRequest(
            meetingId: 3,
            startDate: DateTime(2026, 10),
            endDate: DateTime(2026, 10, 31),
          ),
        ),
        throwsA(isA<UnexpectedFailure>()),
      );
    });

    test('응답 일정에 필수 필드가 없으면 UnexpectedFailure 를 던진다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "startAt": "2026-10-11T07:00:00+09:00"}}
      ''');

      await expectLater(
        repository.getSchedule(detail),
        throwsA(isA<UnexpectedFailure>()),
      );
    });

    test('응답 일시 형식이 다르면 UnexpectedFailure 를 던진다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "title": "정모", "startAt": "10월 11일"}}
      ''');

      await expectLater(
        repository.getSchedule(detail),
        throwsA(isA<UnexpectedFailure>()),
      );
    });
  });
}
