import 'package:moamoa/features/settlement/domain/entities/current_settlement_application.dart';
import 'package:moamoa/features/settlement/domain/entities/create_settlement_input.dart';
import 'package:moamoa/features/settlement/domain/entities/created_regular_due.dart';
import 'package:moamoa/features/settlement/domain/entities/payment_action.dart';
import 'package:moamoa/features/settlement/domain/entities/regular_due.dart';
import 'package:moamoa/features/settlement/domain/entities/regular_due_input.dart';
import 'package:moamoa/features/settlement/domain/entities/regular_due_update.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_detail.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_edit_input.dart';
import 'package:moamoa/features/settlement/domain/repositories/settlement_repository.dart';

/// 테스트에서 지정하지 않은 작업은 성공한 것으로 처리하지 않습니다.
class FakeSettlementRepository implements SettlementRepository {
  Future<int> Function(CreateSettlementInput)? onCreate;
  Future<List<Settlement>> Function(int)? onList;
  Future<SettlementDetail> Function(int, int)? onDetail;
  Future<PaymentAction> Function(int, int)? onSubmit;
  Future<PaymentAction> Function(int, int, int)? onApprove;
  Future<PaymentAction> Function(int, int, int, String?)? onReject;
  Future<List<RegularDue>> Function(int)? onListRegularDues;
  Future<CreatedRegularDue> Function(int, RegularDueInput)? onCreateRegularDue;
  Future<CurrentSettlementApplication> Function(int, int, RegularDueUpdate)?
  onUpdateRegularDue;
  Future<void> Function(int, int)? onDeleteRegularDue;
  Future<void> Function(int, int, SettlementEditInput)? onUpdate;
  Future<void> Function(int, int, String?)? onCancel;
  Future<void> Function(int, int, int)? onRefund;

  @override
  Future<int> createSettlement({required CreateSettlementInput input}) =>
      onCreate?.call(input) ?? (throw UnimplementedError('createSettlement'));

  @override
  Future<List<Settlement>> getSettlements({required int meetingId}) =>
      onList?.call(meetingId) ?? (throw UnimplementedError('getSettlements'));

  @override
  Future<SettlementDetail> getSettlement({
    required int meetingId,
    required int settlementId,
  }) =>
      onDetail?.call(meetingId, settlementId) ??
      (throw UnimplementedError('getSettlement'));

  @override
  Future<PaymentAction> submitPayment({
    required int meetingId,
    required int settlementId,
  }) =>
      onSubmit?.call(meetingId, settlementId) ??
      (throw UnimplementedError('submitPayment'));

  @override
  Future<PaymentAction> approvePayment({
    required int meetingId,
    required int settlementId,
    required int paymentId,
  }) =>
      onApprove?.call(meetingId, settlementId, paymentId) ??
      (throw UnimplementedError('approvePayment'));

  @override
  Future<PaymentAction> rejectPayment({
    required int meetingId,
    required int settlementId,
    required int paymentId,
    String? reason,
  }) =>
      onReject?.call(meetingId, settlementId, paymentId, reason) ??
      (throw UnimplementedError('rejectPayment'));

  @override
  Future<List<RegularDue>> getRegularDues({required int meetingId}) =>
      onListRegularDues?.call(meetingId) ??
      (throw UnimplementedError('getRegularDues'));

  @override
  Future<CreatedRegularDue> createRegularDue({
    required int meetingId,
    required RegularDueInput input,
  }) =>
      onCreateRegularDue?.call(meetingId, input) ??
      (throw UnimplementedError('createRegularDue'));

  @override
  Future<CurrentSettlementApplication> updateRegularDue({
    required int meetingId,
    required int regularDuesId,
    required RegularDueUpdate changes,
  }) =>
      onUpdateRegularDue?.call(meetingId, regularDuesId, changes) ??
      (throw UnimplementedError('updateRegularDue'));

  @override
  Future<void> deleteRegularDue({
    required int meetingId,
    required int regularDuesId,
  }) =>
      onDeleteRegularDue?.call(meetingId, regularDuesId) ??
      (throw UnimplementedError('deleteRegularDue'));

  @override
  Future<void> updateSettlement({
    required int meetingId,
    required int settlementId,
    required SettlementEditInput input,
  }) =>
      onUpdate?.call(meetingId, settlementId, input) ??
      (throw UnimplementedError('updateSettlement'));

  @override
  Future<void> cancelSettlement({
    required int meetingId,
    required int settlementId,
    String? reason,
  }) =>
      onCancel?.call(meetingId, settlementId, reason) ??
      (throw UnimplementedError('cancelSettlement'));

  @override
  Future<void> refundPayment({
    required int meetingId,
    required int settlementId,
    required int paymentId,
  }) =>
      onRefund?.call(meetingId, settlementId, paymentId) ??
      (throw UnimplementedError('refundPayment'));
}
