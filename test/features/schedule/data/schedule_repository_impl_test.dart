import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/features/schedule/data/datasources/schedule_remote_data_source_impl.dart';
import 'package:moamoa/features/schedule/data/repositories/schedule_repository_impl.dart';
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

/// 명세 2장 응답 예시의 공통 응답으로 [data] 를 감쌉니다.
String _ok(String data) =>
    '{"success": true, "error": null, '
    '"timestamp": "2026-10-07T10:00:00+09:00", "data": $data}';

const _scheduleJson = '''
  {"scheduleId": 20, "title": "10월 정기 러닝", "description": "반포 한강공원 집합",
   "startAt": "2026-10-11T07:00:00+09:00", "endAt": "2026-10-11T09:00:00+09:00",
   "location": "반포 한강공원", "status": "SCHEDULED"}
''';

void main() {
  late _StubAdapter adapter;
  late ScheduleRepositoryImpl repository;

  void respond(int statusCode, String body) {
    adapter = _StubAdapter(statusCode, body);
    final dio = Dio()..httpClientAdapter = adapter;
    repository = ScheduleRepositoryImpl(
      scheduleRemoteDataSource: ScheduleRemoteDataSourceImpl(dio: dio),
    );
  }

  Map<String, Object?> sentBody() =>
      adapter.request!.data as Map<String, Object?>;

  group(ScheduleRepositoryImpl, () {
    group('2-1 일정 생성', () {
      test('POST 로 보내고, 일시는 UTC ISO 문자열, 비어 있는 선택 항목은 본문에서 뺀다', () async {
        respond(
          201,
          _ok(
            '{"scheduleId": 20, "title": "10월 정기 러닝", '
            '"startAt": "2026-10-11T07:00:00+09:00"}',
          ),
        );

        final created = await repository.createSchedule(
          ScheduleCreateRequest(
            meetingId: 1,
            title: '10월 정기 러닝',
            startAt: DateTime.utc(2026, 10, 10, 22),
            description: '  ',
          ),
        );

        expect(adapter.request!.method, 'POST');
        expect(adapter.request!.path, '/v1/meetings/1/schedules');
        expect(sentBody(), {
          'title': '10월 정기 러닝',
          'startAt': '2026-10-10T22:00:00.000Z',
        });
        expect(created.id, 20);
        expect(
          created.startAt.isAtSameMomentAs(DateTime.utc(2026, 10, 10, 22)),
          isTrue,
        );
      });

      test('선택 항목이 있으면 모두 보낸다', () async {
        respond(
          201,
          _ok(
            '{"scheduleId": 20, "title": "러닝", '
            '"startAt": "2026-10-11T07:00:00+09:00"}',
          ),
        );

        await repository.createSchedule(
          ScheduleCreateRequest(
            meetingId: 1,
            title: '러닝',
            description: '반포 한강공원 집합',
            startAt: DateTime.utc(2026, 10, 10, 22),
            endAt: DateTime.utc(2026, 10, 11),
            location: '반포 한강공원',
          ),
        );

        expect(sentBody(), {
          'title': '러닝',
          'description': '반포 한강공원 집합',
          'startAt': '2026-10-10T22:00:00.000Z',
          'endAt': '2026-10-11T00:00:00.000Z',
          'location': '반포 한강공원',
        });
      });

      test('화면이 고른 기기 시간대 일시도 UTC(Z) 문자열로 바꿔 보낸다', () async {
        respond(
          201,
          _ok(
            '{"scheduleId": 20, "title": "러닝", '
            '"startAt": "2026-10-11T07:00:00+09:00"}',
          ),
        );
        // 폼은 기기 시간대의 DateTime 을 넘깁니다. 시간대 없이 보내면 서버가 시각을 알 수 없습니다.
        final localStartAt = DateTime(2026, 10, 11, 7);

        await repository.createSchedule(
          ScheduleCreateRequest(
            meetingId: 1,
            title: '러닝',
            startAt: localStartAt,
          ),
        );

        final sent = sentBody()['startAt'] as String;
        expect(sent, endsWith('Z'));
        expect(DateTime.parse(sent).isAtSameMomentAs(localStartAt), isTrue);
      });
    });

    test('2-2 목록은 from·to 를 yyyy-MM-dd 로 보내고 schedules 를 일정으로 바꾼다', () async {
      respond(
        200,
        _ok('''
          {"schedules": [
            {"scheduleId": 20, "title": "10월 정기 러닝",
             "startAt": "2026-10-11T07:00:00+09:00", "endAt": null,
             "location": null, "status": "VOTING"}
          ]}
        '''),
      );

      final schedules = await repository.getSchedules(
        ScheduleListRequest(
          meetingId: 1,
          startDate: DateTime(2026, 10),
          endDate: DateTime(2026, 10, 31),
        ),
      );

      expect(adapter.request!.method, 'GET');
      expect(adapter.request!.path, '/v1/meetings/1/schedules');
      expect(adapter.request!.queryParameters, {
        'from': '2026-10-01',
        'to': '2026-10-31',
      });
      expect(schedules.single.id, 20);
      expect(schedules.single.status, ScheduleStatus.voting);
      // 목록 응답에는 description 이 없고, 장소가 null 이면 빈 값입니다.
      expect(schedules.single.description, '');
      expect(schedules.single.location, '');
      expect(schedules.single.endAt, isNull);
    });

    test('2-3 상세는 일정 하나를 GET 으로 불러온다', () async {
      respond(200, _ok(_scheduleJson));

      final schedule = await repository.getSchedule(
        const ScheduleDetailRequest(meetingId: 1, scheduleId: 20),
      );

      expect(adapter.request!.method, 'GET');
      expect(adapter.request!.path, '/v1/meetings/1/schedules/20');
      expect(schedule.title, '10월 정기 러닝');
      expect(schedule.description, '반포 한강공원 집합');
      expect(schedule.status, ScheduleStatus.scheduled);
    });

    group('2-4 일정 수정', () {
      test('바꾼 필드만 PATCH 로 보낸다', () async {
        respond(200, _ok(_scheduleJson));

        await repository.updateSchedule(
          ScheduleUpdateRequest(
            meetingId: 1,
            scheduleId: 20,
            startAt: DateTime.utc(2026, 10, 10, 23),
            endAt: DateTime.utc(2026, 10, 11, 1),
          ),
        );

        expect(adapter.request!.method, 'PATCH');
        expect(adapter.request!.path, '/v1/meetings/1/schedules/20');
        expect(sentBody(), {
          'startAt': '2026-10-10T23:00:00.000Z',
          'endAt': '2026-10-11T01:00:00.000Z',
        });
      });

      test('지운 설명·장소·종료 일시는 null 로 보내 비운다', () async {
        respond(200, _ok(_scheduleJson));

        await repository.updateSchedule(
          const ScheduleUpdateRequest(
            meetingId: 1,
            scheduleId: 20,
            description: '',
            location: ' ',
            clearEndAt: true,
          ),
        );

        expect(sentBody(), {
          'description': null,
          'endAt': null,
          'location': null,
        });
        expect(sentBody().containsKey('title'), isFalse);
        expect(sentBody().containsKey('startAt'), isFalse);
      });
    });

    test('2-5 삭제는 DELETE 로 보낸다', () async {
      respond(200, _ok('{"scheduleId": 20}'));

      await repository.deleteSchedule(
        const ScheduleDeleteRequest(meetingId: 1, scheduleId: 20),
      );

      expect(adapter.request!.method, 'DELETE');
      expect(adapter.request!.path, '/v1/meetings/1/schedules/20');
    });

    group('실패', () {
      test('서버 오류는 code·message 를 ApiException 으로 전달한다', () async {
        respond(400, '''
          {"success": false, "data": null, "timestamp": "2026-10-07T10:00:00+09:00",
           "error": {"code": "VALIDATION_ERROR", "message": "시작 일시는 현재 시각 이후여야 합니다."}}
        ''');

        await expectLater(
          repository.createSchedule(
            ScheduleCreateRequest(
              meetingId: 1,
              title: '러닝',
              startAt: DateTime.utc(2020),
            ),
          ),
          throwsA(
            const ApiException(
              code: ApiErrorCode.validation,
              message: '시작 일시는 현재 시각 이후여야 합니다.',
            ),
          ),
        );
      });

      test(
        '목록 응답에 schedules 가 없으면 unknown 코드의 ApiException 예외가 발생한다',
        () async {
          respond(200, _ok('{}'));

          await expectLater(
            repository.getSchedules(
              ScheduleListRequest(
                meetingId: 1,
                startDate: DateTime(2026, 10),
                endDate: DateTime(2026, 10, 31),
              ),
            ),
            throwsA(const ApiException(code: ApiErrorCode.unknown)),
          );
        },
      );

      test('알 수 없는 일정 상태가 오면 unknown 코드의 ApiException 예외가 발생한다', () async {
        respond(
          200,
          _ok(_scheduleJson.replaceFirst('"SCHEDULED"', '"POSTPONED"')),
        );

        await expectLater(
          repository.getSchedule(
            const ScheduleDetailRequest(meetingId: 1, scheduleId: 20),
          ),
          throwsA(const ApiException(code: ApiErrorCode.unknown)),
        );
      });
    });
  });
}
