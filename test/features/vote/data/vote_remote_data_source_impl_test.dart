import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';
import 'package:moamoa/features/vote/data/datasources/vote_remote_data_source_impl.dart';
import 'package:moamoa/features/vote/data/models/confirm_schedule_request.dart';
import 'package:moamoa/features/vote/data/models/create_vote_request.dart';
import 'package:moamoa/features/vote/data/models/fetch_vote_request.dart';
import 'package:moamoa/features/vote/data/models/fetch_vote_responses_request.dart';
import 'package:moamoa/features/vote/data/models/submit_my_vote_request.dart';
import 'package:moamoa/features/vote/data/models/vote_candidate_model.dart';
import 'package:moamoa/features/vote/data/models/vote_member_response_model.dart';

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
  late VoteRemoteDataSourceImpl dataSource;

  void respond(int statusCode, String body) {
    adapter = _StubAdapter(statusCode, body);
    dataSource = VoteRemoteDataSourceImpl(
      dio: Dio()
        ..httpClientAdapter = adapter
        ..interceptors.add(const ApiResponseInterceptor()),
    );
  }

  final request = CreateVoteRequest(
    meetingId: 1,
    title: '10월 정기 모임',
    voteDeadlineAt: DateTime.parse('2026-10-22T23:59:00+09:00'),
    meetingTimes: [DateTime.parse('2026-10-24T19:00:00+09:00')],
  );

  group('5-1 투표 만들기', () {
    test('모임 경로로 제목·마감·후보 시각을 POST 하고, 만든 일정 id 를 반환한다', () async {
      respond(201, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 21, "title": "10월 정기 모임",
                  "voteDeadlineAt": "2026-10-22T23:59:00+09:00",
                  "meetingTimes": ["2026-10-24T19:00:00+09:00"]}}
      ''');

      final scheduleId = await dataSource.createVote(request);

      expect(scheduleId, 21);
      expect(adapter.request!.method, 'POST');
      expect(adapter.request!.path, '/v1/meetings/1/schedule-votes');
      expect(adapter.request!.data, {
        'title': '10월 정기 모임',
        'voteDeadlineAt': '2026-10-22T14:59:00.000Z',
        'meetingTimes': ['2026-10-24T10:00:00.000Z'],
      });
    });

    test('기기 시간대로 고른 일시는 UTC 로 바꿔 보낸다', () async {
      respond(
        201,
        '{"success": true, "error": null, "data": {"scheduleId": 21}}',
      );
      final deadline = DateTime(2026, 10, 22, 23, 59);
      final meetingTime = DateTime(2026, 10, 24, 19);

      await dataSource.createVote(
        request.copyWith(voteDeadlineAt: deadline, meetingTimes: [meetingTime]),
      );

      final body = adapter.request!.data as Map<String, dynamic>;
      expect(body['voteDeadlineAt'], deadline.toUtc().toIso8601String());
      expect(body['meetingTimes'], [meetingTime.toUtc().toIso8601String()]);
    });

    test('응답에 data 가 없으면 DioException 이 발생한다', () async {
      respond(201, '{"success": true, "error": null, "data": null}');

      await expectLater(
        dataSource.createVote(request),
        throwsA(isA<DioException>()),
      );
    });

    test('응답의 scheduleId 가 정수가 아니면 DioException 이 발생한다', () async {
      respond(201, '{"success": true, "error": null, "data": {}}');

      await expectLater(
        dataSource.createVote(request),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('5-2 투표 조회', () {
    const fetchRequest = FetchVoteRequest(meetingId: 1, scheduleId: 21);

    test('투표 후보 경로를 GET 하고, 상태·마감·후보 목록을 모델로 돌려준다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 21, "title": "10월 정기 모임", "status": "VOTING",
                  "voteDeadlineAt": "2026-10-22T23:59:00+09:00", "votingOpen": true,
                  "memberCount": 8, "respondedCount": 5, "myResponded": true,
                  "candidates": [
                    {"meetingTime": "2026-10-24T19:00:00+09:00", "availableCount": 3, "selectedByMe": true},
                    {"meetingTime": "2026-10-25T14:00:00+09:00", "availableCount": 5, "selectedByMe": false}
                  ]}}
      ''');

      final vote = await dataSource.fetchVote(fetchRequest);

      expect(adapter.request!.method, 'GET');
      expect(adapter.request!.path, '/v1/meetings/1/schedules/21/candidates');
      expect(vote.scheduleId, 21);
      expect(vote.title, '10월 정기 모임');
      expect(vote.status, 'VOTING');
      expect(vote.voteDeadlineAt, DateTime.parse('2026-10-22T23:59:00+09:00'));
      expect(vote.votingOpen, isTrue);
      expect(vote.memberCount, 8);
      expect(vote.respondedCount, 5);
      expect(vote.myResponded, isTrue);
      expect(vote.candidates, [
        VoteCandidateModel(
          meetingTime: DateTime.parse('2026-10-24T19:00:00+09:00'),
          availableCount: 3,
          selectedByMe: true,
        ),
        VoteCandidateModel(
          meetingTime: DateTime.parse('2026-10-25T14:00:00+09:00'),
          availableCount: 5,
          selectedByMe: false,
        ),
      ]);
    });

    test('응답에 data 가 없으면 DioException 이 발생한다', () async {
      respond(200, '{"success": true, "error": null, "data": null}');

      await expectLater(
        dataSource.fetchVote(fetchRequest),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('5-3 내 투표 제출·수정', () {
    const submitted = '''
      {"success": true, "error": null,
       "data": {"scheduleId": 21, "meetingTimes": ["2026-10-24T19:00:00+09:00"],
                "submittedAt": "2026-10-20T10:00:00+09:00"}}
    ''';

    test('내 투표 경로로 고른 후보 시각을 UTC 로 바꿔 PUT 한다', () async {
      respond(200, submitted);

      await dataSource.submitMyVote(
        SubmitMyVoteRequest(
          meetingId: 1,
          scheduleId: 21,
          meetingTimes: [DateTime.parse('2026-10-24T19:00:00+09:00')],
        ),
      );

      expect(adapter.request!.method, 'PUT');
      expect(adapter.request!.path, '/v1/meetings/1/schedules/21/votes/me');
      expect(adapter.request!.data, {
        'meetingTimes': ['2026-10-24T10:00:00.000Z'],
      });
    });

    test('기기 시간대로 고른 후보 시각도 UTC 로 바꿔 보낸다', () async {
      respond(200, submitted);
      final meetingTime = DateTime(2026, 10, 24, 19);

      await dataSource.submitMyVote(
        SubmitMyVoteRequest(
          meetingId: 1,
          scheduleId: 21,
          meetingTimes: [meetingTime],
        ),
      );

      final body = adapter.request!.data as Map<String, dynamic>;
      expect(body['meetingTimes'], [meetingTime.toUtc().toIso8601String()]);
    });

    test('가능한 시간이 없으면 빈 목록을 보낸다', () async {
      respond(200, submitted);

      await dataSource.submitMyVote(
        const SubmitMyVoteRequest(
          meetingId: 1,
          scheduleId: 21,
          meetingTimes: [],
        ),
      );

      expect(adapter.request!.data, {'meetingTimes': <String>[]});
    });
  });

  group('5-4 투표 참여 현황', () {
    const responsesRequest = FetchVoteResponsesRequest(
      meetingId: 1,
      scheduleId: 21,
    );

    test('참여 현황 경로를 GET 하고, 구성원별 응답 여부를 모델로 돌려준다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"memberCount": 2, "respondedCount": 1,
                  "members": [
                    {"memberId": 3, "userName": "민지", "profileColor": "BLUE",
                     "responded": true, "submittedAt": "2026-10-20T10:00:00+09:00"},
                    {"memberId": 4, "userName": "현우", "profileColor": null,
                     "responded": false, "submittedAt": null}
                  ]}}
      ''');

      final responses = await dataSource.fetchVoteResponses(responsesRequest);

      expect(adapter.request!.method, 'GET');
      expect(
        adapter.request!.path,
        '/v1/meetings/1/schedules/21/vote-responses',
      );
      expect(responses.memberCount, 2);
      expect(responses.respondedCount, 1);
      expect(responses.members, [
        VoteMemberResponseModel(
          memberId: 3,
          userName: '민지',
          profileColor: 'BLUE',
          responded: true,
          submittedAt: DateTime.parse('2026-10-20T10:00:00+09:00'),
        ),
        const VoteMemberResponseModel(
          memberId: 4,
          userName: '현우',
          responded: false,
        ),
      ]);
    });

    test('배포 서버가 userName 대신 nickname 으로 보내도 이름을 읽는다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"memberCount": 1, "respondedCount": 0,
                  "members": [{"memberId": 3, "nickname": "민지", "responded": false}]}}
      ''');

      final responses = await dataSource.fetchVoteResponses(responsesRequest);

      expect(responses.members.single.userName, '민지');
    });

    test('응답에 data 가 없으면 DioException 이 발생한다', () async {
      respond(200, '{"success": true, "error": null, "data": null}');

      await expectLater(
        dataSource.fetchVoteResponses(responsesRequest),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('5-5 일정 확정', () {
    const confirmed = '''
      {"success": true, "error": null,
       "data": {"scheduleId": 21, "title": "10월 정기 모임",
                "startAt": "2026-10-25T14:00:00+09:00", "status": "CONFIRMED"}}
    ''';

    test('확정 경로로 고른 후보 시각을 UTC 로 바꿔 POST 한다', () async {
      respond(200, confirmed);

      await dataSource.confirmSchedule(
        ConfirmScheduleRequest(
          meetingId: 1,
          scheduleId: 21,
          meetingTime: DateTime.parse('2026-10-25T14:00:00+09:00'),
        ),
      );

      expect(adapter.request!.method, 'POST');
      expect(adapter.request!.path, '/v1/meetings/1/schedules/21/confirmation');
      expect(adapter.request!.data, {
        'meetingTime': '2026-10-25T05:00:00.000Z',
      });
    });

    test('기기 시간대로 고른 후보 시각도 UTC 로 바꿔 보낸다', () async {
      respond(200, confirmed);
      final meetingTime = DateTime(2026, 10, 25, 14);

      await dataSource.confirmSchedule(
        ConfirmScheduleRequest(
          meetingId: 1,
          scheduleId: 21,
          meetingTime: meetingTime,
        ),
      );

      final body = adapter.request!.data as Map<String, dynamic>;
      expect(body['meetingTime'], meetingTime.toUtc().toIso8601String());
    });
  });
}
