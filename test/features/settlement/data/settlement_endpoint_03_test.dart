import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/settlement/data/datasources/settlement_remote_data_source_impl.dart';
import 'package:moamoa/features/settlement/data/models/settlement_detail_api_request.dart';
import 'package:moamoa/features/settlement/data/models/settlement_detail_model.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_type.dart';

import 'settlement_http_test_adapter.dart';

void main() {
  final fixture = jsonDecode(
    r'''{"success": true, "data": {"settlementId": 40, "title": "10월 정기 모임 식비", "scheduleId": 20, "scheduleTitle": "10월 정기 모임", "scheduleStartAt": "2026-10-11T19:00:00+09:00", "totalAmount": 45000, "bankName": "국민은행", "accountNumber": "123456789012", "accountHolder": "김모아", "dueAt": "2026-10-20T23:59:00+09:00", "status": "IN_PROGRESS", "noticeId": 12, "canceledAt": null, "cancelReason": null, "replacesSettlementId": null, "replacedBySettlementId": null, "myPayment": {"paymentId": 81, "amount": 15000, "status": "UNPAID"}, "summary": {"totalCount": 3, "unpaidCount": 2, "pendingCount": 1, "paidCount": 0, "refundedCount": 0, "paidAmount": 0}, "payments": [{"paymentId": 81, "memberId": 3, "userName": "김모아", "amount": 15000, "status": "UNPAID", "submittedAt": null, "refundedAt": null}], "settlementType": "GENERAL"}, "error": null, "timestamp": "2026-10-14T10:00:00+09:00"}''',
  ) as Map<String, dynamic>;
  final request = SettlementDetailApiRequest.fromJson(
    jsonDecode(r'''{"meetingId": 7, "settlementId": 40}''')
        as Map<String, dynamic>,
  );
  late SettlementHttpTestAdapter adapter;
  late Dio dio;
  late SettlementRemoteDataSourceImpl source;
  setUp(() {
    adapter = SettlementHttpTestAdapter(fixture);
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://example.invalid/api',
        headers: {'Authorization': 'Bearer boundary-test'},
      ),
    )..httpClientAdapter = adapter;
    source = SettlementRemoteDataSourceImpl(dio: dio);
  });
  tearDown(() => dio.close(force: true));
  group(SettlementRemoteDataSourceImpl, () {
    test('4-3: 경로·메서드·본문과 실제 응답을 유지한다', () async {
      final result = await source.getSettlement(request);
      expect(
        adapter.requests.single.uri.path,
        '/api/v1/meetings/7/settlements/40',
      );
      expect(adapter.requests.single.method, 'GET');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer boundary-test',
      );
      expect(adapter.requests.single.data, isNull);
      expect(result.data!.settlementId, 40);
    });
    test('4-3: 인증 실패 응답을 성공으로 바꾸지 않는다', () async {
      adapter.statusCode = 401;
      adapter.envelope = {
        'success': false,
        'data': null,
        'error': {'code': 'UNAUTHORIZED'},
      };
      await expectLater(
        source.getSettlement(request),
        throwsA(
          isA<DioException>()
              .having((e) => e.response?.statusCode, 'status', 401)
              .having(
                (e) => e.response?.data['error']['code'],
                'code',
                'UNAUTHORIZED',
              ),
        ),
      );
    });
    test('4-3: 필수 구조가 없는 성공 데이터는 조용히 허용하지 않는다', () async {
      adapter.envelope = {
        'success': true,
        'data': {'unexpected': true},
      };
      await expectLater(
        source.getSettlement(request),
        throwsA(anyOf(isA<TypeError>(), isA<FormatException>())),
      );
    });
    test('4-3: 구성원 응답의 payments null과 회차 종류를 보존한다', () async {
      final data = Map<String, dynamic>.from(fixture['data'] as Map);
      data['payments'] = null;
      data['myPayment'] = null;
      data['settlementType'] = 'REGULAR_DUES';
      adapter.envelope = {'success': true, 'data': data};
      final value = (await source.getSettlement(request)).data!.toEntity();
      expect(value.payments, isEmpty);
      expect(value.myPayment, isNull);
      expect(value.settlementType, SettlementType.regularDues);
    });
    test('4-3: 종류가 없으면 일반 정산으로 추정하지 않는다', () async {
      final data = Map<String, dynamic>.from(fixture['data'] as Map)
        ..remove('settlementType');
      adapter.envelope = {'success': true, 'data': data};
      expect(
        (await source.getSettlement(request)).data!.toEntity().settlementType,
        SettlementType.unknown,
      );
    });
  });
}
