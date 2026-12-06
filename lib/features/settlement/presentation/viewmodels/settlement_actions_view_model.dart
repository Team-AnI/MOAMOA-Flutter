import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/api_error_code.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/auth_session.dart';
import '../../../group/presentation/providers/group_providers.dart';
import '../../domain/entities/settlement_edit_input.dart';
import '../../domain/entities/settlement_type.dart';
import '../../domain/usecases/approve_payment.dart';
import '../../domain/usecases/cancel_settlement.dart';
import '../../domain/usecases/create_settlement.dart';
import '../../domain/usecases/refund_payment.dart';
import '../../domain/usecases/reject_payment.dart';
import '../../domain/usecases/submit_payment.dart';
import '../../domain/usecases/update_settlement.dart';
import '../providers/settlement_providers.dart';
import '../settlement_detail_request.dart';
import 'settlement_action.dart';
import 'settlement_action_state.dart';

/// 같은 모임의 중복 제출을 막고, 화면이 닫혀도 서버 작업 완료 후 공유 조회를 갱신합니다.
class SettlementActionsViewModel extends Notifier<SettlementActionState> {
  SettlementActionsViewModel({required this.meetingId});
  final int meetingId;
  int _requestVersion = 0;
  @override
  SettlementActionState build() {
    ref.listen(authSessionProvider, (_, _) {
      _requestVersion++;
      state = const SettlementActionState();
    });
    return const SettlementActionState();
  }

  Future<void> create(CreateSettlementParams params) {
    if (params.meetingId != meetingId) {
      if (state.isSubmitting) return Future.value();
      state = const SettlementActionState(
        failure: ApiException(
          code: ApiErrorCode.validation,
          message: '모임이 바뀌었어요. 다시 확인해 주세요.',
        ),
      );
      return Future.value();
    }
    return _run(
      SettlementAction.create,
      () => ref.read(createSettlementProvider)(params),
      createdId: (id) => id,
      settlementId: params.replacesSettlementId,
    );
  }

  Future<void> submit(int settlementId) => _run(
    SettlementAction.submit,
    () => ref.read(submitPaymentProvider)(
      SubmitPaymentParams(meetingId: meetingId, settlementId: settlementId),
    ),
    settlementId: settlementId,
  );
  Future<void> approve(int settlementId, int paymentId) => _run(
    SettlementAction.approve,
    () => ref.read(approvePaymentProvider)(
      ApprovePaymentParams(
        meetingId: meetingId,
        settlementId: settlementId,
        paymentId: paymentId,
      ),
    ),
    settlementId: settlementId,
  );
  Future<void> reject(int settlementId, int paymentId, {String? reason}) =>
      _run(
        SettlementAction.reject,
        () => ref.read(rejectPaymentProvider)(
          RejectPaymentParams(
            meetingId: meetingId,
            settlementId: settlementId,
            paymentId: paymentId,
            reason: reason,
          ),
        ),
        settlementId: settlementId,
      );

  Future<void> update(
    int id,
    SettlementEditInput changes, {
    required int memberCount,
    required int currentTotalAmount,
    required SettlementType settlementType,
  }) => _run(
    SettlementAction.update,
    () => ref.read(updateSettlementProvider)(
      UpdateSettlementParams(
        meetingId: meetingId,
        settlementId: id,
        changes: changes,
        memberCount: memberCount,
        currentTotalAmount: currentTotalAmount,
        settlementType: settlementType,
      ),
    ),
    settlementId: id,
  );
  Future<void> cancel(int id, {String? reason}) => _run(
    SettlementAction.cancel,
    () => ref.read(cancelSettlementProvider)(
      CancelSettlementParams(
        meetingId: meetingId,
        settlementId: id,
        reason: reason,
      ),
    ),
    settlementId: id,
  );
  Future<void> refund(int id, int paymentId) => _run(
    SettlementAction.refund,
    () => ref.read(refundPaymentProvider)(
      RefundPaymentParams(
        meetingId: meetingId,
        settlementId: id,
        paymentId: paymentId,
      ),
    ),
    settlementId: id,
  );

  void _refresh(int? settlementId) {
    ref.invalidate(settlementListProvider(meetingId));
    if (settlementId != null) {
      ref.invalidate(
        settlementDetailProvider(
          SettlementDetailRequest(
            meetingId: meetingId,
            settlementId: settlementId,
          ),
        ),
      );
    }
  }

  Future<void> _run<T>(
    SettlementAction action,
    Future<T> Function() request, {
    int? settlementId,
    int? Function(T)? createdId,
  }) async {
    if (state.isSubmitting) return;
    final version = ++_requestVersion;
    final link = ref.keepAlive();
    state = SettlementActionState(
      isSubmitting: true,
      action: action,
      settlementId: settlementId,
    );
    try {
      final result = await request();
      if (!ref.mounted || version != _requestVersion) return;
      _refresh(settlementId);
      state = SettlementActionState(
        action: action,
        settlementId: settlementId,
        createdSettlementId: createdId?.call(result),
      );
    } on ApiException catch (error) {
      if (!ref.mounted || version != _requestVersion) return;
      if ({
        ApiErrorCode.conflict,
        ApiErrorCode.unprocessableEntity,
        ApiErrorCode.forbidden,
      }.contains(error.code)) {
        _refresh(settlementId);
        if (error.code == ApiErrorCode.forbidden) {
          ref.invalidate(groupMyRoleProvider(meetingId));
        }
      }
      state = SettlementActionState(
        action: action,
        settlementId: settlementId,
        failure: error,
      );
    } catch (_) {
      if (ref.mounted && version == _requestVersion) {
        state = SettlementActionState(
          action: action,
          settlementId: settlementId,
          failure: const ApiException(code: ApiErrorCode.unknown),
        );
      }
    } finally {
      link.close();
    }
  }
}
