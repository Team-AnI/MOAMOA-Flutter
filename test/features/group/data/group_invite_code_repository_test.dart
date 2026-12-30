import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';
import 'package:moamoa/features/group/data/datasources/group_remote_data_source.dart';
import 'package:moamoa/features/group/data/datasources/group_remote_data_source_impl.dart';
import 'package:moamoa/features/group/data/repositories/group_repository_impl.dart';
import 'package:moamoa/features/group/domain/repositories/group_repository.dart';

import 'api_group_repository_test.dart' show StubAdapter;

void main() {
  group('초대 코드 조회 데이터 처리', () {
    late Dio dio;
    late StubAdapter adapter;
    late GroupRemoteDataSource source;
    late GroupRepository repository;

    setUp(() {
      adapter = StubAdapter();
      dio =
          Dio(
              BaseOptions(
                baseUrl: 'https://example.test/api',
                headers: {'Authorization': 'Bearer test'},
              ),
            )
            ..httpClientAdapter = adapter
            ..interceptors.add(const ApiResponseInterceptor());
      source = GroupRemoteDataSourceImpl(dio: dio);
      repository = GroupRepositoryImpl(remoteDataSource: source);
    });

    tearDown(() => dio.close());

    for (final entry in <String, String?>{
      '활성 문자열': 'A1B2C3D4',
      '빈 문자열': '',
      '명시적 null': null,
    }.entries) {
      test('${entry.key} 응답을 비활성이나 오류로 임의 변경하지 않고 전달한다', () async {
        adapter.response = {
          'success': true,
          'data': {'inviteCode': entry.value},
        };

        expect(await source.fetchInviteCode(37), entry.value);
        expect(await repository.getInviteCode(groupId: 37), entry.value);
      });
    }

    test('요청한 모임 경로와 공통 인증 헤더를 사용해 GET으로 조회한다', () async {
      adapter.response = {
        'success': true,
        'data': {'inviteCode': 'CODE'},
      };

      await repository.getInviteCode(groupId: 37);

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(
        request.uri.toString(),
        'https://example.test/api/v1/meetings/37/invite-code',
      );
      expect(request.headers['Authorization'], 'Bearer test');
      expect(request.data, isNull);
    });

    for (final entry in <String, Object?>{
      'data null': null,
      'data 목록': <Object?>[],
      'data 문자열': 'CODE',
      'data 숫자': 7,
      'inviteCode 키 누락': <String, Object?>{},
      '다른 이름의 키': {'code': 'CODE'},
      'inviteCode 숫자': {'inviteCode': 7},
      'inviteCode bool': {'inviteCode': false},
      'inviteCode 목록': {'inviteCode': <String>[]},
      'inviteCode 객체': {'inviteCode': <String, Object?>{}},
    }.entries) {
      test('${entry.key} 응답을 정상 비활성으로 취급하지 않고 조회 실패로 전달한다', () async {
        adapter.response = {'success': true, 'data': entry.value};

        await expectLater(
          source.fetchInviteCode(37),
          throwsA(
            isA<DioException>()
                .having(
                  (error) => error.type,
                  'type',
                  DioExceptionType.badResponse,
                )
                .having(
                  (error) => error.response?.statusCode,
                  'statusCode',
                  200,
                ),
          ),
        );
        await expectLater(
          repository.getInviteCode(groupId: 37),
          throwsA(
            isA<GroupFailure>().having(
              (error) => error.reason,
              'reason',
              GroupFailureReason.unavailable,
            ),
          ),
        );
      });
    }

    for (final entry in {
      401: GroupFailureReason.unauthorized,
      403: GroupFailureReason.forbidden,
      404: GroupFailureReason.notFound,
      500: GroupFailureReason.unavailable,
    }.entries) {
      test('HTTP ${entry.key} 응답을 비활성 null이 아닌 기존 오류로 전달한다', () async {
        adapter.status = entry.key;
        adapter.response = {'success': false, 'data': null};

        await expectLater(
          source.fetchInviteCode(37),
          throwsA(
            isA<DioException>().having(
              (error) => error.response?.statusCode,
              'statusCode',
              entry.key,
            ),
          ),
        );
        await expectLater(
          repository.getInviteCode(groupId: 37),
          throwsA(
            isA<GroupFailure>().having(
              (error) => error.reason,
              'reason',
              entry.value,
            ),
          ),
        );
      });
    }

    for (final entry in {
      'success 누락': {
        'data': {'inviteCode': null},
      },
      'success false': {
        'success': false,
        'data': {'inviteCode': null},
      },
    }.entries) {
      test('${entry.key} 응답을 공통 인터셉터에서 거절하고 조회 실패로 전달한다', () async {
        adapter.response = entry.value;

        await expectLater(
          repository.getInviteCode(groupId: 37),
          throwsA(isA<GroupFailure>()),
        );
      });
    }

    test('통신 실패를 정상 비활성 null로 바꾸지 않고 기존 오류로 전달한다', () async {
      dio.interceptors.insert(
        0,
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.reject(
            DioException.connectionError(
              requestOptions: options,
              reason: 'offline',
            ),
          ),
        ),
      );

      await expectLater(
        source.fetchInviteCode(37),
        throwsA(
          isA<DioException>().having(
            (error) => error.type,
            'type',
            DioExceptionType.connectionError,
          ),
        ),
      );
      await expectLater(
        repository.getInviteCode(groupId: 37),
        throwsA(
          isA<GroupFailure>().having(
            (error) => error.reason,
            'reason',
            GroupFailureReason.unavailable,
          ),
        ),
      );
      expect(adapter.requests, isEmpty);
    });
  });
}
