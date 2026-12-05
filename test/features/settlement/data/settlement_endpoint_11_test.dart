import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/settlement/data/datasources/settlement_remote_data_source_impl.dart';
import 'package:moamoa/features/settlement/data/models/settlement_edit_request.dart';

import 'settlement_http_test_adapter.dart';

void main() {
  final fixture = jsonDecode(
    r'''{"success": true, "data": {"settlementId": 40, "title": "10월 정기 모임 식비", "scheduleId": 20, "totalAmount": 48000, "memberCount": 4, "bankName": "국민은행", "accountNumber": "123456789012", "accountHolder": "김모아", "dueAt": "2026-10-20T23:59:00+09:00", "status": "IN_PROGRESS", "noticeId": 15}, "error": null, "timestamp": "2026-10-15T10:00:00+09:00"}''',
  ) as Map<String, dynamic>;
  final request = SettlementEditRequest.fromJson(
    jsonDecode(
      r'''{"meetingId": 7, "settlementId": 40, "totalAmount": 48000, "memberIds": [3, 5, 7, 9]}''',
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
    test('4-11: 경로·메서드·본문과 실제 응답을 유지한다', () async {
      final result = await source.updateSettlement(request);
      expect(
        adapter.requests.single.uri.path,
        '/api/v1/meetings/7/settlements/40',
      );
      expect(adapter.requests.single.method, 'PATCH');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer boundary-test',
      );
      final expected = jsonDecode(
        r'''{"totalAmount": 48000, "memberIds": [3, 5, 7, 9]}''',
      ) as Map<String, dynamic>;
      expect(adapter.requests.single.data, expected);
      expect(result.data!.noticeId, 15);
    });
    test('4-11: 인증 실패 응답을 성공으로 바꾸지 않는다', () async {
      adapter.statusCode = 401;
      adapter.envelope = {
        'success': false,
        'data': null,
        'error': {'code': 'UNAUTHORIZED'},
      };
      await expectLater(
        source.updateSettlement(request),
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
    test('4-11: 필수 구조가 없는 성공 데이터는 조용히 허용하지 않는다', () async {
      adapter.envelope = {
        'success': true,
        'data': {'unexpected': true},
      };
      await expectLater(
        source.updateSettlement(request),
        throwsA(anyOf(isA<TypeError>(), isA<FormatException>())),
      );
    });
    test('4-11: 일정 연결 해제는 명시적 null로 보내고 경로 식별자는 제외한다', () async {
      await source.updateSettlement(
        const SettlementEditRequest(
          meetingId: 7,
          settlementId: 40,
          unlinkSchedule: true,
        ),
      );
      expect(adapter.requests.single.data, {'scheduleId': null});
    });
  });
}
