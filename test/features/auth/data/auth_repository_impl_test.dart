import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';
import 'package:moamoa/core/network/auth_interceptor.dart';
import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/features/auth/data/datasources/auth_remote_data_source_impl.dart';
import 'package:moamoa/features/auth/data/repositories/auth_repository_impl.dart';

/// 서버 대신 정해 둔 응답을 돌려주고, 보낸 요청을 담는 Dio 어댑터
class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.statusCode, this.body);

  final int statusCode;
  final String body;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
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

const _ok = '{"success": true, "data": null, "error": null}';

void main() {
  group(AuthRepositoryImpl, () {
    late _StubAdapter adapter;

    AuthRepositoryImpl repositoryWith(int statusCode, String body) {
      adapter = _StubAdapter(statusCode, body);
      final dio = Dio()
        ..httpClientAdapter = adapter
        ..interceptors.add(const ApiResponseInterceptor());
      return AuthRepositoryImpl(
        authRemoteDataSource: AuthRemoteDataSourceImpl(dio: dio),
      );
    }

    const loginOk =
        '{"success": true, "error": null, '
        '"data": {"accessToken": "access", "refreshToken": "refresh"}}';

    test('로그인은 이메일과 비밀번호를 담아 POST .../login 으로 보낸다', () async {
      final repository = repositoryWith(200, loginOk);

      await repository.login(email: 'moa@example.com', password: 'moamoa123');

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/v1/auth/login');
      expect(request.data, {
        'email': 'moa@example.com',
        'password': 'moamoa123',
      });
    });

    test('로그인에 성공하면 받은 토큰을 반환한다', () async {
      final repository = repositoryWith(200, loginOk);

      final result = await repository.login(
        email: 'moa@example.com',
        password: 'moamoa123',
      );

      expect(result, const Jwt(accessToken: 'access', refreshToken: 'refresh'));
    });

    test('accessToken 이 빈 문자열이면 UnexpectedFailure 예외가 발생한다', () async {
      final repository = repositoryWith(
        200,
        '{"success": true, "error": null, '
        '"data": {"accessToken": "", "refreshToken": "refresh"}}',
      );

      await expectLater(
        repository.login(email: 'moa@example.com', password: 'moamoa123'),
        throwsA(const UnexpectedFailure()),
      );
    });

    test('refreshToken 이 공백만 있으면 UnexpectedFailure 예외가 발생한다', () async {
      final repository = repositoryWith(
        200,
        '{"success": true, "error": null, '
        '"data": {"accessToken": "access", "refreshToken": "   "}}',
      );

      await expectLater(
        repository.login(email: 'moa@example.com', password: 'moamoa123'),
        throwsA(const UnexpectedFailure()),
      );
    });

    test('로그인이 401 이면 UnauthorizedFailure 예외가 발생한다', () async {
      final repository = repositoryWith(
        401,
        jsonEncode({
          'success': false,
          'data': null,
          'error': {
            'code': 'UNAUTHORIZED',
            'message': '이메일 또는 비밀번호가 올바르지 않습니다.',
          },
        }),
      );

      await expectLater(
        repository.login(email: 'moa@example.com', password: 'wrong123'),
        throwsA(const UnauthorizedFailure(message: '이메일 또는 비밀번호가 올바르지 않습니다.')),
      );
    });

    test('로그인 응답에 토큰이 없으면 UnexpectedFailure 예외가 발생한다', () async {
      final repository = repositoryWith(200, _ok);

      await expectLater(
        repository.login(email: 'moa@example.com', password: 'moamoa123'),
        throwsA(const UnexpectedFailure()),
      );
    });

    test('로그인 응답에 토큰 필드가 빠지면 UnexpectedFailure 예외가 발생한다', () async {
      final repository = repositoryWith(
        200,
        '{"success": true, "data": {}, "error": null}',
      );

      await expectLater(
        repository.login(email: 'moa@example.com', password: 'moamoa123'),
        throwsA(const UnexpectedFailure()),
      );
    });

    test('로그인 응답의 토큰 타입이 다르면 UnexpectedFailure 예외가 발생한다', () async {
      final repository = repositoryWith(
        200,
        '{"success": true, "error": null, '
        '"data": {"accessToken": 1, "refreshToken": "refresh"}}',
      );

      await expectLater(
        repository.login(email: 'moa@example.com', password: 'moamoa123'),
        throwsA(const UnexpectedFailure()),
      );
    });

    test('로그인은 인증이 필요 없는 요청으로 보낸다', () async {
      final repository = repositoryWith(200, loginOk);

      await repository.login(email: 'moa@example.com', password: 'moamoa123');

      expect(
        adapter.requests.single.extra[AuthInterceptor.requiresAuthKey],
        false,
      );
    });

    test('응답을 받지 못하면 UnexpectedFailure 예외가 발생한다', () async {
      final dio = Dio()
        ..httpClientAdapter = _StubAdapter(200, '')
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) => handler.reject(
              DioException.connectionError(
                requestOptions: options,
                reason: '연결 실패',
              ),
            ),
          ),
        );
      final repository = AuthRepositoryImpl(
        authRemoteDataSource: AuthRemoteDataSourceImpl(dio: dio),
      );

      await expectLater(
        repository.login(email: 'moa@example.com', password: 'moamoa123'),
        throwsA(const UnexpectedFailure()),
      );
    });
  });
}
