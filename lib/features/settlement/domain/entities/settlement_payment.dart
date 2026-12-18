import 'package:freezed_annotation/freezed_annotation.dart';

import 'payment_status.dart';

part 'settlement_payment.freezed.dart';

@freezed
abstract class SettlementPayment with _$SettlementPayment {
  /// 내 납부 내역(myPayment)은 본인 정보이므로 memberId와 userName이 모두 없습니다.
  /// 관리자용 납부 목록(payments)은 두 값을 모두 제공하며 탈퇴한 구성원도
  /// 서버가 내려준 '탈퇴한 사용자' 이름과 함께 목록에 유지합니다.
  const factory SettlementPayment({
    required int id,
    required int amount,
    required PaymentStatus status,
    int? memberId,
    String? userName,
    DateTime? submittedAt,
    DateTime? refundedAt,
  }) = _SettlementPayment;
}
