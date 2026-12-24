import 'package:flutter/material.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

import 'settlement_summary_button.dart';
import 'settlement_summary_card.dart';

/// 관리자용 요약 카드입니다. 집계 조회·계산이나 권한 판단은 하지 않습니다.
class AdminSettlementSummary extends StatelessWidget {
  const AdminSettlementSummary({
    super.key,
    required this.title,
    required this.paidCountLabel,
    required this.pendingCountLabel,
    required this.unpaidCountLabel,
    required this.onOpen,
  });

  final String title;
  final String paidCountLabel;
  final String pendingCountLabel;
  final String unpaidCountLabel;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    return SettlementSummaryCard(
      children: [
        Text(
          '진행 중인 정산',
          style: MoaText.sub.copyWith(color: MoaColors.onDarkSecondary),
        ),
        Text(
          title,
          style: MoaText.titleL.copyWith(color: MoaColors.textInverse),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Expanded(
                child: _Count(value: paidCountLabel, label: '완납'),
              ),
              Expanded(
                child: _Count(value: pendingCountLabel, label: '확인 대기'),
              ),
              Expanded(
                child: _Count(value: unpaidCountLabel, label: '미납'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: SettlementSummaryButton(label: '정산 현황 보기', onPressed: onOpen),
        ),
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: MoaColors.textInverse.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        spacing: 2,
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: MoaText.titleS.copyWith(color: MoaColors.textInverse),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: MoaText.caption.copyWith(color: MoaColors.onDarkSecondary),
          ),
        ],
      ),
    );
  }
}
