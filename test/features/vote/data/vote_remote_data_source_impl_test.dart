import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';
import 'package:moamoa/features/vote/data/datasources/vote_remote_data_source_impl.dart';
import 'package:moamoa/features/vote/data/models/create_vote_request.dart';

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
}
