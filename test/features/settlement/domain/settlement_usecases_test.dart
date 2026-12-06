import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/features/settlement/domain/entities/create_settlement_input.dart';
import 'package:moamoa/features/settlement/domain/entities/payment_action.dart';
import 'package:moamoa/features/settlement/domain/entities/payment_status.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_detail.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_status.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_summary.dart';
import 'package:moamoa/features/settlement/domain/usecases/approve_payment.dart';
import 'package:moamoa/features/settlement/domain/usecases/create_settlement.dart';
import 'package:moamoa/features/settlement/domain/usecases/get_settlement.dart';
import 'package:moamoa/features/settlement/domain/usecases/get_settlements.dart';
import 'package:moamoa/features/settlement/domain/usecases/reject_payment.dart';
import 'package:moamoa/features/settlement/domain/usecases/submit_payment.dart';

import '../fakes/fake_settlement_repository.dart';

CreateSettlementParams _params({
  String title = ' 회비 ',
  String amount = '1,000',
  List<int> members = const [3],
  bool missingDue = false,
  String bank = ' 국민 ',
  String account = ' 1234 ',
  String holder = ' 김모아 ',
}) => CreateSettlementParams(
  meetingId: 7,
  scheduleId: 12,
  replacesSettlementId: 39,
  title: title,
  amount: amount,
  memberIds: members,
  bankName: bank,
  accountNumber: account,
  accountHolder: holder,
  dueAt: missingDue ? null : DateTime(2026, 12, 10),
  postNotice: true,
);

void main() {
  late FakeSettlementRepository repository;
  setUp(() => repository = FakeSettlementRepository());

  group(CreateSettlement, () {
    test('정리한 제목·계좌와 쉼표 금액·선택값을 전달하고 생성 식별자를 반환한다', () async {
      CreateSettlementInput? sent;
      repository.onCreate = (input) async {
        sent = input;
        return 40;
      };

      final id = await CreateSettlementImpl(settlementRepository: repository)(
        _params(),
      );

      expect(id, 40);
      expect(
        sent,
        CreateSettlementInput(
          meetingId: 7,
          scheduleId: 12,
          replacesSettlementId: 39,
          title: '회비',
          totalAmount: 1000,
          memberIds: const [3],
          bankName: '국민',
          accountNumber: '1234',
          accountHolder: '김모아',
          dueAt: DateTime(2026, 12, 10),
          postNotice: true,
        ),
      );
    });

    final invalid = <String, CreateSettlementParams>{
      '제목 공백': _params(title: ' '),
      '제목 51자': _params(title: '가' * 51),
      '제목 UTF-16 길이 52': _params(title: '😀' * 26),
      '은행 공백': _params(bank: ' '),
      '은행 21자': _params(bank: '가' * 21),
      '계좌 공백': _params(account: ' '),
      '계좌 31자': _params(account: '1' * 31),
      '예금주 공백': _params(holder: ' '),
      '예금주 21자': _params(holder: '가' * 21),
      '0원': _params(amount: '0'),
      '음수': _params(amount: '-1'),
      '숫자 아님': _params(amount: 'abc'),
      '정수 상한 초과': _params(amount: '2147483648'),
      '대상 없음': _params(members: []),
      '중복 대상': _params(members: [3, 3]),
      '잘못된 대상': _params(members: [0]),
      '기한 없음': _params(missingDue: true),
      '총액이 인원보다 작음': _params(amount: '1', members: [3, 5]),
    };
    for (final entry in invalid.entries) {
      test('${entry.key}이면 저장소를 호출하지 않고 검증 예외가 발생한다', () async {
        var calls = 0;
        repository.onCreate = (_) async {
          calls++;
          return 40;
        };

        await expectLater(
          CreateSettlementImpl(settlementRepository: repository)(entry.value),
          throwsA(
            isA<ApiException>().having(
              (error) => error.code,
              'code',
              ApiErrorCode.validation,
            ),
          ),
        );
        expect(calls, 0);
      });
    }

    for (final amount in ['2', '2,147,483,647']) {
      test('총액 $amount 원과 입력 길이 상한을 검증한 값 그대로 저장한다', () async {
        int? saved;
        repository.onCreate = (input) async {
          saved = input.totalAmount;
          return 40;
        };

        await CreateSettlementImpl(settlementRepository: repository)(
          _params(
            title: '가' * 50,
            bank: '가' * 20,
            account: '1' * 30,
            holder: '가' * 20,
            amount: amount,
            members: [3, 5],
          ),
        );

        expect(saved, amount == '2' ? 2 : 2147483647);
      });
    }

    test('저장소가 생성에 실패하면 원래 예외를 전달한다', () async {
      const error = ApiException(code: ApiErrorCode.forbidden);
      repository.onCreate = (_) async => throw error;

      await expectLater(
        CreateSettlementImpl(settlementRepository: repository)(_params()),
        throwsA(same(error)),
      );
    });
  });

  group(GetSettlements, () {
    test('선택한 모임으로 조회하고 서버 목록의 취소 상태·순서를 유지한다', () async {
      final canceled = Settlement(
        id: 40,
        title: '취소된 정산',
        totalAmount: 1000,
        memberCount: 1,
        dueAt: DateTime(2026, 12, 10),
        createdAt: DateTime(2026, 12, 1),
        status: SettlementStatus.canceled,
      );
      final values = [
        canceled,
        canceled.copyWith(id: 41, status: SettlementStatus.inProgress),
      ];
      repository.onList = (meetingId) async {
        expect(meetingId, 7);
        return values;
      };

      expect(
        await GetSettlementsImpl(settlementRepository: repository)(
          const GetSettlementsParams(meetingId: 7),
        ),
        same(values),
      );
    });

    test('목록이 비어 있으면 빈 목록을 반환한다', () async {
      repository.onList = (_) async => [];

      expect(
        await GetSettlementsImpl(settlementRepository: repository)(
          const GetSettlementsParams(meetingId: 7),
        ),
        isEmpty,
      );
    });

    test('조회 권한이 없으면 빈 목록으로 숨기지 않고 원래 예외를 전달한다', () async {
      const error = ApiException(code: ApiErrorCode.forbidden);
      repository.onList = (_) async => throw error;

      await expectLater(
        GetSettlementsImpl(settlementRepository: repository)(
          const GetSettlementsParams(meetingId: 7),
        ),
        throwsA(same(error)),
      );
    });
  });

  group(GetSettlement, () {
    test('모임·정산 식별자로 조회하고 대상자가 아닌 구성원의 상세를 유지한다', () async {
      final value = SettlementDetail(
        id: 40,
        title: '식비',
        totalAmount: 1000,
        bankName: '국민',
        accountNumber: '1234',
        accountHolder: '김모아',
        dueAt: DateTime(2026, 12, 10),
        status: SettlementStatus.inProgress,
        summary: const SettlementSummary(
          totalCount: 1,
          unpaidCount: 1,
          pendingCount: 0,
          paidCount: 0,
          paidAmount: 0,
        ),
        payments: const [],
      );
      repository.onDetail = (meetingId, settlementId) async {
        expect((meetingId, settlementId), (7, 40));
        return value;
      };

      expect(
        await GetSettlementImpl(settlementRepository: repository)(
          const GetSettlementParams(meetingId: 7, settlementId: 40),
        ),
        same(value),
      );
    });

    test('정산이 없으면 원래 조회 예외를 전달한다', () async {
      const error = ApiException(code: ApiErrorCode.notFound);
      repository.onDetail = (_, _) async => throw error;

      await expectLater(
        GetSettlementImpl(settlementRepository: repository)(
          const GetSettlementParams(meetingId: 7, settlementId: 40),
        ),
        throwsA(same(error)),
      );
    });
  });

  group(SubmitPayment, () {
    test('모임·정산 식별자를 전달하고 서버가 반환한 확인 대기 상태를 유지한다', () async {
      final value = PaymentAction(
        paymentId: 81,
        status: PaymentStatus.pending,
        submittedAt: DateTime(2026, 12, 5),
      );
      repository.onSubmit = (meetingId, settlementId) async {
        expect((meetingId, settlementId), (7, 40));
        return value;
      };

      expect(
        await SubmitPaymentImpl(settlementRepository: repository)(
          const SubmitPaymentParams(meetingId: 7, settlementId: 40),
        ),
        same(value),
      );
    });

    test('이미 제출된 납부의 충돌 예외를 성공으로 바꾸지 않는다', () async {
      const error = ApiException(code: ApiErrorCode.conflict);
      repository.onSubmit = (_, _) async => throw error;

      await expectLater(
        SubmitPaymentImpl(settlementRepository: repository)(
          const SubmitPaymentParams(meetingId: 7, settlementId: 40),
        ),
        throwsA(same(error)),
      );
    });
  });

  group(ApprovePayment, () {
    test('모임·정산·납부 식별자를 전달하고 서버 승인 결과를 유지한다', () async {
      final value = PaymentAction(
        paymentId: 81,
        status: PaymentStatus.paid,
        confirmedAt: DateTime(2026, 12, 5),
      );
      repository.onApprove = (meetingId, settlementId, paymentId) async {
        expect((meetingId, settlementId, paymentId), (7, 40, 81));
        return value;
      };

      expect(
        await ApprovePaymentImpl(settlementRepository: repository)(
          const ApprovePaymentParams(
            meetingId: 7,
            settlementId: 40,
            paymentId: 81,
          ),
        ),
        same(value),
      );
    });

    test('승인 권한 예외를 원래대로 전달한다', () async {
      const error = ApiException(code: ApiErrorCode.forbidden);
      repository.onApprove = (_, _, _) async => throw error;

      await expectLater(
        ApprovePaymentImpl(settlementRepository: repository)(
          const ApprovePaymentParams(
            meetingId: 7,
            settlementId: 40,
            paymentId: 81,
          ),
        ),
        throwsA(same(error)),
      );
    });
  });

  group(RejectPayment, () {
    for (final reason in [null, '', '   ', ' 입금 미확인 ', '가' * 255]) {
      final label = switch (reason) {
        null => '사유 없음',
        '' => '빈 사유',
        '   ' => '공백 사유',
        ' 입금 미확인 ' => '양쪽 공백 사유',
        _ => '255자 사유',
      };
      test('$label이면 식별자와 정리한 사유를 전달하고 반려 결과를 유지한다', () async {
        const value = PaymentAction(
          paymentId: 81,
          status: PaymentStatus.unpaid,
        );
        repository.onReject = (meetingId, settlementId, paymentId, sent) async {
          expect((meetingId, settlementId, paymentId), (7, 40, 81));
          expect(sent, switch (label) {
            '양쪽 공백 사유' => '입금 미확인',
            '255자 사유' => '가' * 255,
            _ => null,
          });
          return value;
        };

        expect(
          await RejectPaymentImpl(settlementRepository: repository)(
            RejectPaymentParams(
              meetingId: 7,
              settlementId: 40,
              paymentId: 81,
              reason: reason,
            ),
          ),
          same(value),
        );
      });
    }

    test('사유가 256자이면 저장소를 호출하지 않고 검증 예외가 발생한다', () async {
      var calls = 0;
      repository.onReject = (_, _, _, _) async {
        calls++;
        return const PaymentAction(paymentId: 81, status: PaymentStatus.unpaid);
      };

      await expectLater(
        RejectPaymentImpl(settlementRepository: repository)(
          RejectPaymentParams(
            meetingId: 7,
            settlementId: 40,
            paymentId: 81,
            reason: '가' * 256,
          ),
        ),
        throwsA(
          isA<ApiException>().having(
            (error) => error.code,
            'code',
            ApiErrorCode.validation,
          ),
        ),
      );
      expect(calls, 0);
    });

    test('취소된 정산의 반려 예외를 원래대로 전달한다', () async {
      const error = ApiException(code: ApiErrorCode.unprocessableEntity);
      repository.onReject = (_, _, _, _) async => throw error;

      await expectLater(
        RejectPaymentImpl(settlementRepository: repository)(
          const RejectPaymentParams(
            meetingId: 7,
            settlementId: 40,
            paymentId: 81,
          ),
        ),
        throwsA(same(error)),
      );
    });
  });
}
