import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_edit_input.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_type.dart';
import 'package:moamoa/features/settlement/domain/usecases/cancel_settlement.dart';
import 'package:moamoa/features/settlement/domain/usecases/refund_payment.dart';
import 'package:moamoa/features/settlement/domain/usecases/update_settlement.dart';

import '../fakes/fake_settlement_repository.dart';

UpdateSettlementParams _params(
  SettlementEditInput changes, {
  SettlementType type = SettlementType.general,
}) => UpdateSettlementParams(
  meetingId: 7,
  settlementId: 40,
  memberCount: 1,
  currentTotalAmount: 1,
  changes: changes,
  settlementType: type,
);

void main() {
  late FakeSettlementRepository repo;
  setUp(() => repo = FakeSettlementRepository());
  group(UpdateSettlement, () {
    test('부분 수정값만 보내고 검증 문맥의 기존 금액은 추가하지 않는다', () async {
      const change = SettlementEditInput(title: '변경 이름', unlinkSchedule: true);
      repo.onUpdate = (meeting, id, input) async {
        expect((meeting, id), (7, 40));
        expect(input, same(change));
        expect(input.totalAmount, isNull);
        expect(input.memberIds, isNull);
      };
      await UpdateSettlementImpl(settlementRepository: repo)(_params(change));
    });
    test('일반 정산 대상만 늘려 기존 총액보다 인원이 많아지면 요청하지 않는다', () async {
      var calls = 0;
      repo.onUpdate = (_, _, _) async {
        calls++;
      };
      await expectLater(
        UpdateSettlementImpl(settlementRepository: repo)(
          _params(const SettlementEditInput(memberIds: [3, 5])),
        ),
        throwsA(isA<ApiException>()),
      );
      expect(calls, 0);
    });
    test('회차 정산의 대상 증가는 기존 총액으로 거부하지 않고 서버에 전달한다', () async {
      var calls = 0;
      repo.onUpdate = (_, _, input) async {
        calls++;
        expect(input.memberIds, [3, 5]);
        expect(input.totalAmount, isNull);
      };
      await UpdateSettlementImpl(settlementRepository: repo)(
        _params(
          const SettlementEditInput(memberIds: [3, 5]),
          type: SettlementType.regularDues,
        ),
      );
      expect(calls, 1);
    });
    test('회차 정산 총액을 직접 바꾸면 요청하지 않고 검증 예외가 발생한다', () async {
      var calls = 0;
      repo.onUpdate = (_, _, _) async {
        calls++;
      };
      await expectLater(
        UpdateSettlementImpl(settlementRepository: repo)(
          _params(
            const SettlementEditInput(totalAmount: 1000),
            type: SettlementType.regularDues,
          ),
        ),
        throwsA(isA<ApiException>()),
      );
      expect(calls, 0);
    });
    for (final ids in [
      <int>[],
      [0],
      [3, 3],
    ]) {
      test('잘못된 대상 $ids 는 저장소를 호출하지 않는다', () async {
        var calls = 0;
        repo.onUpdate = (_, _, _) async {
          calls++;
        };
        await expectLater(
          UpdateSettlementImpl(settlementRepository: repo)(
            _params(
              SettlementEditInput(memberIds: ids),
              type: SettlementType.regularDues,
            ),
          ),
          throwsA(isA<ApiException>()),
        );
        expect(calls, 0);
      });
    }
    for (final code in [
      ApiErrorCode.conflict,
      ApiErrorCode.unprocessableEntity,
    ]) {
      test('서버 $code 예외는 클라이언트 성공으로 바꾸지 않는다', () async {
        final error = ApiException(code: code);
        repo.onUpdate = (_, _, _) async => throw error;
        await expectLater(
          UpdateSettlementImpl(settlementRepository: repo)(
            _params(const SettlementEditInput(bankName: '국민')),
          ),
          throwsA(same(error)),
        );
      });
    }
  });
  group(CancelSettlement, () {
    test('취소 식별자와 정리한 사유를 전달한다', () async {
      repo.onCancel = (meeting, id, reason) async {
        expect((meeting, id, reason), (7, 40, '중복 청구'));
      };
      await CancelSettlementImpl(settlementRepository: repo)(
        const CancelSettlementParams(
          meetingId: 7,
          settlementId: 40,
          reason: ' 중복 청구 ',
        ),
      );
    });
    test('사유 256자는 저장소를 호출하지 않고 검증 예외가 발생한다', () async {
      var calls = 0;
      repo.onCancel = (_, _, _) async {
        calls++;
      };
      await expectLater(
        CancelSettlementImpl(settlementRepository: repo)(
          CancelSettlementParams(
            meetingId: 7,
            settlementId: 40,
            reason: '가' * 256,
          ),
        ),
        throwsA(isA<ApiException>()),
      );
      expect(calls, 0);
    });
  });
  group(RefundPayment, () {
    test('모임·정산·납부 식별자를 전달한다', () async {
      repo.onRefund = (meeting, id, payment) async {
        expect((meeting, id, payment), (7, 40, 81));
      };
      await RefundPaymentImpl(settlementRepository: repo)(
        const RefundPaymentParams(
          meetingId: 7,
          settlementId: 40,
          paymentId: 81,
        ),
      );
    });
    test('서버가 허용하지 않는 환불의 원래 예외를 유지한다', () async {
      const error = ApiException(code: ApiErrorCode.unprocessableEntity);
      repo.onRefund = (_, _, _) async => throw error;
      await expectLater(
        RefundPaymentImpl(settlementRepository: repo)(
          const RefundPaymentParams(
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
