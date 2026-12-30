import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';
import 'package:moamoa/features/auth/data/datasources/auth_remote_data_source_impl.dart';
import 'package:moamoa/features/auth/data/models/jwt_model.dart';
import 'package:moamoa/features/auth/data/models/login_request.dart';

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
  late AuthRemoteDataSourceImpl dataSource;

  void respond(int statusCode, String body) {
    adapter = _StubAdapter(statusCode, body);
    dataSource = AuthRemoteDataSourceImpl(
      dio: Dio()
        ..httpClientAdapter = adapter
        ..interceptors.add(const ApiResponseInterceptor()),
    );
  }

  const request = LoginRequest(email: 'moa@example.com', password: 'pass1234');

  group('7-2 로그인', () {
    test('이메일·비밀번호를 본문에 담아 /v1/auth/login 으로 POST 하고 토큰을 돌려준다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"accessToken": "acc", "refreshToken": "ref"}}
      ''');

      final result = await dataSource.login(request);

      expect(adapter.request!.method, 'POST');
      expect(adapter.request!.path, '/v1/auth/login');
      expect(adapter.request!.data, {
        'email': 'moa@example.com',
        'password': 'pass1234',
      });
      expect(result, const JwtModel(accessToken: 'acc', refreshToken: 'ref'));
    });

    test('이메일·비밀번호가 맞지 않아 401 실패 응답이면 DioException 이 발생한다', () async {
      respond(401, '''
        {"success": false, "data": null,
         "error": {"code": "UNAUTHORIZED", "message": "이메일 또는 비밀번호가 올바르지 않습니다."}}
      ''');

      await expectLater(
        dataSource.login(request),
        throwsA(isA<DioException>()),
      );
    });

    test('응답 data 가 null 이면 DioException 이 발생한다', () async {
      respond(200, '{"success": true, "error": null, "data": null}');

      await expectLater(
        dataSource.login(request),
        throwsA(isA<DioException>()),
      );
    });
  });
}
