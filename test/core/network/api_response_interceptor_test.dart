import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';

/// 정해 둔 상태 코드와 JSON 본문을 돌려주는 어댑터
class _JsonAdapter implements HttpClientAdapter {
  _JsonAdapter({required this.statusCode, required this.body});

  final int statusCode;
  final Object? body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  Dio dioWith({required int statusCode, required Object? body}) => Dio()
    ..httpClientAdapter = _JsonAdapter(statusCode: statusCode, body: body)
    ..interceptors.add(const ApiResponseInterceptor());

  group(ApiResponseInterceptor, () {
    test('성공 응답이면 data 객체만 넘긴다', () async {
      final dio = dioWith(
        statusCode: 200,
        body: {
          'success': true,
          'data': {'noticeId': 3},
          'error': null,
          'timestamp': '2026-12-19T10:00:00+09:00',
        },
      );

      final response = await dio.get<Map<String, dynamic>>('/v1/notices');

      expect(response.data, {'noticeId': 3});
    });

    for (final (name, data) in [('null 이어도', null), ('목록이어도', <Object>[])]) {
      test('success 가 true 이면 data 가 $name 그대로 넘긴다', () async {
        final dio = dioWith(
          statusCode: 200,
          body: {'success': true, 'data': data},
        );

        final response = await dio.get<Object?>('/v1/notices/30');

        expect(response.data, data);
      });
    }

    for (final (name, body) in [
      (
        'success 가 true 가 아니면',
        <String, dynamic>{
          'data': {'noticeId': 3},
        },
      ),
      ('success 가 false 이면', <String, dynamic>{'success': false}),
      ('본문이 객체가 아니면', <Object>[]),
    ]) {
      test('$name 원래 본문을 담은 badResponse DioException 으로 거절한다', () async {
        final dio = dioWith(statusCode: 200, body: body);

        await expectLater(
          dio.get<Object?>('/v1/notices'),
          throwsA(
            isA<DioException>()
                .having((e) => e.type, 'type', DioExceptionType.badResponse)
                .having((e) => e.response?.statusCode, 'statusCode', 200)
                .having((e) => e.response?.data, 'body', body),
          ),
        );
      });
    }

    test('실패 응답은 바꾸지 않고 error 본문을 그대로 남긴다', () async {
      const body = {
        'success': false,
        'data': null,
        'error': {'code': 'NOT_FOUND', 'message': '공지사항을 찾을 수 없습니다.'},
      };
      final dio = dioWith(statusCode: 404, body: body);

      await expectLater(
        dio.get<Map<String, dynamic>>('/v1/notices/30'),
        throwsA(
          isA<DioException>()
              .having((e) => e.response?.statusCode, 'statusCode', 404)
              .having((e) => e.response?.data, 'body', body),
        ),
      );
    });
  });
}
