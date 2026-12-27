import 'package:flutter/material.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/core/widgets/moa_profile_avatar.dart';

import '../schedule_responder.dart';

/// 일정 상세의 참석 응답 영역입니다. (Figma "참석 응답")
///
/// 위에 "참석 응답"과 응답한 인원(`7/8명 응답`), 그 아래 참석·불참·미정·미응답 인원을 보여줍니다.
/// [attendees] 가 있으면(관리자 화면) 참석하는 구성원의 프로필을 겹쳐서 보여주고, null 이면(구성원 화면) 그 줄은 없습니다.
class ScheduleResponseSection extends StatelessWidget {
  const ScheduleResponseSection({
    super.key,
    required this.attendingCount,
    required this.notAttendingCount,
    required this.undecidedCount,
    required this.noResponseCount,
    this.attendees,
  });

  final int attendingCount;
  final int notAttendingCount;
  final int undecidedCount;
  final int noResponseCount;

  /// 참석하는 구성원. 관리자 화면에서만 넘깁니다.
  final List<ScheduleResponder>? attendees;

  int get _totalCount =>
      attendingCount + notAttendingCount + undecidedCount + noResponseCount;

  /// 예: 7/8명 응답
  String get _respondedLabel =>
      '${_totalCount - noResponseCount}/$_totalCount명 응답';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('참석 응답', style: MoaText.titleM),
              Text(
                _respondedLabel,
                style: MoaText.subStrong.copyWith(color: MoaColors.accentText),
              ),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              _ResponseCount(
                count: attendingCount,
                label: '참석',
                color: MoaColors.accentText,
              ),
              _ResponseCount(
                count: notAttendingCount,
                label: '불참',
                color: MoaColors.textPrimary,
              ),
              _ResponseCount(
                count: undecidedCount,
                label: '미정',
                color: MoaColors.textPrimary,
              ),
              _ResponseCount(
                count: noResponseCount,
                label: '미응답',
                color: MoaColors.textTertiary,
              ),
            ],
          ),
          if (attendees case final attendees? when attendees.isNotEmpty)
            _AttendeeAvatars(attendees: attendees),
        ],
      ),
    );
  }
}

/// 인원 칸 하나입니다. 위에 인원, 아래에 응답 이름을 보여줍니다.
class _ResponseCount extends StatelessWidget {
  const _ResponseCount({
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

/// 참석하는 구성원의 프로필(지름 [_size])을 옆 사람과 8 만큼 겹쳐 놓습니다.
/// [_maxShown]명까지 보여주고, 넘으면 나머지 인원은 `+N` 으로 줄입니다.
class _AttendeeAvatars extends StatelessWidget {
  const _AttendeeAvatars({required this.attendees});

  final List<ScheduleResponder> attendees;

  static const _maxShown = 6;
  static const _size = 32.0;
  static const _step = 24.0;

  List<ScheduleResponder> get _shown => attendees.take(_maxShown).toList();

  String? get _moreLabel =>
      attendees.length > _maxShown ? '+${attendees.length - _maxShown}' : null;

  double get _stackWidth => _size + _step * (_shown.length - 1);

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        SizedBox(
          width: _stackWidth,
          height: _size,
          child: Stack(
            children: [
              for (final (index, attendee) in _shown.indexed)
                Positioned(
                  left: _step * index,
                  child: _BorderedAvatar(attendee: attendee),
                ),
            ],
          ),
        ),
        if (_moreLabel case final more?)
          Text(
            more,
            style: MoaText.subStrong.copyWith(color: MoaColors.textTertiary),
          ),
      ],
    );
  }
}

/// 겹쳐도 구분되게 흰 테두리(2)를 두른 프로필 동그라미입니다.
class _BorderedAvatar extends StatelessWidget {
  const _BorderedAvatar({required this.attendee});

  final ScheduleResponder attendee;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(
        color: MoaColors.page,
        shape: BoxShape.circle,
      ),
      child: MoaProfileAvatar(
        userName: attendee.userName,
        color: attendee.profileColor,
        size: 28,
      ),
    );
  }
}
