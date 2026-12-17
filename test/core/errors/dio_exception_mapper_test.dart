import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/core/errors/dio_exception_mapper.dart';

void main() {
  final options = RequestOptions(path: '/v1/meetings/1/notices/30');

  DioException failure(int statusCode, Object? body) => DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: options,
      statusCode: statusCode,
      data: body,
    ),
  );

  group('DioExceptionMapperX', () {
    test('실패 응답의 code 와 message 를 담는다', () {
      final exception = failure(404, {
        'success': false,
        'data': null,
        'error': {'code': 'NOT_FOUND', 'message': '공지사항을 찾을 수 없습니다.'},
      }).toApiException();

      expect(
        exception,
        const ApiException(
          code: ApiErrorCode.notFound,
          message: '공지사항을 찾을 수 없습니다.',
        ),
      );
    });

    test('검증 실패의 details 를 항목별 이유로 담는다', () {
      final exception = failure(400, {
        'success': false,
        'data': null,
        'error': {
          'code': 'VALIDATION_ERROR',
          'message': '요청값 검증에 실패했습니다.',
          'details': [
            {'field': 'name', 'reason': '모임 이름은 필수입니다.', 'rejectedValue': null},
            {
              'field': 'email',
              'reason': '이메일 형식이 아닙니다.',
              'rejectedValue': null,
            },
          ],
        },
      }).toApiException();

      expect(exception.code, ApiErrorCode.validation);
      expect(exception.details, const [
        ApiFieldError(field: 'name', reason: '모임 이름은 필수입니다.'),
        ApiFieldError(field: 'email', reason: '이메일 형식이 아닙니다.'),
      ]);
    });

    test('details 가 없거나 형식이 다른 항목은 건너뛴다', () {
      ApiException map(Object? details) => failure(400, {
        'error': {
          'code': 'VALIDATION_ERROR',
          'message': '요청값 검증에 실패했습니다.',
          'details': ?details,
        },
      }).toApiException();

      expect(map(null).details, isEmpty);
      expect(map('name').details, isEmpty);
      expect(
        map([
          {'field': 'name'},
          {'field': 1, 'reason': '이유'},
          {'field': 'title', 'reason': '제목은 필수입니다.'},
        ]).details,
        const [ApiFieldError(field: 'title', reason: '제목은 필수입니다.')],
      );
    });

    test('서버 code 가 있으면 HTTP 상태보다 code 를 따른다', () {
      final exception = failure(400, {
        'error': {'code': 'VALIDATION_ERROR', 'message': '제목을 입력해 주세요.'},
      }).toApiException();

      expect(exception.code, ApiErrorCode.validation);
    });

    test('응답 본문이 Map<dynamic, dynamic> 이어도 code 와 message 를 담는다', () {
      final exception = failure(404, <dynamic, dynamic>{
        'error': <dynamic, dynamic>{
          'code': 'NOT_FOUND',
          'message': '공지사항을 찾을 수 없습니다.',
        },
      }).toApiException();

      expect(
        exception,
        const ApiException(
          code: ApiErrorCode.notFound,
          message: '공지사항을 찾을 수 없습니다.',
        ),
      );
    });

    test('응답을 받지 못하면 network 로 바꾸고 문구는 비워 둔다', () {
      final exception = DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      ).toApiException();

      expect(exception, const ApiException(code: ApiErrorCode.network));
    });

    test('실패 응답 형식이 아니면 HTTP 상태 코드로 정한다', () {
      final exception = failure(403, '<html>Forbidden</html>').toApiException();

      expect(exception, const ApiException(code: ApiErrorCode.forbidden));
    });

    test('error 에 code 가 없으면 HTTP 상태 코드로 정한다', () {
      final exception = failure(409, {
        'error': {'message': '이미 처리된 요청입니다.'},
      }).toApiException();

      expect(exception.code, ApiErrorCode.conflict);
    });

    test('error 에 code 가 없어도 서버 message 는 담는다', () {
      final exception = failure(409, {
        'error': {'message': '이미 처리된 요청입니다.'},
      }).toApiException();

      expect(exception.message, '이미 처리된 요청입니다.');
    });

    test('message 가 문자열이 아니면 문구를 비워 둔다', () {
      final exception = failure(404, {
        'error': {'code': 'NOT_FOUND', 'message': 404},
      }).toApiException();

      expect(exception.message, isNull);
    });

    // 실제 TypeError 는 아래 Dio 로 최상위 배열·문자열을 받는 테스트가 확인합니다.
    test('TypeError 가 아닌 Error 가 원인이어도 network 가 아니라 unknown 으로 바꾼다', () {
      final exception = DioException(
        requestOptions: options,
        type: DioExceptionType.unknown,
        error: StateError('bad state'),
      ).toApiException();

      expect(exception, const ApiException(code: ApiErrorCode.unknown));
    });

    test('연결 실패처럼 Exception 이 원인이면 network 로 바꾼다', () {
      final exception = DioException(
        requestOptions: options,
        type: DioExceptionType.unknown,
        error: Exception('unreachable'),
      ).toApiException();

      expect(exception, const ApiException(code: ApiErrorCode.network));
    });

    // 실제 Dio 가 응답 본문(JSON)을 해석하다 실패하면 response 없이 FormatException 을 넘깁니다.
    for (final statusCode in [200, 500]) {
      test(
        'HTTP $statusCode 응답의 JSON 이 깨져 있으면 network 가 아니라 unknown 으로 바꾼다',
        () async {
          final dio = Dio()
            ..httpClientAdapter = _JsonBodyAdapter(statusCode, '{broken-json');

          final exception = await dio
              .get<Map<String, dynamic>>('/v1/meetings/1/notices')
              .then<ApiException>(
                (_) => fail('요청이 성공하면 안 됩니다.'),
                onError: (Object e) => (e as DioException).toApiException(),
              );

          expect(exception, const ApiException(code: ApiErrorCode.unknown));
        },
      );
    }

    // Map 으로 받기로 한 요청에 최상위 배열·문자열이 오면 Dio 가 TypeError 를 response 없이 넘깁니다.
    for (final body in ['[]', '"maintenance"']) {
      test('HTTP 200 응답의 최상위가 $body 이면 network 가 아니라 unknown 으로 바꾼다', () async {
        final dio = Dio()..httpClientAdapter = _JsonBodyAdapter(200, body);

        final exception = await dio
            .get<Map<String, dynamic>>('/v1/meetings/1/notices')
            .then<ApiException>(
              (_) => fail('요청이 성공하면 안 됩니다.'),
              onError: (Object e) => (e as DioException).toApiException(),
            );

        expect(exception, const ApiException(code: ApiErrorCode.unknown));
      });
    }
  });
}

/// Content-Type 은 JSON 이고 본문은 정해 둔 문자열인 응답을 돌려주는 Dio 어댑터
class _JsonBodyAdapter implements HttpClientAdapter {
  _JsonBodyAdapter(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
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
