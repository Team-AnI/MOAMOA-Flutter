import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';
import 'package:moamoa/features/schedule/data/datasources/schedule_remote_data_source_impl.dart';
import 'package:moamoa/features/schedule/data/repositories/schedule_response_repository_impl.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_submit_request.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses_request.dart';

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
  late ScheduleResponseRepositoryImpl repository;

  void respond(int statusCode, String body) {
    adapter = _StubAdapter(statusCode, body);
    repository = ScheduleResponseRepositoryImpl(
      scheduleRemoteDataSource: ScheduleRemoteDataSourceImpl(
        dio: Dio()
          ..httpClientAdapter = adapter
          ..interceptors.add(const ApiResponseInterceptor()),
      ),
    );
  }

  String responsesBody({String myStatus = '"ATTENDING"'}) =>
      '''
    {"success": true, "error": null,
     "data": {"scheduleId": 20, "responseDeadlineAt": "2026-10-10T23:59:00+09:00",
              "myStatus": $myStatus,
              "summary": {"attendingCount": 1, "notAttendingCount": 0, "undecidedCount": 0,
                          "noResponseCount": 1, "totalCount": 2},
              "attendingMembers": [
                {"memberId": 3, "userName": "김모아", "profileColor": "BLUE",
                 "respondedAt": "2026-10-08T12:00:00+09:00"}],
              "notAttendingMembers": [], "undecidedMembers": [],
              "noResponseMembers": [{"memberId": 9, "userName": null, "profileColor": null}]}}
  ''';

  const request = ScheduleResponsesRequest(meetingId: 1, scheduleId: 20);

  group(ScheduleResponseRepositoryImpl, () {
    test('참석 현황 응답을 내 응답·인원·구성원이 담긴 Entity 로 바꾼다', () async {
      respond(200, responsesBody());

      final responses = await repository.getScheduleResponses(request);

      expect(adapter.request!.method, 'GET');
      expect(adapter.request!.path, '/v1/meetings/1/schedules/20/responses');
      expect(responses.myStatus, ScheduleResponseStatus.attending);
      expect(responses.summary.totalCount, 2);
      expect(
        responses.responseDeadlineAt!.isAtSameMomentAs(
          DateTime.utc(2026, 10, 10, 14, 59),
        ),
        isTrue,
      );
      expect(responses.attendingMembers.single.profileColor, ProfileColor.blue);
      expect(responses.attendingMembers.single.respondedAt, isNotNull);
      expect(
        responses.noResponseMembers.single.profileColor,
        ProfileColor.lightBlue,
      );
    });

    test('응답하지 않았으면 내 응답이 null 이 된다', () async {
      respond(200, responsesBody(myStatus: 'null'));

      final responses = await repository.getScheduleResponses(request);

      expect(responses.myStatus, isNull);
    });

    test('모르는 내 응답 값이 오면 UnexpectedFailure 예외가 발생한다', () async {
      respond(200, responsesBody(myStatus: '"LATE"'));

      await expectLater(
        repository.getScheduleResponses(request),
        throwsA(isA<UnexpectedFailure>()),
      );
    });

    for (final (status, server) in [
      (ScheduleResponseStatus.attending, 'ATTENDING'),
      (ScheduleResponseStatus.notAttending, 'NOT_ATTENDING'),
      (ScheduleResponseStatus.undecided, 'UNDECIDED'),
    ]) {
      test('${status.name} 응답을 보내면 본문 status 가 $server 가 된다', () async {
        respond(
          200,
          '{"success": true, "error": null, "data": {"scheduleId": 20, "status": "$server"}}',
        );

        await repository.submitMyResponse(
          ScheduleResponseSubmitRequest(
            meetingId: 1,
            scheduleId: 20,
            status: status,
          ),
        );

        expect(adapter.request!.method, 'PUT');
        expect(
          adapter.request!.path,
          '/v1/meetings/1/schedules/20/responses/me',
        );
        expect(adapter.request!.data, {'status': server});
      });
    }

    test(
      '응답 마감이 지나 422 로 거절되면 서버 문구를 담은 UnprocessableFailure 예외가 발생한다',
      () async {
        respond(422, '''
        {"success": false, "data": null,
         "error": {"code": "UNPROCESSABLE_ENTITY", "message": "응답 마감이 지났습니다."}}
      ''');

        await expectLater(
          repository.submitMyResponse(
            const ScheduleResponseSubmitRequest(
              meetingId: 1,
              scheduleId: 20,
              status: ScheduleResponseStatus.attending,
            ),
          ),
          throwsA(
            isA<UnprocessableFailure>().having(
              (e) => e.message,
              'message',
              '응답 마감이 지났습니다.',
            ),
          ),
        );
      },
    );
  });
}
