import '../../domain/entities/current_settlement_application.dart';

import 'package:dio/dio.dart';

import '../../../../core/errors/api_error_code.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/dio_exception_mapper.dart';
import '../../domain/entities/create_settlement_input.dart';
import '../../domain/entities/created_regular_due.dart';
import '../../domain/entities/payment_action.dart';
import '../../domain/entities/regular_due.dart';
import '../../domain/entities/regular_due_input.dart';
import '../../domain/entities/regular_due_update.dart';
import '../../domain/entities/settlement.dart';
import '../../domain/entities/settlement_detail.dart';
import '../../domain/entities/settlement_edit_input.dart';
import '../../domain/repositories/settlement_repository.dart';
import '../datasources/settlement_remote_data_source.dart';
import '../models/approve_payment_request.dart';
import '../models/payment_action_model.dart';
import '../models/refund_payment_request.dart';
import '../models/regular_due_create_request.dart';
import '../models/regular_due_delete_request.dart';
import '../models/regular_due_model.dart';
import '../models/regular_due_update_request.dart';
import '../models/regular_dues_list_request.dart';
import '../models/reject_payment_request.dart';
import '../models/settlement_cancel_request.dart';
import '../models/settlement_create_request.dart';
import '../models/settlement_detail_api_request.dart';
import '../models/settlement_detail_model.dart';
import '../models/settlement_edit_request.dart';
import '../models/settlement_list_request.dart';
import '../models/settlement_model.dart';
import '../models/settlement_response_model.dart';
import '../models/submit_payment_request.dart';

class SettlementRepositoryImpl implements SettlementRepository {
  const SettlementRepositoryImpl({
    required SettlementRemoteDataSource settlementRemoteDataSource,
  }) : _settlementRemoteDataSource = settlementRemoteDataSource;

  final SettlementRemoteDataSource _settlementRemoteDataSource;

  T _data<T>(SettlementResponseModel<T> response) {
    final data = response.data;
    if (!response.success || data == null) {
      throw const ApiException(code: ApiErrorCode.unknown);
    }
    return data;
  }

  Future<T> _read<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw error.toApiException();
    } on FormatException {
      throw const ApiException(code: ApiErrorCode.unknown);
    } on TypeError {
      throw const ApiException(code: ApiErrorCode.unknown);
    }
  }

  @override
  Future<int> createSettlement({required CreateSettlementInput input}) =>
      _read(() async {
        final data = await _settlementRemoteDataSource.createSettlement(
          SettlementCreateRequest(
            meetingId: input.meetingId,
            scheduleId: input.scheduleId,
            title: input.title,
            totalAmount: input.totalAmount,
            memberIds: input.memberIds,
            bankName: input.bankName,
            accountNumber: input.accountNumber,
            accountHolder: input.accountHolder,
            dueAt: input.dueAt.toUtc(),
            postNotice: input.postNotice,
            replacesSettlementId: input.replacesSettlementId,
          ),
        );
        return _data(data).settlementId;
      });

  @override
  Future<List<Settlement>> getSettlements({required int meetingId}) =>
      _read(() async {
        final data = _data(
          await _settlementRemoteDataSource.getSettlements(
            SettlementListRequest(meetingId: meetingId),
          ),
        );
        return data.settlements
            .map((model) => model.toEntity())
            .toList(growable: false);
      });

  @override
  Future<SettlementDetail> getSettlement({
    required int meetingId,
    required int settlementId,
  }) => _read(
    () async => _data(
      await _settlementRemoteDataSource.getSettlement(
        SettlementDetailApiRequest(
          meetingId: meetingId,
          settlementId: settlementId,
        ),
      ),
    ).toEntity(),
  );

  @override
  Future<PaymentAction> submitPayment({
    required int meetingId,
    required int settlementId,
  }) => _read(
    () async => _data(
      await _settlementRemoteDataSource.submitPayment(
        SubmitPaymentRequest(meetingId: meetingId, settlementId: settlementId),
      ),
    ).toEntity(),
  );

  @override
  Future<PaymentAction> approvePayment({
    required int meetingId,
    required int settlementId,
    required int paymentId,
  }) => _read(
    () async => _data(
      await _settlementRemoteDataSource.approvePayment(
        ApprovePaymentRequest(
          meetingId: meetingId,
          settlementId: settlementId,
          paymentId: paymentId,
        ),
      ),
    ).toEntity(),
  );

  @override
  Future<PaymentAction> rejectPayment({
    required int meetingId,
    required int settlementId,
    required int paymentId,
    String? reason,
  }) => _read(
    () async => _data(
      await _settlementRemoteDataSource.rejectPayment(
        RejectPaymentRequest(
          meetingId: meetingId,
          settlementId: settlementId,
          paymentId: paymentId,
          reason: reason,
        ),
      ),
    ).toEntity(),
  );

  @override
  Future<List<RegularDue>> getRegularDues({required int meetingId}) =>
      _read(() async {
        final response = _data(
          await _settlementRemoteDataSource.getRegularDues(
            RegularDuesListRequest(meetingId: meetingId),
          ),
        );
        return response.regularDues
            .map((model) => model.toEntity())
            .toList(growable: false);
      });
  @override
  Future<CreatedRegularDue> createRegularDue({
    required int meetingId,
    required RegularDueInput input,
  }) => _read(() async {
    final data = _data(
      await _settlementRemoteDataSource.createRegularDue(
        RegularDueCreateRequest(
          meetingId: meetingId,
          title: input.title,
          amount: input.amount,
          cycleType: input.cycle.serverValue,
          cycleDay: input.cycleDay,
          sendTime: input.sendTime,
          dueDays: input.dueDays,
          bankName: input.bankName,
          accountNumber: input.accountNumber,
          accountHolder: input.accountHolder,
          postNotice: input.postNotice,
          billCurrentPeriod: input.billCurrentPeriod,
        ),
      ),
    );
    return CreatedRegularDue(
      id: data.regularDuesId,
      currentPeriodBilled: data.currentPeriodBilled,
    );
  });
  @override
  Future<CurrentSettlementApplication> updateRegularDue({
    required int meetingId,
    required int regularDuesId,
    required RegularDueUpdate changes,
  }) => _read(() async {
    final data = _data(
      await _settlementRemoteDataSource.updateRegularDue(
        RegularDueUpdateRequest(
          meetingId: meetingId,
          regularDuesId: regularDuesId,
          title: changes.title,
          amount: changes.amount,
          cycleType: changes.cycle?.serverValue,
          cycleDay: changes.cycleDay,
          sendTime: changes.sendTime,
          dueDays: changes.dueDays,
          bankName: changes.bankName,
          accountNumber: changes.accountNumber,
          accountHolder: changes.accountHolder,
          isActive: changes.isActive,
          postNotice: changes.postNotice,
          applyToCurrentSettlement: changes.applyToCurrentSettlement
              ? true
              : null,
        ),
      ),
    );
    if (!changes.applyToCurrentSettlement) {
      return CurrentSettlementApplication.notRequested;
    }
    return switch (data.currentSettlementApplied) {
      true => CurrentSettlementApplication.applied,
      false => CurrentSettlementApplication.notApplied,
      null => CurrentSettlementApplication.unknown,
    };
  });
  @override
  Future<void> deleteRegularDue({
    required int meetingId,
    required int regularDuesId,
  }) => _read(() async {
    _data(
      await _settlementRemoteDataSource.deleteRegularDue(
        RegularDueDeleteRequest(
          meetingId: meetingId,
          regularDuesId: regularDuesId,
        ),
      ),
    );
  });
  @override
  Future<void> updateSettlement({
    required int meetingId,
    required int settlementId,
    required SettlementEditInput input,
  }) => _read(() async {
    _data(
      await _settlementRemoteDataSource.updateSettlement(
        SettlementEditRequest(
          meetingId: meetingId,
          settlementId: settlementId,
          title: input.title,
          totalAmount: input.totalAmount,
          memberIds: input.memberIds,
          bankName: input.bankName,
          accountNumber: input.accountNumber,
          accountHolder: input.accountHolder,
          dueAt: input.dueAt?.toUtc(),
          unlinkSchedule: input.unlinkSchedule,
        ),
      ),
    );
  });
  @override
  Future<void> cancelSettlement({
    required int meetingId,
    required int settlementId,
    String? reason,
  }) => _read(() async {
    _data(
      await _settlementRemoteDataSource.cancelSettlement(
        SettlementCancelRequest(
          meetingId: meetingId,
          settlementId: settlementId,
          reason: reason,
        ),
      ),
    );
  });
  @override
  Future<void> refundPayment({
    required int meetingId,
    required int settlementId,
    required int paymentId,
  }) => _read(() async {
    _data(
      await _settlementRemoteDataSource.refundPayment(
        RefundPaymentRequest(
          meetingId: meetingId,
          settlementId: settlementId,
          paymentId: paymentId,
        ),
      ),
    );
  });
}
