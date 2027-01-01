import 'package:flutter/material.dart';

import 'group_design.dart';

/// 초대 코드 조회 중 표시하는 비동작 스켈레톤입니다.
class GroupInviteLoadingCard extends StatelessWidget {
  const GroupInviteLoadingCard({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: '초대 코드를 불러오는 중',
    liveRegion: true,
    child: ExcludeSemantics(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: GroupDesign.ink,
          borderRadius: BorderRadius.circular(28),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Skeleton(width: 64, height: 14, radius: 7),
            SizedBox(height: 6),
            _Skeleton(width: 180, height: 34, radius: 10),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _Skeleton(height: 48, radius: 14)),
                SizedBox(width: 8),
                Expanded(child: _Skeleton(height: 48, radius: 14)),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({this.width, required this.height, required this.radius});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
