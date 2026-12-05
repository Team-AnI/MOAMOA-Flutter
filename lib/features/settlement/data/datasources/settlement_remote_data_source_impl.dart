import 'package:dio/dio.dart';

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

import 'settlement_remote_data_source.dart';

class SettlementRemoteDataSourceImpl implements SettlementRemoteDataSource {
  const SettlementRemoteDataSourceImpl({required Dio dio}) : _dio = dio;
  final Dio _dio;
  @override
  Future<SettlementResponseModel<SettlementCreateModel>> createSettlement(
    SettlementCreateRequest request,
  ) => _request(
    'POST',
    '/v1/meetings/${request.meetingId}/settlements',
    SettlementCreateModel.fromJson,
    body: request.toJson(),
  );
  @override
  Future<SettlementResponseModel<SettlementListModel>> getSettlements(
    SettlementListRequest request,
  ) => _request(
    'GET',
    '/v1/meetings/${request.meetingId}/settlements',
    SettlementListModel.fromJson,
  );
  @override
  Future<SettlementResponseModel<SettlementDetailModel>> getSettlement(
    SettlementDetailApiRequest request,
  ) => _request(
    'GET',
    '/v1/meetings/${request.meetingId}/settlements/${request.settlementId}',
    SettlementDetailModel.fromJson,
  );
  @override
  Future<SettlementResponseModel<PaymentActionModel>> submitPayment(
    SubmitPaymentRequest request,
  ) => _request(
    'POST',
    '/v1/meetings/${request.meetingId}/settlements/${request.settlementId}/payments/me/submissions',
    PaymentActionModel.fromJson,
  );
  @override
  Future<SettlementResponseModel<PaymentActionModel>> approvePayment(
    ApprovePaymentRequest request,
  ) => _request(
    'POST',
    '/v1/meetings/${request.meetingId}/settlements/${request.settlementId}/payments/${request.paymentId}/approval',
    PaymentActionModel.fromJson,
  );
  @override
  Future<SettlementResponseModel<PaymentActionModel>> rejectPayment(
    RejectPaymentRequest request,
  ) => _request(
    'POST',
    '/v1/meetings/${request.meetingId}/settlements/${request.settlementId}/payments/${request.paymentId}/rejection',
    PaymentActionModel.fromJson,
    body: request.toJson(),
  );
  @override
  Future<SettlementResponseModel<RegularDueCreateModel>> createRegularDue(
    RegularDueCreateRequest request,
  ) => _request(
    'POST',
    '/v1/meetings/${request.meetingId}/regular-dues',
    RegularDueCreateModel.fromJson,
    body: request.toJson(),
  );
  @override
  Future<SettlementResponseModel<RegularDuesListModel>> getRegularDues(
    RegularDuesListRequest request,
  ) => _request(
    'GET',
    '/v1/meetings/${request.meetingId}/regular-dues',
    RegularDuesListModel.fromJson,
  );
  @override
  Future<SettlementResponseModel<RegularDueUpdateModel>> updateRegularDue(
    RegularDueUpdateRequest request,
  ) => _request(
    'PATCH',
    '/v1/meetings/${request.meetingId}/regular-dues/${request.regularDuesId}',
    RegularDueUpdateModel.fromJson,
    body: request.toJson(),
  );
  @override
  Future<SettlementResponseModel<RegularDueDeleteModel>> deleteRegularDue(
    RegularDueDeleteRequest request,
  ) => _request(
    'DELETE',
    '/v1/meetings/${request.meetingId}/regular-dues/${request.regularDuesId}',
    RegularDueDeleteModel.fromJson,
  );
  @override
  Future<SettlementResponseModel<SettlementUpdatedModel>> updateSettlement(
    SettlementEditRequest request,
  ) => _request(
    'PATCH',
    '/v1/meetings/${request.meetingId}/settlements/${request.settlementId}',
    SettlementUpdatedModel.fromJson,
    body: request.toPatchJson(),
  );
  @override
  Future<SettlementResponseModel<SettlementCanceledModel>> cancelSettlement(
    SettlementCancelRequest request,
  ) => _request(
    'POST',
    '/v1/meetings/${request.meetingId}/settlements/${request.settlementId}/cancellation',
    SettlementCanceledModel.fromJson,
    body: request.toJson(),
  );
  @override
  Future<SettlementResponseModel<PaymentActionModel>> refundPayment(
    RefundPaymentRequest request,
  ) => _request(
    'POST',
    '/v1/meetings/${request.meetingId}/settlements/${request.settlementId}/payments/${request.paymentId}/refund',
    PaymentActionModel.fromJson,
  );

  Future<SettlementResponseModel<T>> _request<T>(
    String method,
    String path,
    T Function(Map<String, dynamic>) decode, {
    Map<String, dynamic>? body,
  }) async {
    final response = await _dio.request<Map<String, dynamic>>(
      path,
      data: body,
      options: Options(method: method, contentType: Headers.jsonContentType),
    );
    final json = response.data;
    if (json == null) throw const FormatException('Empty settlement response');
    return SettlementResponseModel<T>.fromJson(
      json,
      (value) => decode(value as Map<String, dynamic>),
    );
  }
}
