import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';
import 'package:moamoa/features/settlement/data/datasources/settlement_remote_data_source_impl.dart';
import 'package:moamoa/features/settlement/data/models/create_settlement_request.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter({required this.statusCode, required this.body});

  final int statusCode;
  final String body;
  RequestOptions? request;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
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
  late Dio dio;
  late _StubAdapter adapter;
  late SettlementRemoteDataSourceImpl dataSource;

  final request = CreateSettlementRequest(
    meetingId: 7,
    title: 'QA 정산',
    totalAmount: 45000,
    memberIds: [3, 5, 7],
    bankName: 'QA 은행',
    accountNumber: '1234567890',
    accountHolder: 'QA 사용자',
    dueAt: DateTime.parse('2026-12-31T23:59:00+09:00'),
  );
  final responseData = <String, dynamic>{
    'settlementId': 40,
    'title': 'QA 정산',
    'totalAmount': 45000,
    'memberCount': 3,
    'status': 'IN_PROGRESS',
    'noticeId': null,
  };

  void respond({required int statusCode, required Object? data}) {
    adapter = _StubAdapter(
      statusCode: statusCode,
      body: jsonEncode({
        'success': statusCode < 400,
        'data': data,
        'error': statusCode >= 400
            ? {'code': 'TEST_ERROR', 'message': '서버 오류'}
            : null,
      }),
    );
    dio = Dio()
      ..httpClientAdapter = adapter
      ..interceptors.add(const ApiResponseInterceptor());
    dataSource = SettlementRemoteDataSourceImpl(dio: dio);
  }

  tearDown(() => dio.close(force: true));

  group('4-1 정산 생성', () {
    test('모임 경로에 필수 본문을 POST하고 공통 응답의 정산 ID를 반환한다', () async {
      respond(statusCode: 201, data: responseData);

      final result = await dataSource.createSettlement(request);

      expect(adapter.calls, 1);
      expect(adapter.request!.method, 'POST');
      expect(adapter.request!.path, '/v1/meetings/7/settlements');
      expect(adapter.request!.data, {
        'title': 'QA 정산',
        'totalAmount': 45000,
        'memberIds': [3, 5, 7],
        'bankName': 'QA 은행',
        'accountNumber': '1234567890',
        'accountHolder': 'QA 사용자',
        'dueAt': '2026-12-31T14:59:00.000Z',
        'postNotice': false,
      });
      expect(result, 40);
    });

    test('연결 일정·대체 정산·공지 등록 옵션을 요청에 포함한다', () async {
      respond(statusCode: 201, data: {...responseData, 'noticeId': 12});

      final result = await dataSource.createSettlement(
        request.copyWith(
          scheduleId: 20,
          replacesSettlementId: 18,
          postNotice: true,
        ),
      );

      final body = adapter.request!.data as Map<String, dynamic>;
      expect(body['scheduleId'], 20);
      expect(body['replacesSettlementId'], 18);
      expect(body['postNotice'], isTrue);
      expect(body.containsKey('meetingId'), isFalse);
      expect(result, 40);
    });

    test('선택한 모임 ID만 요청 경로에 사용하고 본문에서는 제외한다', () async {
      respond(statusCode: 201, data: responseData);

      await dataSource.createSettlement(request.copyWith(meetingId: 37));

      expect(adapter.request!.path, '/v1/meetings/37/settlements');
      expect((adapter.request!.data as Map).containsKey('meetingId'), isFalse);
    });

    test('제목·상태가 빠지고 정산 ID만 있어도 생성 성공으로 처리한다', () async {
      respond(statusCode: 201, data: {'settlementId': 40});

      final settlementId = await dataSource.createSettlement(request);

      expect(settlementId, 40);
      expect(adapter.calls, 1);
    });

    test('정산 ID 외의 필드 형식이 달라도 생성된 정산 ID를 반환한다', () async {
      respond(
        statusCode: 201,
        data: {...responseData, 'title': 123, 'status': null, 'noticeId': '12'},
      );

      final settlementId = await dataSource.createSettlement(request);

      expect(settlementId, 40);
      expect(adapter.calls, 1);
    });

    for (final status in [400, 401, 403, 404, 422]) {
      test('$status 응답은 추가 요청이나 도메인 변환 없이 HTTP 실패로 전달한다', () async {
        respond(statusCode: status, data: null);

        await expectLater(
          dataSource.createSettlement(request),
          throwsA(
            isA<DioException>()
                .having(
                  (error) => error.response?.statusCode,
                  'statusCode',
                  status,
                )
                .having(
                  (error) => error.response?.data['error']['code'],
                  'serverErrorCode',
                  'TEST_ERROR',
                ),
          ),
        );
        expect(adapter.calls, 1);
      });
    }

    final brokenData = <String, Object?>{
      'data 없음': null,
      '식별자 누락': {...responseData}..remove('settlementId'),
      '문자열 식별자': {...responseData, 'settlementId': '40'},
      '소수 식별자': {...responseData, 'settlementId': 40.5},
    };
    for (final entry in brokenData.entries) {
      test('${entry.key} 응답은 성공 결과 대신 응답 해석 실패로 전달한다', () async {
        respond(statusCode: 201, data: entry.value);

        await expectLater(
          dataSource.createSettlement(request),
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
                  201,
                ),
          ),
        );
        expect(adapter.calls, 1);
      });
    }
  });
}
