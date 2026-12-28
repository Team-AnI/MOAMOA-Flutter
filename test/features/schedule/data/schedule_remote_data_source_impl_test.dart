import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';
import 'package:moamoa/features/schedule/data/datasources/schedule_remote_data_source_impl.dart';
import 'package:moamoa/features/schedule/data/models/create_schedule_request.dart';
import 'package:moamoa/features/schedule/data/models/delete_schedule_request.dart';
import 'package:moamoa/features/schedule/data/models/fetch_schedule_request.dart';
import 'package:moamoa/features/schedule/data/models/fetch_schedule_responses_request.dart';
import 'package:moamoa/features/schedule/data/models/fetch_schedules_request.dart';
import 'package:moamoa/features/schedule/data/models/schedule_respondent_model.dart';
import 'package:moamoa/features/schedule/data/models/schedule_response_summary_model.dart';
import 'package:moamoa/features/schedule/data/models/submit_my_response_request.dart';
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
      dio: Dio()
        ..httpClientAdapter = adapter
        ..interceptors.add(const ApiResponseInterceptor()),
    );
  }

  group('2-1 일정 생성', () {
    test('모임 일정 경로로 POST 하고, 만든 일정 id 를 돌려준다', () async {
      respond(201, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "title": "10월 정기 러닝",
                  "startAt": "2026-10-11T07:00:00+09:00"}}
      ''');

      final scheduleId = await dataSource.createSchedule(
        CreateScheduleRequest(
          meetingId: 1,
          title: '10월 정기 러닝',
          description: '반포 한강공원 집합',
          startAt: DateTime.utc(2026, 10, 10, 22),
          endAt: DateTime.utc(2026, 10, 11),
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
      expect(scheduleId, 20);
    });

    test('선택 항목(설명·종료 일시·장소·준비물·참석 응답 마감)이 없으면 본문에서 뺀다', () async {
      respond(201, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "title": "정모",
                  "startAt": "2026-10-11T07:00:00+09:00"}}
      ''');

      await dataSource.createSchedule(
        CreateScheduleRequest(
          meetingId: 1,
          title: '정모',
          startAt: DateTime.utc(2026, 10, 10, 22),
        ),
      );

      expect(adapter.request!.data, {
        'title': '정모',
        'startAt': '2026-10-10T22:00:00.000Z',
      });
    });

    test('준비물과 참석 응답 마감이 있으면 본문에 담고, 마감은 UTC 로 보낸다', () async {
      respond(201, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "title": "10월 정기 러닝",
                  "startAt": "2026-10-11T07:00:00+09:00"}}
      ''');

      await dataSource.createSchedule(
        CreateScheduleRequest(
          meetingId: 1,
          title: '10월 정기 러닝',
          startAt: DateTime.utc(2026, 10, 10, 22),
          preparation: '러닝화, 물',
          responseDeadlineAt: DateTime.utc(2026, 10, 10, 14, 59),
        ),
      );

      expect(adapter.request!.data, {
        'title': '10월 정기 러닝',
        'startAt': '2026-10-10T22:00:00.000Z',
        'preparation': '러닝화, 물',
        'responseDeadlineAt': '2026-10-10T14:59:00.000Z',
      });
    });

    test('기기 시간대로 고른 시작·종료 일시와 참석 응답 마감은 UTC 로 바꿔 보낸다', () async {
      respond(201, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "title": "정모",
                  "startAt": "2026-10-11T07:00:00+09:00"}}
      ''');
      final startAt = DateTime(2026, 10, 11, 7);
      final endAt = DateTime(2026, 10, 11, 9);
      final responseDeadlineAt = DateTime(2026, 10, 10, 23, 59);

      await dataSource.createSchedule(
        CreateScheduleRequest(
          meetingId: 1,
          title: '정모',
          startAt: startAt,
          endAt: endAt,
          responseDeadlineAt: responseDeadlineAt,
        ),
      );

      final body = adapter.request!.data as Map<String, dynamic>;
      expect(body['startAt'], startAt.toUtc().toIso8601String());
      expect(body['endAt'], endAt.toUtc().toIso8601String());
      expect(
        body['responseDeadlineAt'],
        responseDeadlineAt.toUtc().toIso8601String(),
      );
    });

    test('응답에 data 가 없으면 DioException 을 던진다', () async {
      respond(201, '{"success": true, "error": null, "data": null}');

      await expectLater(
        dataSource.createSchedule(
          CreateScheduleRequest(
            meetingId: 1,
            title: '정모',
            startAt: DateTime.utc(2026, 10, 10, 22),
          ),
        ),
        throwsA(isA<DioException>()),
      );
    });

    test('응답의 scheduleId 가 정수가 아니면 DioException 을 던진다', () async {
      respond(201, '{"success": true, "error": null, "data": {"title": "정모"}}');

      await expectLater(
        dataSource.createSchedule(
          CreateScheduleRequest(
            meetingId: 1,
            title: '정모',
            startAt: DateTime.utc(2026, 10, 10, 22),
          ),
        ),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('2-2 일정 목록 조회', () {
    final listRequest = FetchSchedulesRequest(
      meetingId: 1,
      from: DateTime(2026, 10, 1),
      to: DateTime(2026, 10, 31, 23, 59),
    );

    test('기간을 yyyy-MM-dd 로 붙여 GET 하고, 일정마다 상태까지 읽는다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"schedules": [
           {"scheduleId": 20, "title": "10월 정기 러닝",
            "startAt": "2026-10-11T07:00:00+09:00",
            "endAt": "2026-10-11T09:00:00+09:00",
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
      expect(schedules.map((schedule) => schedule.id), [20, 21]);
      expect(schedules.map((schedule) => schedule.status), [
        'SCHEDULED',
        'VOTING',
      ]);
      expect(
        schedules.first.startAt,
        DateTime.parse('2026-10-11T07:00:00+09:00'),
      );
      expect(schedules.first.location, '반포 한강공원');
    });

    test('일정이 없으면 빈 목록을 돌려준다', () async {
      respond(
        200,
        '{"success": true, "error": null, "data": {"schedules": []}}',
      );

      expect(await dataSource.fetchSchedules(listRequest), isEmpty);
    });

    test('응답 data 에 schedules 목록이 없으면 DioException 을 던진다', () async {
      respond(200, '{"success": true, "error": null, "data": null}');

      await expectLater(
        dataSource.fetchSchedules(listRequest),
        throwsA(isA<DioException>()),
      );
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
                  "location": "반포 한강공원", "status": "SCHEDULED"}}
      ''');

      final schedule = await dataSource.fetchSchedule(detailRequest);

      expect(adapter.request!.method, 'GET');
      expect(adapter.request!.path, '/v1/meetings/1/schedules/20');
      expect(schedule.id, 20);
      expect(schedule.title, '10월 정기 러닝');
      expect(schedule.description, '반포 한강공원 집합');
      expect(schedule.startAt, DateTime.parse('2026-10-11T07:00:00+09:00'));
      expect(schedule.endAt, DateTime.parse('2026-10-11T09:00:00+09:00'));
      expect(schedule.location, '반포 한강공원');
    });

    test('응답에 data 가 없으면 DioException 을 던진다', () async {
      respond(200, '{"success": true, "error": null, "data": null}');

      await expectLater(
        dataSource.fetchSchedule(detailRequest),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('2-5 일정 삭제', () {
    test('일정 경로로 DELETE 한다', () async {
      respond(
        200,
        '{"success": true, "error": null, "data": {"scheduleId": 20}}',
      );

      await dataSource.deleteSchedule(
        const DeleteScheduleRequest(meetingId: 1, scheduleId: 20),
      );

      expect(adapter.request!.method, 'DELETE');
      expect(adapter.request!.path, '/v1/meetings/1/schedules/20');
    });
  });

  group('2-4 일정 수정', () {
    const updatedSchedule = '''
      {"success": true, "error": null,
       "data": {"scheduleId": 20, "title": "11월 정기 러닝",
                "startAt": "2026-11-08T07:00:00+09:00", "endAt": null,
                "location": "반포 한강공원", "status": "SCHEDULED"}}
    ''';

    test('값을 넣은 필드를 본문에 담아 일정 경로로 PATCH 하고, 일시는 UTC 로 보낸다', () async {
      respond(200, updatedSchedule);

      await dataSource.updateSchedule(
        UpdateScheduleRequest(
          meetingId: 1,
          scheduleId: 20,
          title: '11월 정기 러닝',
          description: '반포 한강공원 집합',
          startAt: DateTime.parse('2026-11-08T07:00:00+09:00'),
          endAt: DateTime.parse('2026-11-08T09:00:00+09:00'),
          location: '반포 한강공원',
        ),
      );

      expect(adapter.request!.method, 'PATCH');
      expect(adapter.request!.path, '/v1/meetings/1/schedules/20');
      expect(adapter.request!.data, {
        'title': '11월 정기 러닝',
        'description': '반포 한강공원 집합',
        'startAt': '2026-11-07T22:00:00.000Z',
        'endAt': '2026-11-08T00:00:00.000Z',
        'location': '반포 한강공원',
      });
    });

    test('제목만 넣으면 나머지 필드는 본문에서 뺀다', () async {
      respond(200, updatedSchedule);

      await dataSource.updateSchedule(
        const UpdateScheduleRequest(
          meetingId: 1,
          scheduleId: 20,
          title: '11월 정기 러닝',
        ),
      );

      expect(adapter.request!.data, {'title': '11월 정기 러닝'});
    });

    test('설명·장소를 빈 문자열로, 종료 일시를 비우기로 넣으면 본문에 null 로 보낸다', () async {
      respond(200, updatedSchedule);

      await dataSource.updateSchedule(
        const UpdateScheduleRequest(
          meetingId: 1,
          scheduleId: 20,
          description: '',
          location: '',
          clearEndAt: true,
        ),
      );

      expect(adapter.request!.data, {
        'description': null,
        'endAt': null,
        'location': null,
      });
    });

    test('준비물과 기기 시간대로 고른 참석 응답 마감을 넣으면 본문에 담고, 마감은 UTC 로 보낸다', () async {
      respond(200, updatedSchedule);
      final responseDeadlineAt = DateTime(2026, 10, 10, 23, 59);

      await dataSource.updateSchedule(
        UpdateScheduleRequest(
          meetingId: 1,
          scheduleId: 20,
          preparation: '러닝화, 물',
          responseDeadlineAt: responseDeadlineAt,
        ),
      );

      expect(adapter.request!.data, {
        'preparation': '러닝화, 물',
        'responseDeadlineAt': responseDeadlineAt.toUtc().toIso8601String(),
      });
    });

    test('준비물을 빈 문자열로, 참석 응답 마감을 비우기로 넣으면 본문에 null 로 보낸다', () async {
      respond(200, updatedSchedule);

      await dataSource.updateSchedule(
        const UpdateScheduleRequest(
          meetingId: 1,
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

    test(
      '참석 응답 마감을 비우면서 responseDeadlineAt 을 함께 넣으면 AssertionError 가 발생한다',
      () {
        expect(
          () => UpdateScheduleRequest(
            meetingId: 1,
            scheduleId: 20,
            responseDeadlineAt: DateTime.utc(2026, 10, 10, 14, 59),
            clearResponseDeadlineAt: true,
          ),
          throwsA(isA<AssertionError>()),
        );
      },
    );

    test('종료 일시를 비우면서 endAt 을 함께 넣으면 AssertionError 가 발생한다', () {
      expect(
        () => UpdateScheduleRequest(
          meetingId: 1,
          scheduleId: 20,
          endAt: DateTime.utc(2026, 11, 8),
          clearEndAt: true,
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('2-7 참석 현황 조회', () {
    const request = FetchScheduleResponsesRequest(meetingId: 1, scheduleId: 20);

    test('참석 현황 경로를 GET 하고, 요약·응답별 구성원·내 응답·응답 마감을 돌려준다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20,
                  "responseDeadlineAt": "2026-10-10T23:59:00+09:00",
                  "myStatus": "ATTENDING",
                  "summary": {"attendingCount": 1, "notAttendingCount": 1,
                              "undecidedCount": 0, "noResponseCount": 1,
                              "totalCount": 3},
                  "attendingMembers": [{"memberId": 3, "userName": "김모아",
                    "profileColor": "BLUE",
                    "respondedAt": "2026-10-08T12:00:00+09:00"}],
                  "notAttendingMembers": [{"memberId": 5, "userName": "이모아",
                    "profileColor": "GRAY",
                    "respondedAt": "2026-10-08T13:00:00+09:00"}],
                  "undecidedMembers": [],
                  "noResponseMembers": [{"memberId": 7, "userName": "박모아",
                    "profileColor": "LIGHT_BLUE"}]}}
      ''');

      final responses = await dataSource.fetchScheduleResponses(request);

      expect(adapter.request!.method, 'GET');
      expect(adapter.request!.path, '/v1/meetings/1/schedules/20/responses');
      expect(responses.responseDeadlineAt, DateTime.utc(2026, 10, 10, 14, 59));
      expect(responses.myStatus, 'ATTENDING');
      expect(
        responses.summary,
        const ScheduleResponseSummaryModel(
          attendingCount: 1,
          notAttendingCount: 1,
          undecidedCount: 0,
          noResponseCount: 1,
          totalCount: 3,
        ),
      );
      expect(responses.attendingMembers.single.memberId, 3);
      expect(
        responses.attendingMembers.single.respondedAt,
        DateTime.utc(2026, 10, 8, 3),
      );
      expect(responses.notAttendingMembers.single.memberId, 5);
      expect(responses.undecidedMembers, isEmpty);
      expect(
        responses.noResponseMembers.single,
        const ScheduleRespondentModel(
          memberId: 7,
          userName: '박모아',
          profileColor: 'LIGHT_BLUE',
        ),
      );
    });

    test('응답하지 않았고 마감이 없는 투표 중 일정이면 내 응답과 응답 마감이 null 이다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "responseDeadlineAt": null, "myStatus": null,
                  "summary": {"attendingCount": 0, "notAttendingCount": 0,
                              "undecidedCount": 0, "noResponseCount": 1,
                              "totalCount": 1},
                  "attendingMembers": [], "notAttendingMembers": [],
                  "undecidedMembers": [],
                  "noResponseMembers": [{"memberId": 7, "userName": "박모아",
                    "profileColor": "LIGHT_BLUE"}]}}
      ''');

      final responses = await dataSource.fetchScheduleResponses(request);

      expect(responses.responseDeadlineAt, isNull);
      expect(responses.myStatus, isNull);
    });

    test('응답에 data 가 없으면 DioException 이 발생한다', () async {
      respond(200, '{"success": true, "error": null, "data": null}');

      await expectLater(
        dataSource.fetchScheduleResponses(request),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('2-6 내 참석 응답', () {
    for (final value in const ['ATTENDING', 'NOT_ATTENDING', 'UNDECIDED']) {
      test('$value 를 넣으면 본문 status 에 그대로 담아 내 응답 경로로 PUT 한다', () async {
        respond(200, '''
          {"success": true, "error": null,
           "data": {"scheduleId": 20, "status": "$value",
                    "respondedAt": "2026-10-08T12:00:00+09:00"}}
        ''');

        await dataSource.submitMyResponse(
          SubmitMyResponseRequest(meetingId: 1, scheduleId: 20, status: value),
        );

        expect(adapter.request!.method, 'PUT');
        expect(
          adapter.request!.path,
          '/v1/meetings/1/schedules/20/responses/me',
        );
        expect(adapter.request!.data, {'status': value});
      });
    }

    test('응답 마감이 지나 422 실패 응답이면 DioException 이 발생한다', () async {
      respond(422, '''
        {"success": false, "data": null,
         "error": {"code": "UNPROCESSABLE_ENTITY", "message": "응답 마감이 지났습니다."}}
      ''');

      await expectLater(
        dataSource.submitMyResponse(
          const SubmitMyResponseRequest(
            meetingId: 1,
            scheduleId: 20,
            status: 'ATTENDING',
          ),
        ),
        throwsA(isA<DioException>()),
      );
    });
  });
}
