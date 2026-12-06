import '../../../../core/errors/api_error_code.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/settlement_edit_input.dart';
import '../entities/settlement_type.dart';
import '../repositories/settlement_repository.dart';
import 'settlement_input_validation.dart';

final class UpdateSettlementParams extends Params {
  const UpdateSettlementParams({
    required this.meetingId,
    required this.settlementId,
    required this.changes,
    required this.memberCount,
    required this.currentTotalAmount,
    required this.settlementType,
  });
  final int meetingId;
  final int settlementId;
  final int memberCount;

  /// 변경되지 않은 금액도 대상 인원과 비교하기 위한 값이며, PATCH에는 넣지 않습니다.
  final int currentTotalAmount;
  final SettlementEditInput changes;
  final SettlementType settlementType;
  @override
  List<Object?> get props => [
    meetingId,
    settlementId,
    changes,
    memberCount,
    currentTotalAmount,
    settlementType,
  ];
}

abstract class UpdateSettlement extends Usecase<void, UpdateSettlementParams> {}

final class UpdateSettlementImpl implements UpdateSettlement {
  const UpdateSettlementImpl({
    required SettlementRepository settlementRepository,
  }) : _settlementRepository = settlementRepository;
  final SettlementRepository _settlementRepository;
  @override
  Future<void> call(UpdateSettlementParams params) async {
    final v = params.changes;
    final errors = [
      if (v.title != null) SettlementInputValidation.title(v.title!),
      if (v.bankName != null) SettlementInputValidation.bankName(v.bankName!),
      if (v.accountNumber != null)
        SettlementInputValidation.accountNumber(v.accountNumber!),
      if (v.accountHolder != null)
        SettlementInputValidation.accountHolder(v.accountHolder!),
    ];
    final error = errors.whereType<String>().firstOrNull;
    if (error != null) {
      throw ApiException(code: ApiErrorCode.validation, message: error);
    }
    if (params.settlementType == SettlementType.regularDues &&
        v.totalAmount != null) {
      throw const ApiException(
        code: ApiErrorCode.validation,
        message: '정기 회비 금액은 회비 설정에서 변경해 주세요.',
      );
    }
    if (v.totalAmount != null ||
        (v.memberIds != null &&
            params.settlementType == SettlementType.general)) {
      final amount = v.totalAmount ?? params.currentTotalAmount;
      final count = v.memberIds?.length ?? params.memberCount;
      if (amount < 1 ||
          amount > SettlementInputValidation.maxServerInt ||
          amount < count) {
        throw const ApiException(
          code: ApiErrorCode.validation,
          message: '총 금액을 확인해 주세요.',
        );
      }
    }
    if (v.memberIds != null &&
        (v.memberIds!.isEmpty ||
            v.memberIds!.any((id) => id <= 0) ||
            v.memberIds!.toSet().length != v.memberIds!.length)) {
      throw const ApiException(
        code: ApiErrorCode.validation,
        message: '정산 대상자를 확인해 주세요.',
      );
    }
    return _settlementRepository.updateSettlement(
      meetingId: params.meetingId,
      settlementId: params.settlementId,
      input: v,
    );
  }
}
