import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/api_error_code.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/auth_session.dart';
import '../../../group/presentation/providers/group_providers.dart';
import '../../domain/entities/created_regular_due.dart';
import '../../domain/entities/current_settlement_application.dart';
import '../../domain/entities/regular_due_input.dart';
import '../../domain/entities/regular_due_update.dart';
import '../../domain/usecases/create_regular_due.dart';
import '../../domain/usecases/delete_regular_due.dart';
import '../../domain/usecases/update_regular_due.dart';
import '../providers/settlement_providers.dart';
import 'regular_due_action.dart';
import 'regular_due_action_state.dart';

class RegularDueActionsViewModel extends Notifier<RegularDueActionState> {
  RegularDueActionsViewModel({required this.meetingId});
  final int meetingId;
  int _requestVersion = 0;
  @override
  RegularDueActionState build() {
    ref.listen(authSessionProvider, (_, _) {
      _requestVersion++;
      state = const RegularDueActionState();
    });
    return const RegularDueActionState();
  }

  Future<void> create(RegularDueInput input) => _run(
    RegularDueAction.create,
    () => ref.read(createRegularDueProvider)(
      CreateRegularDueParams(meetingId: meetingId, input: input),
    ),
    creation: (result) => result,
  );
  Future<void> update(int id, RegularDueUpdate changes) => _run(
    RegularDueAction.update,
    () => ref.read(updateRegularDueProvider)(
      UpdateRegularDueParams(
        meetingId: meetingId,
        regularDuesId: id,
        changes: changes,
      ),
    ),
    refreshSettlements: changes.applyToCurrentSettlement,
    application: (result) => result,
  );
  Future<void> delete(int id) => _run(RegularDueAction.delete, () async {
    await ref.read(deleteRegularDueProvider)(
      DeleteRegularDueParams(meetingId: meetingId, regularDuesId: id),
    );
    return CurrentSettlementApplication.notRequested;
  });

  void _refresh(bool settlements) {
    ref.invalidate(regularDuesProvider(meetingId));
    if (settlements) {
      // 조회 키를 별도로 추적하지 않습니다. 살아 있는 상세 구독은 다시 조회됩니다.
      ref.invalidate(settlementDetailProvider);
      ref.invalidate(settlementListProvider(meetingId));
    }
  }

  Future<void> _run<T>(
    RegularDueAction action,
    Future<T> Function() request, {
    bool refreshSettlements = false,
    CurrentSettlementApplication Function(T)? application,
    CreatedRegularDue Function(T)? creation,
  }) async {
    if (state.isSubmitting) return;
    final version = ++_requestVersion;
    final link = ref.keepAlive();
    state = RegularDueActionState(isSubmitting: true, action: action);
    try {
      final result = await request();
      if (!ref.mounted || version != _requestVersion) return;
      final created = creation?.call(result);
      _refresh(refreshSettlements || created?.currentPeriodBilled == true);
      state = RegularDueActionState(
        action: action,
        application:
            application?.call(result) ??
            CurrentSettlementApplication.notRequested,
        createdRegularDueId: created?.id,
        currentPeriodBilled: created?.currentPeriodBilled,
      );
    } on ApiException catch (error) {
      if (!ref.mounted || version != _requestVersion) return;
      if ({
        ApiErrorCode.conflict,
        ApiErrorCode.unprocessableEntity,
        ApiErrorCode.forbidden,
      }.contains(error.code)) {
        _refresh(refreshSettlements);
        if (error.code == ApiErrorCode.forbidden) {
          ref.invalidate(groupMyRoleProvider(meetingId));
        }
      }
      state = RegularDueActionState(action: action, failure: error);
    } catch (_) {
      if (ref.mounted && version == _requestVersion) {
        state = RegularDueActionState(
          action: action,
          failure: const ApiException(code: ApiErrorCode.unknown),
        );
      }
    } finally {
      link.close();
    }
  }
}
