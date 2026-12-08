import 'package:flutter/material.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

import 'settlement_record_tile.dart';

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
    return _SummaryCard(
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 8,
          children: [
            Text('내가 낼 회비', style: _onDarkSub),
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
        Text(description, style: _onDarkSub),
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: _SummaryButton(label: '납부하기', onPressed: onPay),
        ),
      ],
    );
  }
}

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
    return _SummaryCard(
      children: [
        Text('진행 중인 정산', style: _onDarkSub),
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
          child: _SummaryButton(label: '정산 현황 보기', onPressed: onOpen),
        ),
      ],
    );
  }
}

TextStyle get _onDarkSub =>
    MoaText.sub.copyWith(color: MoaColors.onDarkSecondary);

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: MoaColors.accent,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: children,
      ),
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

class _SummaryButton extends StatelessWidget {
  const _SummaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: MoaColors.raised,
        foregroundColor: MoaColors.textPrimary,
        minimumSize: const Size.fromHeight(48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(label, style: MoaText.bodyStrong),
    );
  }
}
