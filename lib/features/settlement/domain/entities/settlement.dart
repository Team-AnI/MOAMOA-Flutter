import 'package:freezed_annotation/freezed_annotation.dart';

import 'payment_status.dart';
import 'settlement_status.dart';

part 'settlement.freezed.dart';

@freezed
abstract class Settlement with _$Settlement {
  const factory Settlement({
    required int id,
    required String title,
    int? scheduleId,
    required int totalAmount,
    required int memberCount,
    required DateTime dueAt,
    required DateTime createdAt,
    required SettlementStatus status,
    DateTime? canceledAt,
    int? myAmount,
    PaymentStatus? myPaymentStatus,
    DateTime? myConfirmedAt,
  }) = _Settlement;
}
