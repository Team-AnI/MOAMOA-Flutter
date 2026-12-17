import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/group/domain/entities/current_group.dart';
import '../../features/group/presentation/providers/group_providers.dart';
import '../../features/group/presentation/widgets/group_design.dart';
import '../../features/group/presentation/widgets/group_icon.dart';
import '../../features/group/presentation/widgets/group_mark.dart';

class MeetingHeader extends ConsumerWidget {
  const MeetingHeader({super.key, required this.meetingId});

  final int? meetingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(
      groupProvider.select((state) => state.currentGroup),
    );
    final group = current.forMeeting(meetingId);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          _HeaderButton(
            icon: 'home_back',
            size: 36,
            iconSize: 18,
            label: '내 모임 목록',
            onPressed: () => context.go('/groups'),
          ),
          const SizedBox(width: 10),
          Expanded(child: _MeetingIdentity(meetingId: meetingId)),
          const SizedBox(width: 8),
          const _HeaderButton(icon: 'home_bell', label: '알림 · 준비 중'),
          if (group?.canManageGroup ?? false) ...[
            const SizedBox(width: 8),
            _HeaderButton(
              icon: 'home_gear',
              label: '모임 설정',
              onPressed: () => context.push('/groups/settings'),
            ),
          ],
        ],
      ),
    );
  }
}

class _MeetingIdentity extends ConsumerWidget {
  const _MeetingIdentity({required this.meetingId});

  final int? meetingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(
      groupProvider.select((state) => state.currentGroup),
    );
    final group = current.forMeeting(meetingId);
    return Row(
      children: [
        GroupMark(
          name: group?.group.name ?? '',
          size: 36,
          photo: null,
          backgroundColor: GroupDesign.darkRaised,
          cornerRadius: 12,
          textStyle: GroupDesign.body.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            group?.group.name ?? '모임 홈',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GroupDesign.heading,
          ),
        ),
      ],
    );
  }
}

// 별도 주소로 다른 모임에 들어왔을 때 이전 모임의 이름·설정을 노출하지 않습니다.
extension _CurrentMeetingX on CurrentGroup? {
  CurrentGroup? forMeeting(int? meetingId) =>
      meetingId == null || this?.group.id == meetingId ? this : null;
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.icon,
    required this.label,
    this.onPressed,
    this.size = 40,
    this.iconSize = 20,
  });
  final double size;
  final double iconSize;
  final String icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: SizedBox(
      width: size,
      height: size,
      child: IconButton(
        style: IconButton.styleFrom(
          backgroundColor: GroupDesign.fill,
          disabledBackgroundColor: GroupDesign.fill,
        ),
        onPressed: onPressed,
        icon: GroupIcon(icon, size: iconSize),
      ),
    ),
  );
}
