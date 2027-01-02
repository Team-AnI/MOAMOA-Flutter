import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';
import 'package:moamoa/features/group/data/datasources/group_remote_data_source_impl.dart';
import 'package:moamoa/features/group/data/repositories/group_repository_impl.dart';
import 'package:moamoa/features/group/domain/entities/current_group.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/domain/repositories/group_repository.dart';

class StubAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  Object response = {
    'success': true,
    'data': {'meetingId': 1, 'name': '러닝', 'myRole': 'ADMIN'},
  };
  int status = 200;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(response),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group(GroupRepositoryImpl, () {
    late Dio dio;
    late StubAdapter adapter;
    late GroupRepositoryImpl repository;
    setUp(() {
      adapter = StubAdapter();
      dio =
          Dio(
              BaseOptions(
                baseUrl: 'https://example.test',
                headers: {'Authorization': 'Bearer test'},
              ),
            )
            ..httpClientAdapter = adapter
            ..interceptors.add(const ApiResponseInterceptor());
      repository = GroupRepositoryImpl(
        remoteDataSource: GroupRemoteDataSourceImpl(dio: dio),
      );
    });
    tearDown(() => dio.close());

    test('목록에서 OWNER와 미확인 역할의 모임을 유지하고 권한을 구분한다', () async {
      adapter.response = {
        'success': true,
        'data': {
          'meetings': [
            {'meetingId': 1, 'name': '정상', 'myRole': 'ADMIN'},
            {'meetingId': 2, 'name': '메인 관리자 모임', 'myRole': 'OWNER'},
            {'meetingId': 3, 'name': '확장 역할', 'myRole': 'MODERATOR'},
          ],
        },
      };
      final groups = await repository.getMyGroups();
      expect(groups.map((e) => e.group.id), [1, 2, 3]);
      expect(groups[1].membership.role, MemberRole.owner);
      expect(groups[1].canManageGroup, isTrue);
      expect(groups.last.membership.role, MemberRole.unknown);
      expect(groups.last.canManageGroup, isFalse);
    });
    for (final entry in {
      401: GroupFailureReason.unauthorized,
      403: GroupFailureReason.forbidden,
      404: GroupFailureReason.notFound,
      409: GroupFailureReason.conflict,
      502: GroupFailureReason.unavailable,
    }.entries) {
      test('오류 코드 없는 HTTP ${entry.key}도 상태 코드로 분류한다', () async {
        adapter.status = entry.key;
        adapter.response = '';
        await expectLater(
          repository.joinGroup(inviteCode: 'CODE'),
          throwsA(
            isA<GroupFailure>().having((e) => e.reason, 'reason', entry.value),
          ),
        );
      });
    }
    for (final base in [
      'https://example.test',
      'https://example.test/',
      'https://example.test/api',
      'https://example.test/api/',
    ]) {
      test('$base 기준으로 API 주소의 경로 접두사와 끝 슬래시를 보존한다', () async {
        dio.options.baseUrl = base;
        final source = GroupRemoteDataSourceImpl(dio: dio);
        await source.fetchGroup(1);
        expect(
          adapter.requests.single.uri.toString(),
          base.contains('/api')
              ? 'https://example.test/api/v1/meetings/1'
              : 'https://example.test/v1/meetings/1',
        );
      });
    }

    test('목록의 생략된 소개와 구성원 수 원문을 유지한다', () async {
      adapter.response = {
        'success': true,
        'data': {
          'meetings': [
            {'meetingId': 1, 'name': '모임', 'myRole': 'MEMBER'},
          ],
        },
      };
      expect((await repository.getMyGroups()).single.group.description, isNull);
      adapter.response = {
        'success': true,
        'data': {
          'meetings': [
            {
              'meetingId': 1,
              'name': '모임',
              'myRole': 'MEMBER',
              'memberCount': -1,
            },
          ],
        },
      };
      expect((await repository.getMyGroups()).single.group.memberCount, -1);
    });

    test('초대 코드 빈 문자열은 화면이 판단하도록 그대로 전달한다', () async {
      adapter.response = {
        'success': true,
        'data': {'inviteCode': ''},
      };
      expect(await repository.getInviteCode(groupId: 1), '');
    });
    test('소수 구성원 수도 데이터를 임의로 변경하지 않고 전달한다', () async {
      adapter.response = {
        'success': true,
        'data': {
          'meetingId': 1,
          'name': '모임',
          'myRole': 'MEMBER',
          'memberCount': 1.5,
        },
      };
      expect((await repository.getGroup(1)).group.memberCount, 1.5);
    });

    test('생성은 선택 소개를 생략하고 ADMIN 응답을 사용한다', () async {
      final current = await repository.createGroup(
        const CreateGroupParams(name: '러닝', description: ''),
      );
      expect(
        adapter.requests.single.uri.toString(),
        'https://example.test/v1/meetings',
      );
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.data, {'name': '러닝'});
      expect(adapter.requests.single.headers['Authorization'], 'Bearer test');
      expect(current.group.id, 1);
      expect(current.membership.userId, isNull);
      expect(current.membership.role, MemberRole.admin);
    });

    test('목록은 data.meetings를 파싱하고 빈 목록도 허용한다', () async {
      adapter.response = {
        'success': true,
        'data': {'meetings': []},
      };
      expect(await repository.getMyGroups(), isEmpty);
      adapter.response = {
        'success': true,
        'data': {
          'meetings': [
            {
              'meetingId': 1,
              'name': '러닝',
              'memberCount': 12,
              'myRole': 'MEMBER',
            },
          ],
        },
      };
      expect(
        (await repository.getMyGroups()).single.membership.role,
        MemberRole.member,
      );
    });

    test('가입은 inviteCode를 보내고 MEMBER 응답을 사용한다', () async {
      adapter.response = {
        'success': true,
        'data': {'meetingId': 1, 'name': '러닝', 'myRole': 'MEMBER'},
      };
      expect(
        (await repository.joinGroup(inviteCode: 'ABC')).canViewInviteCode,
        isFalse,
      );
      expect(
        adapter.requests.single.uri.toString(),
        'https://example.test/v1/me/meetings',
      );
      expect(adapter.requests.single.data, {'inviteCode': 'ABC'});
    });

    test('상세 조회는 소개와 역할을 읽는다', () async {
      adapter.response = {
        'success': true,
        'data': {
          'meetingId': 1,
          'name': '러닝',
          'description': '주말',
          'myRole': 'OWNER',
        },
      };
      final current = await repository.getGroup(1);
      expect(current.group.description, '주말');
      expect(current.membership.role, MemberRole.owner);
      expect(
        adapter.requests.single.uri.toString(),
        'https://example.test/v1/meetings/1',
      );
    });

    test('모임을 생성하고 OWNER 응답이 오면 메인 관리자로 변환한다', () async {
      adapter.response = {
        'success': true,
        'data': {'meetingId': 1, 'name': '러닝', 'myRole': 'OWNER'},
      };
      final current = await repository.createGroup(
        const CreateGroupParams(name: '러닝'),
      );
      expect(current.membership.role, MemberRole.owner);
      expect(current.canManageGroup, isTrue);
    });

    test('초대 코드는 data.inviteCode를 읽는다', () async {
      adapter.response = {
        'success': true,
        'data': {'inviteCode': 'ABC'},
      };
      expect(await repository.getInviteCode(groupId: 1), 'ABC');
      expect(
        adapter.requests.single.uri.toString(),
        'https://example.test/v1/meetings/1/invite-code',
      );
    });

    for (final entry in {
      'NOT_FOUND': GroupFailureReason.notFound,
      'CONFLICT': GroupFailureReason.conflict,
      'UNAUTHORIZED': GroupFailureReason.unauthorized,
      'FORBIDDEN': GroupFailureReason.forbidden,
      'VALIDATION_ERROR': GroupFailureReason.validation,
    }.entries) {
      test('가입 오류 ${entry.key}를 도메인 오류로 변환한다', () async {
        adapter.status = entry.key == 'CONFLICT'
            ? 409
            : entry.key == 'NOT_FOUND'
            ? 404
            : 400;
        adapter.response = {
          'success': false,
          'data': null,
          'error': {'code': entry.key, 'message': '오류'},
        };
        await expectLater(
          repository.joinGroup(inviteCode: 'ABC'),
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

    test('알 수 없는 역할은 관리자 권한으로 해석하지 않는다', () async {
      adapter.response = {
        'success': true,
        'data': {'meetingId': 1, 'name': '러닝', 'myRole': 'MODERATOR'},
      };
      final current = await repository.getGroup(1);
      expect(current.membership.role, MemberRole.unknown);
      expect(current.canManageGroup, isFalse);
      expect(current.canWriteNotices, isFalse);
      expect(current.canCreateSchedules, isFalse);
      expect(current.canConfirmSchedules, isFalse);
      expect(current.canViewInviteCode, isFalse);
    });

    test('잘못된 envelope는 오류 처리한다', () async {
      adapter.response = {
        'data': {'inviteCode': 'ABC'},
      };
      await expectLater(
        repository.getInviteCode(groupId: 1),
        throwsA(isA<GroupFailure>()),
      );
    });

    test('2xx 에 success false 와 error.code 가 오면 코드별 사유로 바꾼다', () async {
      adapter.response = {
        'success': false,
        'data': null,
        'error': {'code': 'CONFLICT', 'message': '이미 참여한 모임입니다.'},
      };
      await expectLater(
        repository.getMyGroups(),
        throwsA(
          isA<GroupFailure>().having(
            (error) => error.reason,
            'reason',
            GroupFailureReason.conflict,
          ),
        ),
      );
    });

    test('인증 처리를 별도로 주입하지 않고 공통 Dio의 응답을 따른다', () async {
      dio.options.headers.remove('Authorization');
      adapter.status = 401;
      adapter.response = {
        'success': false,
        'error': {'code': 'UNAUTHORIZED'},
      };
      await expectLater(
        repository.getMyGroups(),
        throwsA(
          isA<GroupFailure>().having(
            (error) => error.reason,
            'reason',
            GroupFailureReason.unauthorized,
          ),
        ),
      );
      expect(adapter.requests, hasLength(1));
    });
  });
}
