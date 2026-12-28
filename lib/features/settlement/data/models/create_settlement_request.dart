import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/network/utc_iso_string.dart';

part 'create_settlement_request.freezed.dart';
part 'create_settlement_request.g.dart';

/// 정산 생성(4-1) 요청입니다. 모임 ID는 경로에만 보내고 일시는 UTC로 보냅니다.
@freezed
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

  const CreateSettlementRequest._();

  factory CreateSettlementRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateSettlementRequestFromJson(json);

  /// 로그나 예외 문자열에 계좌번호가 드러나지 않도록 가립니다.
  @override
  String toString() =>
      'CreateSettlementRequest(meetingId: $meetingId, scheduleId: $scheduleId, '
      'title: $title, totalAmount: $totalAmount, memberIds: $memberIds, '
      'bankName: $bankName, accountNumber: ***, accountHolder: $accountHolder, '
      'dueAt: $dueAt, postNotice: $postNotice, '
      'replacesSettlementId: $replacesSettlementId)';
}
