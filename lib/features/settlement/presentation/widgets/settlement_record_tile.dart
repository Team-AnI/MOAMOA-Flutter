import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

import 'settlement_record_badge.dart';
import 'settlement_record_icon.dart';

/// Figma의 정산 기록 한 줄입니다. 제목·금액·상태의 해석이나 이동은 하지 않습니다.
class SettlementRecordTile extends StatelessWidget {
  const SettlementRecordTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.statusLabel,
    this.highlighted = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final SettlementRecordIcon icon;
  final String? statusLabel;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          spacing: 14,
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: MoaColors.page,
                borderRadius: BorderRadius.circular(13),
              ),
              child: SvgPicture.asset(icon.assetPath, width: 20, height: 20),
            ),
            Expanded(
              // 본문과 배지가 함께 들어가지 않으면 본문 폭을 줄이는 대신
              // 배지를 다음 줄에 배치합니다. 별도의 기기 폭 기준은 두지 않습니다.
              child: OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                spacing: 14,
                overflowAlignment: OverflowBarAlignment.start,
                overflowSpacing: 8,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(title, style: MoaText.bodyStrong),
                      Text(subtitle, style: MoaText.sub),
                    ],
                  ),
                  if (statusLabel case final label?)
                    SettlementRecordBadge(
                      label: label,
                      highlighted: highlighted,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
