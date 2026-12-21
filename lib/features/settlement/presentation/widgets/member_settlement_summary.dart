import 'package:flutter/material.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

import 'settlement_record_badge.dart';
import 'settlement_summary_button.dart';
import 'settlement_summary_card.dart';

/// 구성원용 요약 카드입니다. 청구 금액·기한·납부 가능 여부는 호출자가 전달합니다.
class MemberSettlementSummary extends StatelessWidget {
  const MemberSettlementSummary({
    super.key,
    required this.amountLabel,
    required this.description,
    required this.statusLabel,
    required this.onPay,
  });

  final String amountLabel;
  final String description;
  final String statusLabel;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
    return SettlementSummaryCard(
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 8,
          children: [
            Text(
              '내가 낼 회비',
              style: MoaText.sub.copyWith(color: MoaColors.onDarkSecondary),
            ),
            SettlementRecordBadge(label: statusLabel),
          ],
        ),
        Text(
          amountLabel,
          style: MoaText.titleXl.copyWith(
            fontSize: 30,
            height: 1.3,
            letterSpacing: -0.8,
            color: MoaColors.textInverse,
          ),
        ),
        Text(
          description,
          style: MoaText.sub.copyWith(color: MoaColors.onDarkSecondary),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: SettlementSummaryButton(label: '납부하기', onPressed: onPay),
        ),
      ],
    );
  }
}
