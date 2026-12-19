import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_field_error.dart';
import 'package:moamoa/core/errors/app_failure.dart';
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

  /// 실제 Dio 로 [body] 를 받아 실패를 [AppFailure] 로 바꿉니다.
  Future<AppFailure> mapRealResponse(int statusCode, String body) {
    final dio = Dio()..httpClientAdapter = _JsonBodyAdapter(statusCode, body);
    return dio
        .get<Map<String, dynamic>>('/v1/meetings/1/notices')
        .then<AppFailure>(
          (_) => fail('요청이 성공하면 안 됩니다.'),
          onError: (Object e) => (e as DioException).toAppFailure(),
        );
  }

  group('DioExceptionMapperX', () {
    const serverCodes = {
      'UNAUTHORIZED': AppFailure.unauthorized(message: '서버 문구'),
      'FORBIDDEN': AppFailure.forbidden(message: '서버 문구'),
      'NOT_FOUND': AppFailure.notFound(message: '서버 문구'),
      'CONFLICT': AppFailure.conflict(message: '서버 문구'),
      'UNPROCESSABLE_ENTITY': AppFailure.unprocessable(message: '서버 문구'),
    };
    for (final MapEntry(:key, :value) in serverCodes.entries) {
      test('서버 code 가 $key 이면 ${value.runtimeType} 로 바꾸고 서버 문구를 담는다', () {
        final result = failure(400, {
          'error': {'code': key, 'message': '서버 문구'},
        }).toAppFailure();

        expect(result, value);
      });
    }

    test('검증 실패의 details 를 항목별 이유로 담는다', () {
      final result = failure(400, {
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
      }).toAppFailure();

      expect(
        result,
        const AppFailure.validation(
          message: '요청값 검증에 실패했습니다.',
          details: [
            ApiFieldError(field: 'name', reason: '모임 이름은 필수입니다.'),
            ApiFieldError(field: 'email', reason: '이메일 형식이 아닙니다.'),
          ],
        ),
      );
    });

    test('INPUT_ERROR 는 details 없는 검증 실패로 바꾼다', () {
      final result = failure(400, {
        'error': {'code': 'INPUT_ERROR', 'message': '날짜 형식이 올바르지 않습니다.'},
      }).toAppFailure();

      expect(result, const AppFailure.validation(message: '날짜 형식이 올바르지 않습니다.'));
    });

    test('details 가 없거나 형식이 다른 항목은 건너뛴다', () {
      List<ApiFieldError> map(Object? details) =>
          (failure(400, {
                    'error': {
                      'code': 'VALIDATION_ERROR',
                      'message': '요청값 검증에 실패했습니다.',
                      'details': ?details,
                    },
                  }).toAppFailure()
                  as ValidationFailure)
              .details;

      expect(map(null), isEmpty);
      expect(map('name'), isEmpty);
      expect(
        map([
          {'field': 'name'},
          {'field': 1, 'reason': '이유'},
          {'field': 'title', 'reason': '제목은 필수입니다.'},
        ]),
        const [ApiFieldError(field: 'title', reason: '제목은 필수입니다.')],
      );
    });

    // 통신규약 5장: 정상 사용 중에는 나오지 않는 code 는 공통 문구
    for (final code in [
      'JSON_PARSE_ERROR',
      'MISSING_REQUIRED_VALUE',
      'METHOD_NOT_ALLOWED',
      'UNSUPPORTED_MEDIA_TYPE',
      'INTERNAL_ERROR',
      'TOO_MANY_REQUESTS',
      404,
    ]) {
      test('서버 code 가 $code 이면 서버 문구 없이 unexpected 로 바꾼다', () {
        final result = failure(404, {
          'error': {'code': code, 'message': '서버 내부 오류가 발생했습니다.'},
        }).toAppFailure();

        expect(result, const AppFailure.unexpected());
      });
    }

    test('서버 code 가 있으면 HTTP 상태보다 code 를 따른다', () {
      final result = failure(404, {
        'error': {'code': 'CONFLICT', 'message': '이미 참여한 모임입니다.'},
      }).toAppFailure();

      expect(result, isA<ConflictFailure>());
    });

    test('응답 본문이 Map<dynamic, dynamic> 이어도 code 와 message 를 담는다', () {
      final result = failure(404, <dynamic, dynamic>{
        'error': <dynamic, dynamic>{
          'code': 'NOT_FOUND',
          'message': '공지사항을 찾을 수 없습니다.',
        },
      }).toAppFailure();

      expect(result, const AppFailure.notFound(message: '공지사항을 찾을 수 없습니다.'));
    });

    const statusCodes = {
      401: AppFailure.unauthorized(),
      403: AppFailure.forbidden(),
      404: AppFailure.notFound(),
      409: AppFailure.conflict(),
      422: AppFailure.unprocessable(),
    };
    for (final MapEntry(:key, :value) in statusCodes.entries) {
      test('실패 응답 형식이 아니고 HTTP 상태가 $key 이면 ${value.runtimeType} 로 바꾼다', () {
        final result = failure(key, '<html>error</html>').toAppFailure();

        expect(result, value);
      });
    }

    for (final statusCode in [400, 405, 415, 500, 502]) {
      test('실패 응답 형식이 아니고 HTTP 상태가 $statusCode 이면 unexpected 로 바꾼다', () {
        final result = failure(statusCode, '<html>error</html>').toAppFailure();

        expect(result, const AppFailure.unexpected());
      });
    }

    test('error 에 code 가 없으면 HTTP 상태로 정하고 서버 message 는 담는다', () {
      final result = failure(409, {
        'error': {'message': '이미 처리된 요청입니다.'},
      }).toAppFailure();

      expect(result, const AppFailure.conflict(message: '이미 처리된 요청입니다.'));
    });

    test('message 가 문자열이 아니면 문구를 비워 둔다', () {
      final result = failure(404, {
        'error': {'code': 'NOT_FOUND', 'message': 404},
      }).toAppFailure();

      expect(result, const AppFailure.notFound());
    });

    test('응답을 받지 못하면 unexpected 로 바꾼다', () {
      final result = DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      ).toAppFailure();

      expect(result, const AppFailure.unexpected());
    });

    test('응답 없이 Error 가 원인이어도 unexpected 로 바꾼다', () {
      final result = DioException(
        requestOptions: options,
        type: DioExceptionType.unknown,
        error: StateError('bad state'),
      ).toAppFailure();

      expect(result, const AppFailure.unexpected());
    });

    // 실제 Dio 가 응답 본문(JSON)을 해석하다 실패하면 response 없이 FormatException 을 넘깁니다.
    for (final statusCode in [200, 500]) {
      test('HTTP $statusCode 응답의 JSON 이 깨져 있으면 unexpected 로 바꾼다', () async {
        expect(
          await mapRealResponse(statusCode, '{broken-json'),
          const AppFailure.unexpected(),
        );
      });
    }

    // Map 으로 받기로 한 요청에 최상위 배열·문자열이 오면 Dio 가 TypeError 를 response 없이 넘깁니다.
    for (final body in ['[]', '"maintenance"']) {
      test('HTTP 200 응답의 최상위가 $body 이면 unexpected 로 바꾼다', () async {
        expect(await mapRealResponse(200, body), const AppFailure.unexpected());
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
