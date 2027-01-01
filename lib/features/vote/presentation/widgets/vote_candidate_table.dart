import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

import '../../domain/entities/vote.dart';
import '../../domain/entities/vote_candidate.dart';
import '../vote_display.dart';
import '../vote_format.dart';
import 'vote_colors.dart';

/// 후보 표와 색 안내입니다. 열은 후보 날짜, 줄은 후보 시각이고, 그 날짜·시각에 후보가 없으면 빈 칸입니다.
/// (Figma "[P0] 일정 투표" 표, "후보가 많을 때")
///
/// - 칸 숫자는 가능 인원이고 많을수록 진합니다. [selected] 에 든 후보 시간은 테두리로 표시합니다.
/// - [onToggle] 이 있으면 칸을 눌러 그 후보 시간을 알립니다. null 이면 칸이 눌리지 않습니다.
/// - 날짜가 [voteFlexDates] 개 이하이면 칸이 표 폭을 나눠 채우고, 더 많으면 칸을 [_wideCellWidth] 로 두고 옆으로 넘깁니다.
/// - 시각 줄이 많아 높이가 [_maxBodyHeight] 를 넘으면 그 높이로 고정하고 위아래로 넘깁니다.
/// - 날짜 머리줄과 시각 열은 제자리에 두고, 칸 영역을 넘기면 같은 만큼 따라갑니다.
class VoteCandidateTable extends StatefulWidget {
  const VoteCandidateTable({
    super.key,
    required this.vote,
    required this.isAdmin,
    required this.selected,
    required this.onToggle,
  });

  final Vote vote;
  final bool isAdmin;

  /// 테두리로 표시할 내 선택
  final Set<DateTime> selected;

  /// 칸을 누르면 그 후보 시간을 넘깁니다. null 이면 고를 수 없는 상태라 칸이 눌리지 않습니다.
  final ValueChanged<DateTime>? onToggle;

  @override
  State<VoteCandidateTable> createState() => _VoteCandidateTableState();
}

/// 날짜 머리줄·시각 열이 칸 영역을 따라가도록 스크롤 컨트롤러 4개를 들고 있습니다.
class _VoteCandidateTableState extends State<VoteCandidateTable> {
  /// 시각 열 너비
  static const _timeWidth = 44.0;

  /// 날짜가 많을 때 날짜 칸 너비
  static const _wideCellWidth = 76.0;

  /// 칸 영역의 가장 큰 높이. 시각 줄이 6.5개 보이는 높이입니다.
  static const _maxBodyHeight = 286.0;

  /// 날짜 머리줄과 시각 열은 직접 넘기지 않고, 칸 영역([_gridX], [_gridY])을 따라갑니다.
  final _datesX = ScrollController();
  final _timesY = ScrollController();
  final _gridX = ScrollController();
  final _gridY = ScrollController();

  @override
  void initState() {
    super.initState();
    _gridX.addListener(() => _follow(_datesX, _gridX));
    _gridY.addListener(() => _follow(_timesY, _gridY));
  }

  @override
  void dispose() {
    _datesX.dispose();
    _timesY.dispose();
    _gridX.dispose();
    _gridY.dispose();
    super.dispose();
  }

  /// [follower] 를 [leader] 와 같은 위치로 옮깁니다.
  void _follow(ScrollController follower, ScrollController leader) {
    if (!follower.hasClients || !leader.hasClients) return;
    final target = leader.offset.clamp(
      follower.position.minScrollExtent,
      follower.position.maxScrollExtent,
    );
    if (follower.offset != target) follower.jumpTo(target);
  }

  /// 칸 영역 폭에서 날짜 칸 너비를 정합니다.
  double _cellWidthFor(double maxWidth) {
    final dates = widget.vote.candidateDates;
    if (dates.length > voteFlexDates) return _wideCellWidth;
    final viewportWidth = maxWidth - _timeWidth - _TableMetrics.gap;
    final dateCount = math.max(dates.length, 1);
    return (viewportWidth - _TableMetrics.gap * (dateCount - 1)) / dateCount;
  }

  /// 칸 영역 높이. 시각 줄이 많으면 [_maxBodyHeight] 로 고정합니다.
  double get _bodyHeight {
    final count = widget.vote.candidateTimes.length;
    final contentHeight =
        count * _TableMetrics.cellHeight +
        math.max(count - 1, 0) * _TableMetrics.gap;
    return math.min(contentHeight, _maxBodyHeight);
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: widget.vote.tableOpacity,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: const BoxDecoration(
          color: MoaColors.fill,
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
        child: Column(
          spacing: 10,
          children: [
            LayoutBuilder(
              builder: (_, constraints) {
                final cellWidth = _cellWidthFor(constraints.maxWidth);
                return Column(
                  spacing: _TableMetrics.gap,
                  children: [
                    _DateHeader(
                      dates: widget.vote.candidateDates,
                      cellWidth: cellWidth,
                      timeWidth: _timeWidth,
                      controller: _datesX,
                    ),
                    SizedBox(
                      height: _bodyHeight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: _TableMetrics.gap,
                        children: [
                          _TimeColumn(
                            times: widget.vote.candidateTimes,
                            width: _timeWidth,
                            controller: _timesY,
                          ),
                          Expanded(
                            child: _Grid(
                              vote: widget.vote,
                              isAdmin: widget.isAdmin,
                              selected: widget.selected,
                              onToggle: widget.onToggle,
                              cellWidth: cellWidth,
                              horizontal: _gridX,
                              vertical: _gridY,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            const _Legend(),
          ],
        ),
      ),
    );
  }
}

/// 표 칸 크기와 간격입니다.
abstract final class _TableMetrics {
  static const gap = 6.0;
  static const headerHeight = 16.0;
  static const cellHeight = 38.0;
}

/// 날짜 머리줄입니다. 직접 넘기지 않고 칸 영역의 가로 스크롤을 따라갑니다.
class _DateHeader extends StatelessWidget {
  const _DateHeader({
    required this.dates,
    required this.cellWidth,
    required this.timeWidth,
    required this.controller,
  });

  final List<DateTime> dates;
  final double cellWidth;
  final double timeWidth;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final style = MoaText.captionStrong.copyWith(
      color: MoaColors.textSecondary,
    );
    return SizedBox(
      height: _TableMetrics.headerHeight,
      child: Row(
        spacing: _TableMetrics.gap,
        children: [
          SizedBox(width: timeWidth),
          Expanded(
            child: SingleChildScrollView(
              controller: controller,
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(
                spacing: _TableMetrics.gap,
                children: [
                  for (final date in dates)
                    SizedBox(
                      width: cellWidth,
                      child: Text(
                        date.shortDateLabel,
                        textAlign: TextAlign.center,
                        style: style,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 시각 열입니다. 직접 넘기지 않고 칸 영역의 세로 스크롤을 따라갑니다.
class _TimeColumn extends StatelessWidget {
  const _TimeColumn({
    required this.times,
    required this.width,
    required this.controller,
  });

  final List<Duration> times;
  final double width;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final style = MoaText.caption.copyWith(color: MoaColors.textSecondary);
    return SizedBox(
      width: width,
      child: SingleChildScrollView(
        controller: controller,
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          spacing: _TableMetrics.gap,
          children: [
            for (final time in times)
              SizedBox(
                height: _TableMetrics.cellHeight,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(time.hhmm, style: style),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 칸 영역입니다. 가로·세로로 넘기고, 시안처럼 얇은 회색 스크롤바를 붙입니다.
/// 세로 스크롤 안에 가로 스크롤이 있어 세로 막대는 깊이 0, 가로 막대는 깊이 1 의 알림을 따라갑니다.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.vote,
    required this.isAdmin,
    required this.selected,
    required this.onToggle,
    required this.cellWidth,
    required this.horizontal,
    required this.vertical,
  });

  final Vote vote;
  final bool isAdmin;
  final Set<DateTime> selected;
  final ValueChanged<DateTime>? onToggle;
  final double cellWidth;
  final ScrollController horizontal;
  final ScrollController vertical;

  @override
  Widget build(BuildContext context) {
    final dates = vote.candidateDates;
    return _GridScrollbar(
      controller: horizontal,
      orientation: ScrollbarOrientation.bottom,
      depth: 1,
      child: _GridScrollbar(
        controller: vertical,
        orientation: ScrollbarOrientation.right,
        depth: 0,
        child: SingleChildScrollView(
          key: const Key('vote-grid'),
          controller: vertical,
          child: SingleChildScrollView(
            controller: horizontal,
            scrollDirection: Axis.horizontal,
            child: Column(
              spacing: _TableMetrics.gap,
              children: [
                for (final time in vote.candidateTimes)
                  Row(
                    spacing: _TableMetrics.gap,
                    children: [
                      for (final date in dates)
                        SizedBox(
                          width: cellWidth,
                          height: _TableMetrics.cellHeight,
                          child: switch (vote.candidateAt(date, time)) {
                            null => null,
                            final candidate => _Cell(
                              vote: vote,
                              candidate: candidate,
                              isAdmin: isAdmin,
                              selected: selected.contains(
                                candidate.meetingTime,
                              ),
                              onToggle: onToggle,
                            ),
                          },
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 칸 영역의 스크롤바입니다. 시안처럼 얇은 회색 막대입니다.
class _GridScrollbar extends StatelessWidget {
  const _GridScrollbar({
    required this.controller,
    required this.orientation,
    required this.depth,
    required this.child,
  });

  final ScrollController controller;
  final ScrollbarOrientation orientation;

  /// 이 막대가 따라갈 스크롤의 깊이입니다.
  final int depth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RawScrollbar(
      controller: controller,
      scrollbarOrientation: orientation,
      notificationPredicate: (n) => n.depth == depth,
      thumbVisibility: true,
      thickness: 3,
      radius: const Radius.circular(2),
      thumbColor: MoaColors.onDarkSecondary,
      child: child,
    );
  }
}

/// 후보 칸 하나입니다. 가능 인원에 따라 색이 진해지고, 내가 고른 칸은 테두리가 있습니다.
/// [onToggle] 이 있으면 눌러서 고르거나 뺄 수 있습니다.
class _Cell extends StatelessWidget {
  const _Cell({
    required this.vote,
    required this.candidate,
    required this.isAdmin,
    required this.selected,
    required this.onToggle,
  });

  final Vote vote;
  final VoteCandidate candidate;
  final bool isAdmin;
  final bool selected;
  final ValueChanged<DateTime>? onToggle;

  static const _radius = BorderRadius.all(Radius.circular(12));
  static final _selectedBorder = Border.all(
    color: MoaColors.textPrimary,
    width: 2,
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onToggle != null,
      selected: selected,
      child: GestureDetector(
        onTap: switch (onToggle) {
          final toggle? => () => toggle(candidate.meetingTime),
          null => null,
        },
        child: Opacity(
          opacity: vote.cellOpacityOf(candidate, isAdmin: isAdmin),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: vote.heatColorOf(candidate),
              borderRadius: _radius,
              border: selected ? _selectedBorder : null,
            ),
            child: Text(
              '${candidate.availableCount}',
              style: MoaText.bodyStrong.copyWith(
                color: vote.heatTextColorOf(candidate),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 색 안내입니다. 적음 → 많음, 내 선택.
class _Legend extends StatelessWidget {
  const _Legend();

  static const _radius = BorderRadius.all(Radius.circular(4));

  @override
  Widget build(BuildContext context) {
    final style = MoaText.caption.copyWith(color: MoaColors.textSecondary);
    return Row(
      spacing: 4,
      children: [
        Text('적음', style: style),
        for (final color in VoteColors.heat.skip(1))
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, borderRadius: _radius),
          ),
        Text('많음', style: style),
        const Spacer(),
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            borderRadius: _radius,
            border: Border.all(color: MoaColors.textPrimary, width: 2),
          ),
        ),
        Text('내 선택', style: style),
      ],
    );
  }
}
