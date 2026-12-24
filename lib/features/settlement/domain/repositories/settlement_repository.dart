import '../entities/create_settlement_input.dart';
import '../entities/created_regular_due.dart';
import '../entities/current_settlement_application.dart';
import '../entities/payment_action.dart';
import '../entities/regular_due.dart';
import '../entities/regular_due_input.dart';
import '../entities/regular_due_update.dart';
import '../entities/settlement.dart';
import '../entities/settlement_detail.dart';
import '../entities/settlement_edit_input.dart';

/// 정산·회비 조회와 명령의 계약입니다.
///
/// 모든 메서드의 요청 실패는 `core/domain/app_failure.dart`의 공통 `AppFailure`로
/// 전달합니다. 실패 종류와 서버 메시지·항목별 오류는 공통 오류 계약을 따릅니다.
/// 오류 변환은 Repository 구현체가 담당하며, 이 인터페이스는 HTTP 호출이나
/// 화면 표시 판단을 포함하지 않습니다.
abstract interface class SettlementRepository {
  Future<int> createSettlement({required CreateSettlementInput input});
  Future<List<Settlement>> getSettlements({required int meetingId});
  Future<SettlementDetail> getSettlement({
    required int meetingId,
    required int settlementId,
  });
  Future<PaymentAction> submitPayment({
    required int meetingId,
    required int settlementId,
  });
  Future<PaymentAction> approvePayment({
    required int meetingId,
    required int settlementId,
    required int paymentId,
  });
  Future<PaymentAction> rejectPayment({
    required int meetingId,
    required int settlementId,
    required int paymentId,
    String? reason,
  });
  Future<List<RegularDue>> getRegularDues({required int meetingId});
  Future<CreatedRegularDue> createRegularDue({
    required int meetingId,
    required RegularDueInput input,
  });

  /// 이번 회차 반영 결과를 구분합니다. 미요청과 요청했지만 응답이 없는 경우는 다릅니다.
  Future<CurrentSettlementApplication> updateRegularDue({
    required int meetingId,
    required int regularDuesId,
    required RegularDueUpdate changes,
  });
  Future<void> deleteRegularDue({
    required int meetingId,
    required int regularDuesId,
  });
  Future<void> updateSettlement({
    required int meetingId,
    required int settlementId,
    required SettlementEditInput input,
  });
  Future<void> cancelSettlement({
    required int meetingId,
    required int settlementId,
    String? reason,
  });
  Future<void> refundPayment({
    required int meetingId,
    required int settlementId,
    required int paymentId,
  });
}
