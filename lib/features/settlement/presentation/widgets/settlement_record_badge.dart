import 'package:flutter/material.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

/// 기록의 상태 표시입니다. 상태 이름과 강조 여부는 호출자가 결정합니다.
class SettlementRecordBadge extends StatelessWidget {
  const SettlementRecordBadge({
    super.key,
    required this.label,
    this.highlighted = false,
  });

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 26),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: highlighted ? MoaColors.dangerTint : MoaColors.raised,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: MoaText.captionStrong.copyWith(
          color: highlighted ? MoaColors.danger : MoaColors.textSecondary,
        ),
      ),
    );
  }
}
