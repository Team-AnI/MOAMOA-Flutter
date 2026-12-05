import 'package:moamoa/features/settlement/domain/entities/current_settlement_application.dart';

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/core/network/dio_provider.dart';
import 'package:moamoa/features/settlement/domain/entities/create_settlement_input.dart';
import 'package:moamoa/features/settlement/domain/entities/dues_cycle.dart';
import 'package:moamoa/features/settlement/domain/entities/regular_due_input.dart';
import 'package:moamoa/features/settlement/domain/entities/regular_due_update.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_edit_input.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_type.dart';
import 'package:moamoa/features/settlement/presentation/providers/settlement_repository_provider.dart';

import 'settlement_http_test_adapter.dart';

void main() {
  final fixtures = jsonDecode(
    r'''{"1": {"success": true, "data": {"settlementId": 40, "title": "10월 정기 모임 식비", "totalAmount": 45000, "memberCount": 3, "status": "IN_PROGRESS", "noticeId": 12}, "error": null, "timestamp": "2026-10-14T10:00:00+09:00"}, "2": {"success": true, "data": {"settlements": [{"settlementId": 40, "title": "10월 정기 모임 식비", "scheduleId": 20, "totalAmount": 45000, "memberCount": 3, "dueAt": "2026-10-20T23:59:00+09:00", "createdAt": "2026-10-14T10:00:00+09:00", "status": "IN_PROGRESS", "canceledAt": null, "myAmount": 15000, "myPaymentStatus": "UNPAID", "myConfirmedAt": null}]}, "error": null, "timestamp": "2026-10-14T10:00:00+09:00"}, "3": {"success": true, "data": {"settlementId": 40, "title": "10월 정기 모임 식비", "scheduleId": 20, "scheduleTitle": "10월 정기 모임", "scheduleStartAt": "2026-10-11T19:00:00+09:00", "totalAmount": 45000, "bankName": "국민은행", "accountNumber": "123456789012", "accountHolder": "김모아", "dueAt": "2026-10-20T23:59:00+09:00", "status": "IN_PROGRESS", "noticeId": 12, "canceledAt": null, "cancelReason": null, "replacesSettlementId": null, "replacedBySettlementId": null, "myPayment": {"paymentId": 81, "amount": 15000, "status": "UNPAID"}, "summary": {"totalCount": 3, "unpaidCount": 2, "pendingCount": 1, "paidCount": 0, "refundedCount": 0, "paidAmount": 0}, "payments": [{"paymentId": 81, "memberId": 3, "userName": "김모아", "amount": 15000, "status": "UNPAID", "submittedAt": null, "refundedAt": null}], "settlementType": "GENERAL"}, "error": null, "timestamp": "2026-10-14T10:00:00+09:00"}, "4": {"success": true, "data": {"paymentId": 81, "status": "PENDING", "submittedAt": "2026-10-14T10:00:00+09:00"}, "error": null, "timestamp": "2026-10-14T10:00:00+09:00"}, "5": {"success": true, "data": {"paymentId": 81, "status": "PAID", "confirmedAt": "2026-10-14T10:00:00+09:00"}, "error": null, "timestamp": "2026-10-14T10:00:00+09:00"}, "6": {"success": true, "data": {"paymentId": 81, "status": "UNPAID", "rejectionReason": "입금 내역을 확인할 수 없습니다."}, "error": null, "timestamp": "2026-10-14T10:00:00+09:00"}, "7": {"success": true, "data": {"regularDuesId": 7, "title": "월 회비", "isActive": true, "currentPeriodBilled": false}, "error": null, "timestamp": "2026-10-14T10:00:00+09:00"}, "8": {"success": true, "data": {"regularDues": [{"regularDuesId": 7, "title": "월 회비", "amount": 10000, "cycleType": "MONTHLY", "cycleDay": "10", "sendTime": "09:00", "dueDays": 7, "bankName": "국민은행", "accountNumber": "123456789012", "accountHolder": "김모아", "isActive": true, "postNotice": false}]}, "error": null, "timestamp": "2026-10-14T10:00:00+09:00"}, "9": {"success": true, "data": {"regularDuesId": 7, "title": "월 회비", "amount": 15000, "cycleType": "MONTHLY", "cycleDay": "10", "sendTime": "09:00", "dueDays": 7, "bankName": "국민은행", "accountNumber": "123456789012", "accountHolder": "김모아", "isActive": false, "postNotice": false, "currentSettlementApplied": null}, "error": null, "timestamp": "2026-10-14T10:00:00+09:00"}, "10": {"success": true, "data": {"regularDuesId": 7}, "error": null, "timestamp": "2026-10-14T10:00:00+09:00"}, "11": {"success": true, "data": {"settlementId": 40, "title": "10월 정기 모임 식비", "scheduleId": 20, "totalAmount": 48000, "memberCount": 4, "bankName": "국민은행", "accountNumber": "123456789012", "accountHolder": "김모아", "dueAt": "2026-10-20T23:59:00+09:00", "status": "IN_PROGRESS", "noticeId": 15}, "error": null, "timestamp": "2026-10-15T10:00:00+09:00"}, "12": {"success": true, "data": {"settlementId": 40, "status": "CANCELED", "canceledAt": "2026-10-15T10:00:00+09:00", "cancelReason": "금액 입력 오류", "noticeId": 16}, "error": null, "timestamp": "2026-10-15T10:00:00+09:00"}, "13": {"success": true, "data": {"paymentId": 81, "status": "REFUNDED", "refundedAt": "2026-10-16T10:00:00+09:00"}, "error": null, "timestamp": "2026-10-16T10:00:00+09:00"}}''',
  ) as Map<String, dynamic>;
  late Dio dio;
  late ProviderContainer container;
  late SettlementHttpTestAdapter adapter;
  setUp(() {
    adapter = SettlementHttpTestAdapter(
      Map<String, dynamic>.from(fixtures['1'] as Map),
    );
    dio = Dio(BaseOptions(baseUrl: 'https://example.invalid/api'))
      ..httpClientAdapter = adapter;
    container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
  });
  tearDown(() {
    container.dispose();
    dio.close(force: true);
  });
  group('settlementRepositoryProvider', () {
    test('생성 입력을 공통 Dio에 전달하고 정산 식별자를 반환한다', () async {
      final repo = container.read(settlementRepositoryProvider);
      final id = await repo.createSettlement(
        input: CreateSettlementInput(
          meetingId: 7,
          title: '식비',
          totalAmount: 45000,
          memberIds: const [3, 5, 7],
          bankName: '국민',
          accountNumber: '1234',
          accountHolder: '김모아',
          dueAt: DateTime.utc(2026, 12, 10),
        ),
      );
      expect(id, 40);
      expect(
        adapter.requests.single.uri.path,
        '/api/v1/meetings/7/settlements',
      );
      expect(adapter.requests.single.data['dueAt'], '2026-12-10T00:00:00.000Z');
    });
    test('조회 결과를 도메인 목록·상세·회비 값으로 변환한다', () async {
      final repo = container.read(settlementRepositoryProvider);
      adapter.envelope = Map<String, dynamic>.from(fixtures['2'] as Map);
      expect((await repo.getSettlements(meetingId: 7)).single.id, 40);
      adapter.envelope = Map<String, dynamic>.from(fixtures['3'] as Map);
      expect(
        (await repo.getSettlement(
          meetingId: 7,
          settlementId: 40,
        )).settlementType,
        SettlementType.general,
      );
      adapter.envelope = Map<String, dynamic>.from(fixtures['8'] as Map);
      expect(
        (await repo.getRegularDues(meetingId: 7)).single.cycle,
        DuesCycle.monthly,
      );
    });
    test('납부 제출·승인·반려·환불의 전용 요청 식별자를 연결한다', () async {
      final repo = container.read(settlementRepositoryProvider);
      adapter.envelope = Map<String, dynamic>.from(fixtures['4'] as Map);
      expect(
        (await repo.submitPayment(meetingId: 7, settlementId: 40)).paymentId,
        81,
      );
      adapter.envelope = Map<String, dynamic>.from(fixtures['5'] as Map);
      expect(
        (await repo.approvePayment(
          meetingId: 7,
          settlementId: 40,
          paymentId: 81,
        )).confirmedAt,
        isNotNull,
      );
      adapter.envelope = Map<String, dynamic>.from(fixtures['6'] as Map);
      expect(
        (await repo.rejectPayment(
          meetingId: 7,
          settlementId: 40,
          paymentId: 81,
          reason: '미확인',
        )).rejectionReason,
        isNotEmpty,
      );
      adapter.envelope = Map<String, dynamic>.from(fixtures['13'] as Map);
      await repo.refundPayment(meetingId: 7, settlementId: 40, paymentId: 81);
      expect(adapter.requests.last.uri.path, endsWith('/payments/81/refund'));
    });
    test('회비 생성은 요청 여부로 실제 청구 결과를 추정하지 않는다', () async {
      final repo = container.read(settlementRepositoryProvider);
      adapter.envelope = Map<String, dynamic>.from(fixtures['7'] as Map);
      final result = await repo.createRegularDue(
        meetingId: 7,
        input: const RegularDueInput(
          title: '회비',
          amount: 10000,
          cycle: DuesCycle.monthly,
          cycleDay: 'LAST',
          sendTime: '09:00',
          dueDays: 0,
          bankName: '국민',
          accountNumber: '1234',
          accountHolder: '김모아',
          postNotice: false,
          billCurrentPeriod: true,
        ),
      );
      expect(adapter.requests.single.data['billCurrentPeriod'], isTrue);
      expect(result.id, 7);
      expect(result.currentPeriodBilled, isFalse);
    });
    test('회비 변경의 false·0과 이번 회차 반영 결과를 유지한다', () async {
      final repo = container.read(settlementRepositoryProvider);
      final data = Map<String, dynamic>.from(
        (fixtures['9'] as Map)['data'] as Map,
      );
      for (final flag in [true, false, null]) {
        adapter.envelope = {
          'success': true,
          'data': {...data, 'currentSettlementApplied': flag},
        };
        expect(
          await repo.updateRegularDue(
            meetingId: 7,
            regularDuesId: 7,
            changes: const RegularDueUpdate(
              dueDays: 0,
              isActive: false,
              postNotice: false,
              applyToCurrentSettlement: true,
            ),
          ),
          switch (flag) {
            true => CurrentSettlementApplication.applied,
            false => CurrentSettlementApplication.notApplied,
            null => CurrentSettlementApplication.unknown,
          },
        );
      }
      expect(adapter.requests.last.data, {
        'dueDays': 0,
        'isActive': false,
        'postNotice': false,
        'applyToCurrentSettlement': true,
      });
    });
    test('미요청을 서버의 반영 응답과 구분한다', () async {
      final repo = container.read(settlementRepositoryProvider);
      final data = Map<String, dynamic>.from(
        (fixtures['9'] as Map)['data'] as Map,
      );
      adapter.envelope = {
        'success': true,
        'data': {...data, 'currentSettlementApplied': true},
      };
      final result = await repo.updateRegularDue(
        meetingId: 7,
        regularDuesId: 7,
        changes: const RegularDueUpdate(title: '다음 회차 제목'),
      );
      expect(result, CurrentSettlementApplication.notRequested);
      expect(
        adapter.requests.single.data.containsKey('applyToCurrentSettlement'),
        isFalse,
      );
    });
    test('정산 변경은 변경 필드만 보내고 취소·회비 삭제도 연결한다', () async {
      final repo = container.read(settlementRepositoryProvider);
      adapter.envelope = Map<String, dynamic>.from(fixtures['11'] as Map);
      await repo.updateSettlement(
        meetingId: 7,
        settlementId: 40,
        input: const SettlementEditInput(title: '변경', unlinkSchedule: true),
      );
      expect(adapter.requests.last.data, {'title': '변경', 'scheduleId': null});
      adapter.envelope = Map<String, dynamic>.from(fixtures['12'] as Map);
      await repo.cancelSettlement(meetingId: 7, settlementId: 40, reason: '중복');
      expect(adapter.requests.last.data, {'reason': '중복'});
      adapter.envelope = Map<String, dynamic>.from(fixtures['10'] as Map);
      await repo.deleteRegularDue(meetingId: 7, regularDuesId: 7);
      expect(adapter.requests.last.uri.path, endsWith('/regular-dues/7'));
    });
    test('공통 Dio의 실패 code·message를 공통 예외로 변환한다', () async {
      adapter.statusCode = 403;
      adapter.envelope = {
        'success': false,
        'data': null,
        'error': {'code': 'FORBIDDEN', 'message': '권한 없음'},
      };
      await expectLater(
        container
            .read(settlementRepositoryProvider)
            .getSettlements(meetingId: 7),
        throwsA(
          isA<ApiException>()
              .having((e) => e.code, 'code', ApiErrorCode.forbidden)
              .having((e) => e.message, 'message', '권한 없음'),
        ),
      );
    });
    test('손상된 식별자·성공 데이터 누락을 공통 디코딩 오류로 변환한다', () async {
      final repo = container.read(settlementRepositoryProvider);
      final data = Map<String, dynamic>.from(
        (fixtures['3'] as Map)['data'] as Map,
      )..['settlementId'] = 40.5;
      adapter.envelope = {'success': true, 'data': data};
      await expectLater(
        repo.getSettlement(meetingId: 7, settlementId: 40),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            ApiErrorCode.unknown,
          ),
        ),
      );
      adapter.envelope = {'success': true, 'data': null};
      await expectLater(
        repo.getSettlement(meetingId: 7, settlementId: 40),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            ApiErrorCode.unknown,
          ),
        ),
      );
    });
    test('표시용 구성원 수가 음수여도 CRUD에서 업무 실패로 만들지 않는다', () async {
      final data = Map<String, dynamic>.from(
        (fixtures['2'] as Map)['data'] as Map,
      );
      final item = Map<String, dynamic>.from(
        (data['settlements'] as List).single as Map,
      )..['memberCount'] = -1;
      adapter.envelope = {
        'success': true,
        'data': {
          'settlements': [item],
        },
      };
      expect(
        (await container
                .read(settlementRepositoryProvider)
                .getSettlements(meetingId: 7))
            .single
            .memberCount,
        -1,
      );
    });
  });
}
