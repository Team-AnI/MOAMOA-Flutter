import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/settlement/data/datasources/settlement_remote_data_source_impl.dart';
import 'package:moamoa/features/settlement/data/models/submit_payment_request.dart';

import 'settlement_http_test_adapter.dart';

void main() {
  final fixture = jsonDecode(
    r'''{"success": true, "data": {"paymentId": 81, "status": "PENDING", "submittedAt": "2026-10-14T10:00:00+09:00"}, "error": null, "timestamp": "2026-10-14T10:00:00+09:00"}''',
  ) as Map<String, dynamic>;
  final request = SubmitPaymentRequest.fromJson(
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
    test('4-4: 경로·메서드·본문과 실제 응답을 유지한다', () async {
      final result = await source.submitPayment(request);
      expect(
        adapter.requests.single.uri.path,
        '/api/v1/meetings/7/settlements/40/payments/me/submissions',
      );
      expect(adapter.requests.single.method, 'POST');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer boundary-test',
      );
      expect(adapter.requests.single.data, isNull);
      expect(result.data!.status, 'PENDING');
    });
    test('4-4: 인증 실패 응답을 성공으로 바꾸지 않는다', () async {
      adapter.statusCode = 401;
      adapter.envelope = {
        'success': false,
        'data': null,
        'error': {'code': 'UNAUTHORIZED'},
      };
      await expectLater(
        source.submitPayment(request),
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
    test('4-4: 필수 구조가 없는 성공 데이터는 조용히 허용하지 않는다', () async {
      adapter.envelope = {
        'success': true,
        'data': {'unexpected': true},
      };
      await expectLater(
        source.submitPayment(request),
        throwsA(anyOf(isA<TypeError>(), isA<FormatException>())),
      );
    });
  });
}
