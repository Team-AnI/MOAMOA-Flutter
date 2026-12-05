import '../models/approve_payment_request.dart';
import '../models/payment_action_model.dart';
import '../models/refund_payment_request.dart';
import '../models/regular_due_create_model.dart';
import '../models/regular_due_create_request.dart';
import '../models/regular_due_delete_model.dart';
import '../models/regular_due_delete_request.dart';
import '../models/regular_due_update_model.dart';
import '../models/regular_due_update_request.dart';
import '../models/regular_dues_list_model.dart';
import '../models/regular_dues_list_request.dart';
import '../models/reject_payment_request.dart';
import '../models/settlement_cancel_request.dart';
import '../models/settlement_canceled_model.dart';
import '../models/settlement_create_model.dart';
import '../models/settlement_create_request.dart';
import '../models/settlement_detail_api_request.dart';
import '../models/settlement_detail_model.dart';
import '../models/settlement_edit_request.dart';
import '../models/settlement_list_model.dart';
import '../models/settlement_list_request.dart';
import '../models/settlement_response_model.dart';
import '../models/settlement_updated_model.dart';
import '../models/submit_payment_request.dart';

abstract interface class SettlementRemoteDataSource {
  Future<SettlementResponseModel<SettlementCreateModel>> createSettlement(
    SettlementCreateRequest request,
  );
  Future<SettlementResponseModel<SettlementListModel>> getSettlements(
    SettlementListRequest request,
  );
  Future<SettlementResponseModel<SettlementDetailModel>> getSettlement(
    SettlementDetailApiRequest request,
  );
  Future<SettlementResponseModel<PaymentActionModel>> submitPayment(
    SubmitPaymentRequest request,
  );
  Future<SettlementResponseModel<PaymentActionModel>> approvePayment(
    ApprovePaymentRequest request,
  );
  Future<SettlementResponseModel<PaymentActionModel>> rejectPayment(
    RejectPaymentRequest request,
  );
  Future<SettlementResponseModel<RegularDueCreateModel>> createRegularDue(
    RegularDueCreateRequest request,
  );
  Future<SettlementResponseModel<RegularDuesListModel>> getRegularDues(
    RegularDuesListRequest request,
  );
  Future<SettlementResponseModel<RegularDueUpdateModel>> updateRegularDue(
    RegularDueUpdateRequest request,
  );
  Future<SettlementResponseModel<RegularDueDeleteModel>> deleteRegularDue(
    RegularDueDeleteRequest request,
  );
  Future<SettlementResponseModel<SettlementUpdatedModel>> updateSettlement(
    SettlementEditRequest request,
  );
  Future<SettlementResponseModel<SettlementCanceledModel>> cancelSettlement(
    SettlementCancelRequest request,
  );
  Future<SettlementResponseModel<PaymentActionModel>> refundPayment(
    RefundPaymentRequest request,
  );
}
