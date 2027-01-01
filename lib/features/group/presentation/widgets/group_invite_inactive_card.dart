import 'package:flutter/material.dart';

import 'group_design.dart';

/// 정상 조회 결과가 비활성일 때 표시하며 복사·공유 동작은 제공하지 않습니다.
class GroupInviteInactiveCard extends StatelessWidget {
  const GroupInviteInactiveCard({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: GroupDesign.ink,
      borderRadius: BorderRadius.circular(28),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '초대 코드',
          textAlign: TextAlign.center,
          style: GroupDesign.sub.copyWith(color: GroupDesign.onDarkSecondary),
        ),
        const SizedBox(height: 6),
        Text(
          '코드 없음',
          textAlign: TextAlign.center,
          style: GroupDesign.title.copyWith(
            color: Colors.white,
            fontSize: 30,
            height: 1.3,
            letterSpacing: -.8,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '초대 코드가 꺼져 있어 지금은 아무도 들어올 수 없어요',
          textAlign: TextAlign.center,
          style: GroupDesign.caption.copyWith(
            color: GroupDesign.onDarkSecondary,
          ),
        ),
      ],
    ),
  );
}
