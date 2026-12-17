import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/api_response_x.dart';

void main() {
  final requestOptions = RequestOptions(path: '/v1/meetings/1/notices');

  Response<Map<String, dynamic>> response(
    Map<String, dynamic>? body, {
    int? statusCode = 200,
  }) => Response(
    requestOptions: requestOptions,
    data: body,
    statusCode: statusCode,
  );

  group('ApiResponseX', () {
    test('data 가 객체면 그 객체를 꺼낸다', () {
      final result = response({
        'success': true,
        'data': {'noticeId': 3},
        'error': null,
      }).apiData;

      expect(result, {'noticeId': 3});
    });

    for (final (name, body) in [
      ('data 가 없으면', <String, dynamic>{'success': true}),
      ('data 가 목록이면', <String, dynamic>{'data': <Object>[]}),
      ('data 가 문자열이면', <String, dynamic>{'data': 'ok'}),
    ]) {
      test('$name badResponse DioException 을 던진다', () {
        final target = response(body);

        expect(
          () => target.apiData,
          throwsA(
            isA<DioException>()
                .having((e) => e.type, 'type', DioExceptionType.badResponse)
                .having((e) => e.response, 'response', target),
          ),
        );
      });
    }

    test('본문이 없어도 badResponse DioException 을 던진다', () {
      expect(() => response(null).apiData, throwsA(isA<DioException>()));
    });
  });
}
