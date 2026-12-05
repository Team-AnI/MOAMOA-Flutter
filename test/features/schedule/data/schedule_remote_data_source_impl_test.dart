import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/data/datasources/schedule_remote_data_source_impl.dart';
import 'package:moamoa/features/schedule/data/models/create_schedule_request.dart';
import 'package:moamoa/features/schedule/data/models/delete_schedule_request.dart';
import 'package:moamoa/features/schedule/data/models/fetch_schedule_request.dart';
import 'package:moamoa/features/schedule/data/models/fetch_schedules_request.dart';
import 'package:moamoa/features/schedule/data/models/update_schedule_request.dart';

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

void main() {
  late _StubAdapter adapter;
  late ScheduleRemoteDataSourceImpl dataSource;

  void respond(int statusCode, String body) {
    adapter = _StubAdapter(statusCode, body);
    dataSource = ScheduleRemoteDataSourceImpl(
      dio: Dio()..httpClientAdapter = adapter,
    );
  }

  group('2-1 일정 생성', () {
    test('모임 일정 경로로 POST 하고, 응답의 id·이름·시작 일시를 돌려준다', () async {
      respond(201, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "title": "10월 정기 러닝",
                  "startAt": "2026-10-11T07:00:00+09:00"}}
      ''');

      final created = await dataSource.createSchedule(
        const CreateScheduleRequest(
          meetingId: 1,
          title: '10월 정기 러닝',
          description: '반포 한강공원 집합',
          startAt: '2026-10-10T22:00:00.000Z',
          endAt: '2026-10-11T00:00:00.000Z',
          location: '반포 한강공원',
        ),
      );

      expect(adapter.request!.method, 'POST');
      expect(adapter.request!.path, '/v1/meetings/1/schedules');
      expect(adapter.request!.data, {
        'title': '10월 정기 러닝',
        'description': '반포 한강공원 집합',
        'startAt': '2026-10-10T22:00:00.000Z',
        'endAt': '2026-10-11T00:00:00.000Z',
        'location': '반포 한강공원',
      });
      expect(created.id, 20);
      expect(created.title, '10월 정기 러닝');
      expect(
        created.startAt.isAtSameMomentAs(DateTime.utc(2026, 10, 10, 22)),
        isTrue,
      );
    });

    test('선택 항목(설명·종료 일시·장소)이 없으면 본문에서 뺀다', () async {
      respond(201, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "title": "정모",
                  "startAt": "2026-10-11T07:00:00+09:00"}}
      ''');

      await dataSource.createSchedule(
        const CreateScheduleRequest(
          meetingId: 1,
          title: '정모',
          startAt: '2026-10-10T22:00:00.000Z',
        ),
      );

      expect(adapter.request!.data, {
        'title': '정모',
        'startAt': '2026-10-10T22:00:00.000Z',
      });
    });

    test('응답에 data 가 없으면 DioException 을 던진다', () async {
      respond(201, '{"success": true, "error": null, "data": null}');

      await expectLater(
        dataSource.createSchedule(
          const CreateScheduleRequest(
            meetingId: 1,
            title: '정모',
            startAt: '2026-10-10T22:00:00.000Z',
          ),
        ),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('2-2 일정 목록 조회', () {
    const listRequest = FetchSchedulesRequest(
      meetingId: 1,
      from: '2026-10-01',
      to: '2026-10-31',
    );

    test('기간(from·to)을 붙여 GET 하고, 일정마다 상태까지 읽는다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"schedules": [
           {"scheduleId": 20, "title": "10월 정기 러닝",
            "startAt": "2026-10-11T07:00:00+09:00", "endAt": null,
            "location": "반포 한강공원", "status": "SCHEDULED"},
           {"scheduleId": 21, "title": "10월 정기 모임",
            "startAt": "2026-10-24T19:00:00+09:00", "endAt": null,
            "location": "", "status": "VOTING"}
         ]}}
      ''');

      final schedules = await dataSource.fetchSchedules(listRequest);

      expect(adapter.request!.method, 'GET');
      expect(adapter.request!.path, '/v1/meetings/1/schedules');
      expect(adapter.request!.queryParameters, {
        'from': '2026-10-01',
        'to': '2026-10-31',
      });
      expect(schedules.map((s) => s.id), [20, 21]);
      expect(schedules.map((s) => s.status), ['SCHEDULED', 'VOTING']);
      expect(schedules.first.description, '');
      expect(schedules.first.location, '반포 한강공원');
    });

    test('응답에 status 가 없으면 바로 만든 일정(SCHEDULED)으로 읽는다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"schedules": [
           {"scheduleId": 20, "title": "정모", "startAt": "2026-10-11T07:00:00+09:00"}
         ]}}
      ''');

      final schedules = await dataSource.fetchSchedules(listRequest);

      expect(schedules.single.status, 'SCHEDULED');
    });

    test('일정이 없으면 빈 목록을 돌려준다', () async {
      respond(
        200,
        '{"success": true, "error": null, "data": {"schedules": []}}',
      );

      expect(await dataSource.fetchSchedules(listRequest), isEmpty);
    });
  });

  group('2-3 일정 상세 조회', () {
    const detailRequest = FetchScheduleRequest(meetingId: 1, scheduleId: 20);

    test('일정 경로를 GET 하고, 설명까지 담긴 일정을 돌려준다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "title": "10월 정기 러닝",
                  "description": "반포 한강공원 집합",
                  "startAt": "2026-10-11T07:00:00+09:00",
                  "endAt": "2026-10-11T09:00:00+09:00",
                  "location": "반포 한강공원", "status": "CONFIRMED"}}
      ''');

      final schedule = await dataSource.fetchSchedule(detailRequest);

      expect(adapter.request!.method, 'GET');
      expect(adapter.request!.path, '/v1/meetings/1/schedules/20');
      expect(schedule.id, 20);
      expect(schedule.description, '반포 한강공원 집합');
      expect(
        schedule.endAt!.isAtSameMomentAs(DateTime.utc(2026, 10, 11)),
        isTrue,
      );
      expect(schedule.status, 'CONFIRMED');
    });

    test('응답에 data 가 없으면 DioException 을 던진다', () async {
      respond(200, '{"success": true, "error": null, "data": null}');

      await expectLater(
        dataSource.fetchSchedule(detailRequest),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('2-4 일정 수정', () {
    test('일정 경로로 받은 본문을 그대로 PATCH 한다 (null 은 값 비우기)', () async {
      respond(200, '{"success": true, "error": null, "data": null}');

      await dataSource.updateSchedule(
        const UpdateScheduleRequest(
          meetingId: 1,
          scheduleId: 20,
          body: {'title': '11월 정기 러닝', 'endAt': null},
        ),
      );

      expect(adapter.request!.method, 'PATCH');
      expect(adapter.request!.path, '/v1/meetings/1/schedules/20');
      expect(adapter.request!.data, {'title': '11월 정기 러닝', 'endAt': null});
    });
  });

  group('2-5 일정 삭제', () {
    test('일정 경로로 DELETE 한다', () async {
      respond(200, '{"success": true, "error": null, "data": null}');

      await dataSource.deleteSchedule(
        const DeleteScheduleRequest(meetingId: 1, scheduleId: 20),
      );

      expect(adapter.request!.method, 'DELETE');
      expect(adapter.request!.path, '/v1/meetings/1/schedules/20');
    });
  });
}
