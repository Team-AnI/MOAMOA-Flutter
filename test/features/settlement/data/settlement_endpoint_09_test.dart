import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/settlement/data/datasources/settlement_remote_data_source_impl.dart';
import 'package:moamoa/features/settlement/data/models/regular_due_update_request.dart';

import 'settlement_http_test_adapter.dart';

void main() {
  final fixture = jsonDecode(
    r'''{"success": true, "data": {"regularDuesId": 7, "title": "월 회비", "amount": 15000, "cycleType": "MONTHLY", "cycleDay": "10", "sendTime": "09:00", "dueDays": 7, "bankName": "국민은행", "accountNumber": "123456789012", "accountHolder": "김모아", "isActive": false, "postNotice": false, "currentSettlementApplied": null}, "error": null, "timestamp": "2026-10-14T10:00:00+09:00"}''',
  ) as Map<String, dynamic>;
  final request = RegularDueUpdateRequest.fromJson(
    jsonDecode(
      r'''{"meetingId": 7, "regularDuesId": 7, "amount": 15000, "isActive": false}''',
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
    test('4-9: 경로·메서드·본문과 실제 응답을 유지한다', () async {
      final result = await source.updateRegularDue(request);
      expect(
        adapter.requests.single.uri.path,
        '/api/v1/meetings/7/regular-dues/7',
      );
      expect(adapter.requests.single.method, 'PATCH');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer boundary-test',
      );
      final expected = jsonDecode(
        r'''{"amount": 15000, "isActive": false}''',
      ) as Map<String, dynamic>;
      expect(adapter.requests.single.data, expected);
      expect(result.data!.regularDuesId, 7);
    });
    test('4-9: 인증 실패 응답을 성공으로 바꾸지 않는다', () async {
      adapter.statusCode = 401;
      adapter.envelope = {
        'success': false,
        'data': null,
        'error': {'code': 'UNAUTHORIZED'},
      };
      await expectLater(
        source.updateRegularDue(request),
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
    test('4-9: 필수 구조가 없는 성공 데이터는 조용히 허용하지 않는다', () async {
      adapter.envelope = {
        'success': true,
        'data': {'unexpected': true},
      };
      await expectLater(
        source.updateRegularDue(request),
        throwsA(anyOf(isA<TypeError>(), isA<FormatException>())),
      );
    });
    test('4-9: false와0은 보내고 null 항목은 생략한다', () async {
      await source.updateRegularDue(
        const RegularDueUpdateRequest(
          meetingId: 7,
          regularDuesId: 7,
          isActive: false,
          postNotice: false,
          dueDays: 0,
        ),
      );
      expect(adapter.requests.single.data, {
        'isActive': false,
        'postNotice': false,
        'dueDays': 0,
      });
    });
    test('4-9: 이번 회차 반영 true/false/null을 그대로 읽는다', () async {
      for (final flag in [true, false, null]) {
        final data = Map<String, dynamic>.from(fixture['data'] as Map)
          ..['currentSettlementApplied'] = flag;
        adapter.envelope = {'success': true, 'data': data};
        expect(
          (await source.updateRegularDue(request))
              .data!
              .currentSettlementApplied,
          flag,
        );
      }
    });
  });
}
