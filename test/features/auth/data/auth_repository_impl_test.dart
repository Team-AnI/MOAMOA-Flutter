import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/features/auth/data/models/jwt_model.dart';
import 'package:moamoa/features/auth/data/repositories/auth_repository_impl.dart';

import '../fakes/fake_auth_remote_data_source.dart';
import '../fakes/in_memory_token_storage.dart';

void main() {
  late FakeAuthRemoteDataSource dataSource;
  late InMemoryTokenStorage tokenStorage;
  late AuthRepositoryImpl repository;

  setUp(() {
    dataSource = FakeAuthRemoteDataSource();
    tokenStorage = InMemoryTokenStorage();
    repository = AuthRepositoryImpl(
      authRemoteDataSource: dataSource,
      tokenStorage: tokenStorage,
    );
  });

  group('7-2 로그인', () {
    test('로그인에 성공하면 토큰을 저장소에 저장하고 반환한다', () async {
      dataSource.jwtModel = const JwtModel(
        accessToken: 'acc',
        refreshToken: 'ref',
      );

      final result = await repository.login(
        email: 'moa@example.com',
        password: 'pass1234',
      );

      expect(result, const Jwt(accessToken: 'acc', refreshToken: 'ref'));
      expect(
        tokenStorage.stored,
        const Jwt(accessToken: 'acc', refreshToken: 'ref'),
      );
      expect(dataSource.logins, [
        (email: 'moa@example.com', password: 'pass1234'),
      ]);
    });

    test('데이터소스가 DioException 을 던지면 AppFailure 로 바꿔 던진다', () async {
      dataSource.error = DioException(
        requestOptions: RequestOptions(),
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: 401,
          data: {
            'success': false,
            'data': null,
            'error': {
              'code': 'UNAUTHORIZED',
              'message': '이메일 또는 비밀번호가 올바르지 않습니다.',
            },
          },
        ),
        type: DioExceptionType.badResponse,
      );

      await expectLater(
        repository.login(email: 'moa@example.com', password: 'wrong'),
        throwsA(isA<UnauthorizedFailure>()),
      );
      expect(tokenStorage.stored, isNull);
    });

    test('데이터소스가 FormatException 을 던지면 UnexpectedFailure 로 바꿔 던진다', () async {
      dataSource.error = const FormatException('invalid json');

      await expectLater(
        repository.login(email: 'moa@example.com', password: 'pass1234'),
        throwsA(isA<UnexpectedFailure>()),
      );
    });
  });
}
