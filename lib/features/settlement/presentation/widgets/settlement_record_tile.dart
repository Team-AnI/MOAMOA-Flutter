import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

/// 목록에 표시할 그림입니다. 서버 값의 분류는 이 위젯을 사용하는 쪽에서 합니다.
enum SettlementRecordIcon {
  receipt('settlement_receipt'),
  calendar('settlement_calendar_check'),
  tent('settlement_tent');

  const SettlementRecordIcon(this._assetName);

  final String _assetName;

  String get assetPath => 'assets/group/$_assetName.svg';
}

/// Figma의 정산 기록 한 줄입니다. 제목·금액·상태의 해석이나 이동은 하지 않습니다.
class SettlementRecordTile extends StatelessWidget {
  const SettlementRecordTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.statusLabel,
    this.isUnpaid = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final SettlementRecordIcon icon;
  final String? statusLabel;
  final bool isUnpaid;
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(title, style: MoaText.bodyStrong),
                  Text(subtitle, style: MoaText.sub),
                ],
              ),
            ),
            if (statusLabel case final label?)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: SettlementRecordBadge(
                  label: label,
                  highlighted: isUnpaid,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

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
