import 'package:freezed_annotation/freezed_annotation.dart';

part 'created_settlement_model.freezed.dart';
part 'created_settlement_model.g.dart';

/// 정산 생성(4-1)의 data입니다. 상태 해석과 도메인 변환은 호출 측에서 합니다.
@freezed
abstract class CreatedSettlementModel with _$CreatedSettlementModel {
  const factory CreatedSettlementModel({
    required int settlementId,
    required String title,
    required int totalAmount,
    required int memberCount,
    required String status,
    int? noticeId,
  }) = _CreatedSettlementModel;

  factory CreatedSettlementModel.fromJson(Map<String, dynamic> json) =>
      _$CreatedSettlementModelFromJson(json);
}
