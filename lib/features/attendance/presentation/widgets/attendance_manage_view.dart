import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/core/utils/profile_name.dart';
import 'package:moamoa/core/widgets/moa_app_bar.dart';
import 'package:moamoa/core/widgets/moa_profile_avatar.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_status.dart';

import '../attendance_member_item.dart';
import '../attendance_status_display.dart';

/// 관리자가 일정의 출석을 체크하는 화면입니다. (Figma "출석 관리 · 관리자")
///
/// 일정, 상태별 인원(출석·지각·결석·미체크), 구성원마다 출석·지각·결석 칩을 보여줍니다.
/// 칩을 누르면 [onStatusPicked] 로 그 구성원과 고른 상태를 알립니다. 이미 고른 상태를 다시 누르면 알리지 않습니다.
/// 값([members])을 받아 그리기만 하고, 저장과 다시 불러오기, 일정 날짜 문구 만들기는 이 화면을 쓰는 쪽이 맡습니다.
class AttendanceManageView extends StatelessWidget {
  const AttendanceManageView({
    super.key,
    required this.scheduleTitle,
    required this.scheduleDateLabel,
    required this.members,
    required this.onStatusPicked,
  });

  final String scheduleTitle;

  /// 일정 날짜 문구. 예: 9월 9일(수)
  final String scheduleDateLabel;
  final List<AttendanceMemberItem> members;
  final void Function(AttendanceMemberItem member, AttendanceStatus status)
  onStatusPicked;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoaColors.page,
      appBar: MoaAppBar(),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text('출석 관리', style: MoaText.titleXl),
            ),
            _ScheduleCard(title: scheduleTitle, dateLabel: scheduleDateLabel),
            const SizedBox(height: 14),
            _StatusCounts(members: members),
            if (members.isNotEmpty) ...[
              const SizedBox(height: 14),
              _MemberGroup(members: members, onStatusPicked: onStatusPicked),
            ],
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                '누르는 즉시 저장돼요. 체크한 출석은 미체크로 되돌릴 수 없어요.',
                style: MoaText.caption.copyWith(color: MoaColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 출석을 체크하는 일정입니다. 예: 9월 9일(수) 스터디 회식
class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.title, required this.dateLabel});

  final String title;
  final String dateLabel;

  String get _label => '$dateLabel $title';

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 54),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: const BoxDecoration(
        color: MoaColors.fill,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Row(
        spacing: 10,
        children: [
          SvgPicture.asset('assets/icons/calendar_blank.svg'),
          Expanded(child: Text(_label, style: MoaText.bodyStrong)),
        ],
      ),
    );
  }
}

/// 출석·지각·결석·미체크 인원 칸 4개입니다.
class _StatusCounts extends StatelessWidget {
  const _StatusCounts({required this.members});

  final List<AttendanceMemberItem> members;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 6,
      children: [
        for (final status in AttendanceStatus.values)
          _CountCell(
            count: members.countOf(status),
            label: status.label,
            color: status.countColor,
          ),
        _CountCell(
          count: members.uncheckedCount,
          label: '미체크',
          color: MoaColors.textTertiary,
        ),
      ],
    );
  }
}

/// 인원 칸 하나입니다. 위에 인원, 아래에 상태 이름을 보여줍니다.
class _CountCell extends StatelessWidget {
  const _CountCell({
    required this.count,
    required this.label,
    required this.color,
  });

  final int count;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          color: MoaColors.fill,
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
        child: Column(
          spacing: 2,
          children: [
            Text('$count', style: MoaText.titleM.copyWith(color: color)),
            Text(
              label,
              style: MoaText.caption.copyWith(color: MoaColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// 구성원 목록 카드입니다. 줄 사이에 흰 구분선을 넣습니다.
class _MemberGroup extends StatelessWidget {
  const _MemberGroup({required this.members, required this.onStatusPicked});

  final List<AttendanceMemberItem> members;
  final void Function(AttendanceMemberItem member, AttendanceStatus status)
  onStatusPicked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: const BoxDecoration(
        color: MoaColors.fill,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      child: Column(
        children: [
          for (final (index, member) in members.indexed) ...[
            if (index > 0)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Divider(height: 1, thickness: 1, color: MoaColors.page),
              ),
            _MemberRow(
              member: member,
              onPicked: (status) => onStatusPicked(member, status),
            ),
          ],
        ],
      ),
    );
  }
}

/// 구성원 한 줄입니다. 왼쪽에 프로필과 이름, 오른쪽에 출석·지각·결석 칩을 놓습니다.
class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member, required this.onPicked});

  final AttendanceMemberItem member;
  final ValueChanged<AttendanceStatus> onPicked;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        spacing: 14,
        children: [
          MoaProfileAvatar(
            userName: member.userName,
            color: member.profileColor,
            size: 36,
          ),
          Expanded(
            child: Text(
              member.userName.profileDisplayName,
              style: MoaText.bodyStrong,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            spacing: 4,
            children: [
              for (final status in AttendanceStatus.values)
                _StatusChip(
                  status: status,
                  picked: status == member.status,
                  onTap: () => onPicked(status),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 출석 상태 칩입니다. 고르면 검정(결석은 빨강) 바탕에 흰 글씨, 아니면 흰 바탕입니다.
/// 이미 고른 칩은 다시 눌러도 아무 일도 하지 않습니다.
class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.status,
    required this.picked,
    required this.onTap,
  });

  final AttendanceStatus status;
  final bool picked;
  final VoidCallback onTap;

  static const _shape = StadiumBorder();

  Color get _background => picked ? status.pickedColor : MoaColors.page;

  TextStyle get _labelStyle => picked
      ? MoaText.captionStrong.copyWith(color: MoaColors.textInverse)
      : MoaText.caption.copyWith(color: MoaColors.textSecondary);

  VoidCallback? get _onTap => picked ? null : onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _background,
      shape: _shape,
      child: InkWell(
        onTap: _onTap,
        customBorder: _shape,
        child: Container(
          constraints: const BoxConstraints(minWidth: 46, minHeight: 32),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          alignment: Alignment.center,
          child: Text(status.label, style: _labelStyle),
        ),
      ),
    );
  }
}
