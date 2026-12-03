import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/core/network/dio_provider.dart';
import 'package:moamoa/core/storage/token_storage.dart';
import 'package:moamoa/features/auth/presentation/providers/auth_providers.dart';

import '../../fakes/fake_auth_repository.dart';
import '../../fakes/in_memory_token_storage.dart';

/// 서버 대신 정해 둔 성공(200) 응답을 돌려주는 Dio 어댑터
class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.body);

  final String body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('myAccountProvider', () {
    late FakeAuthRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = FakeAuthRepository();
      container = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
        ],
      );
    });

    /// 내 계정 화면을 엽니다. (autoDispose 라 화면이 구독하는 동안만 유지됩니다)
    void openScreen() => container.listen(myAccountProvider, (_, _) {});

    test('처음에는 불러오는 중 상태로 시작한다', () {
      openScreen();

      expect(container.read(myAccountProvider).isLoading, isTrue);
    });

    test('화면을 열면 내 정보를 불러온다', () async {
      openScreen();

      final account = await container.read(myAccountProvider.future);

      expect(account, repository.account);
    });

    test('불러오지 못하면 오류 상태가 된다', () async {
      const error = ApiException(code: ApiErrorCode.network);
      repository.error = error;
      openScreen();

      await expectLater(
        container.read(myAccountProvider.future),
        throwsA(error),
      );
    });

    test('불러오지 못해도 자동으로 다시 시도하지 않는다', () async {
      repository.error = const ApiException(code: ApiErrorCode.network);
      openScreen();
      await expectLater(
        container.read(myAccountProvider.future),
        throwsA(isA<ApiException>()),
      );

      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(repository.accountReads, 1);
    });

    test('실패한 뒤 다시 불러오면 내 정보를 보여준다', () async {
      repository.error = const ApiException(code: ApiErrorCode.network);
      openScreen();
      await expectLater(
        container.read(myAccountProvider.future),
        throwsA(isA<ApiException>()),
      );
      repository.error = null;

      container.invalidate(myAccountProvider);
      final account = await container.read(myAccountProvider.future);

      expect(account, repository.account);
    });

    test('내 정보 응답의 필드가 빠지면 오류 상태가 된다', () async {
      FlutterSecureStorage.setMockInitialValues({});
      final realContainer = ProviderContainer.test(
        overrides: [
          dioProvider.overrideWithValue(
            Dio()
              ..httpClientAdapter = _StubAdapter(
                '{"success": true, "data": {}, "error": null}',
              ),
          ),
        ],
      );
      realContainer.listen(myAccountProvider, (_, _) {});

      await expectLater(
        realContainer.read(myAccountProvider.future),
        throwsA(const ApiException(code: ApiErrorCode.unknown)),
      );
    });
  });
}
