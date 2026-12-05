import '../entities/create_settlement_input.dart';
import '../entities/created_regular_due.dart';
import '../entities/payment_action.dart';
import '../entities/regular_due.dart';
import '../entities/regular_due_input.dart';
import '../entities/regular_due_update.dart';
import '../entities/settlement.dart';
import '../entities/settlement_detail.dart';
import '../entities/settlement_edit_input.dart';

/// 정산·회비 조회와 명령의 계약입니다. HTTP 호출과 화면 판단은 포함하지 않습니다.
abstract interface class SettlementRepository {
  Future<int> createSettlement(CreateSettlementInput input);
  Future<List<Settlement>> getSettlements(int meetingId);
  Future<SettlementDetail> getSettlement(int meetingId, int settlementId);
  Future<PaymentAction> submitPayment(int meetingId, int settlementId);
  Future<PaymentAction> approvePayment(
    int meetingId,
    int settlementId,
    int paymentId,
  );
  Future<PaymentAction> rejectPayment(
    int meetingId,
    int settlementId,
    int paymentId, {
    String? reason,
  });
  Future<List<RegularDue>> getRegularDues(int meetingId);
  Future<CreatedRegularDue> createRegularDue(
    int meetingId,
    RegularDueInput input,
  );

  /// 이번 회차 반영: true는 반영, false는 미반영, null은 미요청 또는 회차 없음입니다.
  Future<bool?> updateRegularDue(
    int meetingId,
    int regularDuesId,
    RegularDueUpdate changes,
  );
  Future<void> deleteRegularDue(int meetingId, int regularDuesId);
  Future<void> updateSettlement(
    int meetingId,
    int settlementId,
    SettlementEditInput input,
  );
  Future<void> cancelSettlement(
    int meetingId,
    int settlementId, {
    String? reason,
  });
  Future<void> refundPayment(int meetingId, int settlementId, int paymentId);
}
