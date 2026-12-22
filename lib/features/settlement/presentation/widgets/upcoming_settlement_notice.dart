import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

/// 관리자 화면의 다음 일정 안내입니다. 알림 예약·발송은 이 위젯이 하지 않습니다.
class UpcomingSettlementNotice extends StatelessWidget {
  const UpcomingSettlementNotice({
    super.key,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MoaColors.accentTint,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        spacing: 12,
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: SvgPicture.asset(
                'assets/group/settlement_bell_ringing.svg',
                width: 20,
                height: 20,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(title, style: MoaText.bodyStrong),
                Text(description, style: MoaText.sub),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
