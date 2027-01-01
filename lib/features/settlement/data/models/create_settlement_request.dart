import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/network/utc_iso_string.dart';

part 'create_settlement_request.freezed.dart';
part 'create_settlement_request.g.dart';

/// 정산 생성(4-1) 요청입니다. 모임 ID는 경로에만 보내고 일시는 UTC로 보냅니다.
@Freezed(toStringOverride: false)
abstract class CreateSettlementRequest with _$CreateSettlementRequest {
  const factory CreateSettlementRequest({
    @JsonKey(includeToJson: false) required int meetingId,
    @JsonKey(includeIfNull: false) int? scheduleId,
    required String title,
    required int totalAmount,
    required List<int> memberIds,
    required String bankName,
    required String accountNumber,
    required String accountHolder,
    @JsonKey(toJson: utcIsoString) required DateTime dueAt,
    @Default(false) bool postNotice,
    @JsonKey(includeIfNull: false) int? replacesSettlementId,
  }) = _CreateSettlementRequest;

  factory CreateSettlementRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateSettlementRequestFromJson(json);
}
