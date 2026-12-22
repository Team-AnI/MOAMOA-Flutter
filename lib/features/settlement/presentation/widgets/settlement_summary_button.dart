import 'package:flutter/material.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

/// 회비 요약 카드 안의 동작 버튼입니다. 콜백이 없으면 비활성화합니다.
class SettlementSummaryButton extends StatelessWidget {
  const SettlementSummaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: MoaColors.raised,
        foregroundColor: MoaColors.textPrimary,
        disabledBackgroundColor: MoaColors.darkFill,
        disabledForegroundColor: MoaColors.onDarkSecondary,
        textStyle: Theme.of(context).textTheme.labelLarge
            ?.merge(MoaText.bodyStrong),
        minimumSize: const Size.fromHeight(48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(label),
    );
  }
}
