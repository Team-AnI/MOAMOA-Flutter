import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/settlement/data/datasources/settlement_remote_data_source_impl.dart';
import 'package:moamoa/features/settlement/data/models/settlement_create_request.dart';

import 'settlement_http_test_adapter.dart';

void main() {
  final fixture = jsonDecode(
    r'''{"success": true, "data": {"settlementId": 40, "title": "10월 정기 모임 식비", "totalAmount": 45000, "memberCount": 3, "status": "IN_PROGRESS", "noticeId": 12}, "error": null, "timestamp": "2026-10-14T10:00:00+09:00"}''',
  ) as Map<String, dynamic>;
  final request = SettlementCreateRequest.fromJson(
    jsonDecode(
      r'''{"meetingId": 7, "scheduleId": 20, "title": "10월 정기 모임 식비", "totalAmount": 45000, "memberIds": [3, 5, 7], "bankName": "국민은행", "accountNumber": "123456789012", "accountHolder": "김모아", "dueAt": "2026-10-20T23:59:00+09:00", "postNotice": true}''',
    ) as Map<String, dynamic>,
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
    test('4-1: 경로·메서드·본문과 실제 응답을 유지한다', () async {
      final result = await source.createSettlement(request);
      expect(
        adapter.requests.single.uri.path,
        '/api/v1/meetings/7/settlements',
      );
      expect(adapter.requests.single.method, 'POST');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer boundary-test',
      );
      final expected = jsonDecode(
        r'''{"scheduleId": 20, "title": "10월 정기 모임 식비", "totalAmount": 45000, "memberIds": [3, 5, 7], "bankName": "국민은행", "accountNumber": "123456789012", "accountHolder": "김모아", "dueAt": "2026-10-20T23:59:00+09:00", "postNotice": true}''',
      ) as Map<String, dynamic>;
      expected['dueAt'] = DateTime.parse(expected['dueAt'] as String)
          .toIso8601String();
      expect(adapter.requests.single.data, expected);
      expect(result.data!.settlementId, 40);
    });
    test('4-1: 인증 실패 응답을 성공으로 바꾸지 않는다', () async {
      adapter.statusCode = 401;
      adapter.envelope = {
        'success': false,
        'data': null,
        'error': {'code': 'UNAUTHORIZED'},
      };
      await expectLater(
        source.createSettlement(request),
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
    test('4-1: 필수 구조가 없는 성공 데이터는 조용히 허용하지 않는다', () async {
      adapter.envelope = {
        'success': true,
        'data': {'unexpected': true},
      };
      await expectLater(
        source.createSettlement(request),
        throwsA(anyOf(isA<TypeError>(), isA<FormatException>())),
      );
    });
  });
}
