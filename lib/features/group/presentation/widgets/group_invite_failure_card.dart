import 'package:flutter/material.dart';

import 'group_design.dart';
import 'group_icon.dart';

/// 실패 문구와 재시도 여부는 조회를 연결하는 쪽에서 결정합니다.
class GroupInviteFailureCard extends StatelessWidget {
  const GroupInviteFailureCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
    decoration: BoxDecoration(
      color: GroupDesign.fill,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: GroupDesign.dangerTint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const GroupIcon(
            'warning_circle',
            size: 22,
            color: GroupDesign.danger,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '초대 코드를 불러오지 못했어요',
          textAlign: TextAlign.center,
          style: GroupDesign.body.copyWith(
            color: GroupDesign.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(message, textAlign: TextAlign.center, style: GroupDesign.sub),
        if (onRetry != null) ...[
          const SizedBox(height: 14),
          _RetryButton(onPressed: onRetry!),
        ],
      ],
    ),
  );
}

class _RetryButton extends StatelessWidget {
  const _RetryButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: GroupDesign.ink,
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
      shape: const StadiumBorder(),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const GroupIcon('invite_retry', size: 16),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            '다시 시도',
            textAlign: TextAlign.center,
            style: GroupDesign.body.copyWith(
              color: GroupDesign.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
