import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';
import 'package:moamoa/features/vote/data/datasources/vote_remote_data_source_impl.dart';
import 'package:moamoa/features/vote/data/repositories/vote_repository_impl.dart';
import 'package:moamoa/features/vote/domain/entities/vote_status.dart';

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
  late VoteRepositoryImpl repository;

  void respond(int statusCode, String body) {
    adapter = _StubAdapter(statusCode, body);
    repository = VoteRepositoryImpl(
      voteRemoteDataSource: VoteRemoteDataSourceImpl(
        dio: Dio()
          ..httpClientAdapter = adapter
          ..interceptors.add(const ApiResponseInterceptor()),
      ),
    );
  }

  String voteBody({String status = 'VOTING'}) =>
      '''
    {"success": true, "error": null,
     "data": {"scheduleId": 21, "title": "10월 정기 모임", "status": "$status",
              "voteDeadlineAt": "2026-10-22T23:59:00+09:00", "votingOpen": true,
              "memberCount": 8, "respondedCount": 5, "myResponded": true,
              "candidates": [
                {"meetingTime": "2026-10-24T19:00:00+09:00", "availableCount": 3, "selectedByMe": true},
                {"meetingTime": "2026-10-25T14:00:00+09:00", "availableCount": 5, "selectedByMe": false}
              ]}}
  ''';

  group(VoteRepositoryImpl, () {
    test('투표 조회 응답을 상태와 후보 목록이 있는 투표로 바꾼다', () async {
      respond(200, voteBody());

      final vote = await repository.getVote(meetingId: 1, scheduleId: 21);

      expect(adapter.request!.path, '/v1/meetings/1/schedules/21/candidates');
      expect(vote.status, VoteStatus.voting);
      expect(vote.votingOpen, isTrue);
      expect(vote.respondedCount, 5);
      expect(vote.candidates, hasLength(2));
      expect(
        vote.candidates.first.meetingTime.isAtSameMomentAs(
          DateTime.utc(2026, 10, 24, 10),
        ),
        isTrue,
      );
      expect(vote.candidates.first.selectedByMe, isTrue);
    });

    for (final (server, status) in [
      ('CONFIRMED', VoteStatus.confirmed),
      ('CANCELED', VoteStatus.canceled),
    ]) {
      test('투표 상태가 $server 이면 ${status.name} 투표가 된다', () async {
        respond(200, voteBody(status: server));

        final vote = await repository.getVote(meetingId: 1, scheduleId: 21);

        expect(vote.status, status);
      });
    }

    test('모르는 투표 상태가 오면 UnexpectedFailure 예외가 발생한다', () async {
      respond(200, voteBody(status: 'PAUSED'));

      await expectLater(
        repository.getVote(meetingId: 1, scheduleId: 21),
        throwsA(isA<UnexpectedFailure>()),
      );
    });

    test('투표를 만들면 일시를 UTC 문자열로 보내고 만든 일정 id 를 돌려준다', () async {
      respond(201, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 21, "title": "10월 정기 모임",
                  "voteDeadlineAt": "2026-10-22T23:59:00+09:00",
                  "meetingTimes": ["2026-10-24T19:00:00+09:00"]}}
      ''');

      final scheduleId = await repository.createVote(
        meetingId: 1,
        title: '10월 정기 모임',
        voteDeadlineAt: DateTime.utc(2026, 10, 22, 14, 59),
        meetingTimes: [DateTime.utc(2026, 10, 24, 10)],
      );

      expect(scheduleId, 21);
      expect(adapter.request!.path, '/v1/meetings/1/schedule-votes');
      expect(adapter.request!.data, {
        'title': '10월 정기 모임',
        'voteDeadlineAt': '2026-10-22T14:59:00.000Z',
        'meetingTimes': ['2026-10-24T10:00:00.000Z'],
      });
    });

    test('참여 현황의 프로필 색을 바꾸고, 색이 없으면 기본 연파랑으로 둔다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 21, "memberCount": 2, "respondedCount": 1,
                  "members": [
                    {"memberId": 3, "userName": "민지", "profileColor": "BLUE",
                     "responded": true, "submittedAt": "2026-10-20T10:00:00+09:00"},
                    {"memberId": 4, "userName": "현우", "profileColor": null,
                     "responded": false, "submittedAt": null}]}}
      ''');

      final responses = await repository.getVoteResponses(
        meetingId: 1,
        scheduleId: 21,
      );

      expect(responses.respondedCount, 1);
      expect(responses.members.first.profileColor, ProfileColor.blue);
      expect(responses.members.first.submittedAt, isNotNull);
      expect(responses.members.last.profileColor, ProfileColor.lightBlue);
      expect(responses.members.last.responded, isFalse);
    });

    test('서버가 404 로 거절하면 서버 문구를 담은 NotFoundFailure 예외가 발생한다', () async {
      respond(404, '''
        {"success": false, "data": null,
         "error": {"code": "NOT_FOUND", "message": "투표를 찾을 수 없습니다."}}
      ''');

      await expectLater(
        repository.getVote(meetingId: 1, scheduleId: 21),
        throwsA(
          isA<NotFoundFailure>().having(
            (e) => e.message,
            'message',
            '투표를 찾을 수 없습니다.',
          ),
        ),
      );
    });

    // 최상위가 배열·문자열이면 공통 응답이 아니라 응답을 해석하지 못한 것입니다. 서버가 알려 준 실패로 보이면 안 됩니다.
    final calls = <String, Future<Object?> Function()>{
      '생성': () => repository.createVote(
        meetingId: 1,
        title: '10월 정기 모임',
        voteDeadlineAt: DateTime.utc(2026, 10, 22),
        meetingTimes: [DateTime.utc(2026, 10, 24, 10)],
      ),
      '조회': () => repository.getVote(meetingId: 1, scheduleId: 21),
      '제출': () => repository.submitMyVote(
        meetingId: 1,
        scheduleId: 21,
        meetingTimes: const [],
      ),
      '참여 현황': () => repository.getVoteResponses(meetingId: 1, scheduleId: 21),
      '확정': () => repository.confirmSchedule(
        meetingId: 1,
        scheduleId: 21,
        meetingTime: DateTime.utc(2026, 10, 24, 10),
      ),
    };
    for (final MapEntry(key: name, value: call) in calls.entries) {
      for (final body in ['[]', '"maintenance"']) {
        test('$name 응답의 최상위가 $body 이면 UnexpectedFailure 예외가 발생한다', () async {
          respond(200, body);

          await expectLater(call(), throwsA(isA<UnexpectedFailure>()));
        });
      }
    }
  });
}
