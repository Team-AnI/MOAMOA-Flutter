import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';
import 'package:moamoa/core/network/auth_interceptor.dart';
import 'package:moamoa/core/network/auth_session.dart';
import 'package:moamoa/core/network/dio_provider.dart';
import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/core/storage/token_storage.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/domain/repositories/group_repository.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';

/// 세션의 로그인 API와 무관하게 로그인한 상태에서 재발급을 검증합니다.
class _SignedInSession extends AuthSession {
  @override
  AuthSessionStatus build() => AuthSessionStatus.authenticated;
}

class _Tokens implements TokenStorage {
  Jwt? current = const Jwt(accessToken: 'access', refreshToken: 'refresh');

  @override
  Future<Jwt?> read() async => current;
  @override
  Future<void> save(Jwt tokens) async => current = tokens;
  @override
  Future<void> clear() async => current = null;
  @override
  Future<bool> saveIfUnchanged({
    required String refreshToken,
    required Jwt tokens,
  }) async {
    if (current?.refreshToken != refreshToken) return false;
    current = tokens;
    return true;
  }

  @override
  Future<bool> clearIfUnchanged({required String refreshToken}) async {
    if (current?.refreshToken != refreshToken) return false;
    current = null;
    return true;
  }
}

class _Server implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  bool accessExpired = false;
  bool refreshExpired = false;

  int get refreshCount => requests
      .where((request) => request.uri.path.endsWith('/auth/refresh'))
      .length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (options.uri.path.endsWith('/auth/refresh')) {
      if (refreshExpired) return _unauthorized();
      return _json(200, {
        'success': true,
        'data': {'accessToken': 'new-access', 'refreshToken': 'new-refresh'},
      });
    }
    final authorization = options.headers['Authorization'];
    if (authorization == 'Bearer new-access' ||
        (!accessExpired && authorization == 'Bearer access')) {
      if (options.method == 'POST' &&
          options.uri.path.endsWith('/v1/meetings')) {
        final body = options.data as Map<String, dynamic>;
        return _json(201, {
          'success': true,
          'data': {
            'meetingId': 21,
            'name': body['name'],
            'description': body['description'],
            'myRole': 'ADMIN',
          },
        });
      }
      return _json(200, {
        'success': true,
        'data': {'meetings': []},
      });
    }
    return _unauthorized();
  }

  ResponseBody _unauthorized() => _json(401, {
    'success': false,
    'data': null,
    'error': {'code': 'UNAUTHORIZED', 'message': '인증이 필요합니다.'},
  });

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  group('groupRemoteDataSourceProvider', () {
    for (final base in [
      'https://example.test',
      'https://example.test/',
      'https://example.test/api',
      'https://example.test/api/',
    ]) {
      test('$base 주소와 공통 토큰만으로 목록을 조회한다', () async {
        final server = _Server();
        final container = ProviderContainer(
          overrides: [
            apiBaseUrlProvider.overrideWithValue(base),
            tokenStorageProvider.overrideWithValue(_Tokens()),
          ],
        );
        addTearDown(container.dispose);
        final dio = container.read(dioProvider);
        dio.httpClientAdapter = server;
        addTearDown(() => dio.close(force: true));

        final groups = await container
            .read(groupRepositoryProvider)
            .getMyGroups();

        expect(groups, isEmpty);
        final request = server.requests.single;
        expect(
          request.uri.toString(),
          base.contains('/api')
              ? 'https://example.test/api/v1/me/meetings'
              : 'https://example.test/v1/me/meetings',
        );
        expect(request.headers['Authorization'], 'Bearer access');
        expect(server.refreshCount, 0);
      });
    }

    test('공통 토큰만 저장하면 생성 UseCase가 인증된 POST를 보낸다', () async {
      final server = _Server();
      final container = ProviderContainer.test(
        overrides: [
          apiBaseUrlProvider.overrideWithValue('https://example.test/api'),
          tokenStorageProvider.overrideWithValue(_Tokens()),
        ],
      );
      addTearDown(container.dispose);
      final dio = container.read(dioProvider)..httpClientAdapter = server;
      addTearDown(() => dio.close(force: true));

      final created = await container.read(createGroupProvider)(
        const CreateGroupParams(name: ' 러닝 ', description: ' 매주 달려요 '),
      );

      final request = server.requests.single;
      expect(request.uri.toString(), 'https://example.test/api/v1/meetings');
      expect(request.method, 'POST');
      expect(request.headers['Authorization'], 'Bearer access');
      expect(request.data, {'name': '러닝', 'description': '매주 달려요'});
      expect(created.group.id, 21);
      expect(created.membership.role, MemberRole.admin);
      expect(server.refreshCount, 0);
    });

    test('토큰 없는 생성은 요청 전 임의 차단 대신 서버의 401을 전달한다', () async {
      final server = _Server();
      final container = ProviderContainer.test(
        overrides: [
          apiBaseUrlProvider.overrideWithValue('https://example.test/api'),
          tokenStorageProvider.overrideWithValue(_Tokens()..current = null),
        ],
      );
      addTearDown(container.dispose);
      final dio = container.read(dioProvider)..httpClientAdapter = server;
      addTearDown(() => dio.close(force: true));

      await expectLater(
        container.read(createGroupProvider)(
          const CreateGroupParams(name: '러닝'),
        ),
        throwsA(
          isA<GroupFailure>().having(
            (error) => error.reason,
            'reason',
            GroupFailureReason.unauthorized,
          ),
        ),
      );
      expect(server.requests.single.method, 'POST');
      expect(server.requests.single.headers['Authorization'], isNull);
      expect(server.refreshCount, 0);
    });

    for (final expired in [false, true]) {
      test(
        '401 후 재발급이 ${expired ? "실패하면 세션을 만료한다" : "성공하면 목록을 재조회한다"}',
        () async {
          final server = _Server()
            ..accessExpired = true
            ..refreshExpired = expired;
          final tokens = _Tokens();
          final container = ProviderContainer(
            overrides: [
              apiBaseUrlProvider.overrideWithValue('https://example.test/api'),
              tokenStorageProvider.overrideWithValue(tokens),
              authSessionProvider.overrideWith(_SignedInSession.new),
              // 재시도용 Dio도 어댑터로 격리하되 실제 공통 인터셉터를 사용합니다.
              dioProvider.overrideWith((ref) {
                final base = ref.watch(apiBaseUrlProvider);
                final plain = Dio(BaseOptions(baseUrl: base))
                  ..httpClientAdapter = server
                  ..interceptors.add(const ApiResponseInterceptor());
                final dio = Dio(BaseOptions(baseUrl: base))
                  ..httpClientAdapter = server;
                dio.interceptors.addAll([
                  AuthInterceptor(
                    tokenStorage: ref.watch(tokenStorageProvider),
                    plainDio: plain,
                    onSessionExpired: () =>
                        ref.read(authSessionProvider.notifier).expire(),
                  ),
                  const ApiResponseInterceptor(),
                ]);
                ref.onDispose(() {
                  dio.close(force: true);
                  plain.close(force: true);
                });
                return dio;
              }),
            ],
          );
          addTearDown(container.dispose);
          final request = container.read(groupRepositoryProvider).getMyGroups();
          if (expired) {
            await expectLater(
              request,
              throwsA(
                isA<GroupFailure>().having(
                  (error) => error.reason,
                  'reason',
                  GroupFailureReason.unauthorized,
                ),
              ),
            );
            expect(tokens.current, isNull);
            expect(
              container.read(authSessionProvider),
              AuthSessionStatus.expired,
            );
          } else {
            expect(await request, isEmpty);
            expect(
              server.requests.last.headers['Authorization'],
              'Bearer new-access',
            );
            expect(
              container.read(authSessionProvider),
              AuthSessionStatus.authenticated,
            );
          }
          expect(server.refreshCount, 1);
          expect(
            server.requests.every((r) => r.uri.path.startsWith('/api/v1/')),
            isTrue,
          );
          expect(server.requests, hasLength(expired ? 2 : 3));
        },
      );
    }

    test('토큰이 없으면 서버의 401을 전달하고 재발급하지 않는다', () async {
      final server = _Server();
      final tokens = _Tokens()..current = null;
      final container = ProviderContainer(
        overrides: [
          apiBaseUrlProvider.overrideWithValue('https://example.test/api'),
          tokenStorageProvider.overrideWithValue(tokens),
        ],
      );
      addTearDown(container.dispose);
      final dio = container.read(dioProvider)..httpClientAdapter = server;
      addTearDown(() => dio.close(force: true));
      await expectLater(
        container.read(groupRepositoryProvider).getMyGroups(),
        throwsA(
          isA<GroupFailure>().having(
            (error) => error.reason,
            'reason',
            GroupFailureReason.unauthorized,
          ),
        ),
      );
      expect(server.requests, hasLength(1));
      expect(server.refreshCount, 0);
    });
  });
}
