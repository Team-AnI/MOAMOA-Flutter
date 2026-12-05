import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/core/utils/moa_dialogs.dart';
import 'package:moamoa/core/utils/moa_snack_bar.dart';
import 'package:moamoa/core/widgets/moa_app_bar.dart';
import 'package:moamoa/features/schedule/presentation/schedule_navigation.dart';

import '../../domain/entities/vote.dart';
import '../../domain/entities/vote_status.dart';
import '../providers/vote_providers.dart';
import '../viewmodels/vote_confirm_state.dart';
import '../viewmodels/vote_confirm_status.dart';
import '../viewmodels/vote_submit_state.dart';
import '../viewmodels/vote_submit_status.dart';
import '../vote_display.dart';
import '../vote_format.dart';
import '../vote_id.dart';
import '../vote_navigation.dart';
import '../widgets/vote_colors.dart';
import '../widgets/vote_confirm_sheet.dart';
import '../widgets/vote_primary_button.dart';

/// 일정 투표 화면입니다. 후보 시간마다 가능 인원을 표로 보여주고, 관리자는 응답 현황을 보고 일정을 확정합니다.
/// (Figma "[P0] 일정 투표" 관리자 44:16095, 구성원 533:1120)
///
/// - 표: 열은 후보 날짜, 줄은 후보 시각입니다. 칸 숫자는 가능 인원이고 많을수록 진합니다. 내가 고른 칸은 테두리로 표시합니다.
/// - 내 가능 시간(관리자·구성원 모두): 투표 중이면 칸을 눌러 여러 개 고르고 "내 시간 저장" 으로 제출합니다.
///   마감 전에는 다시 제출해 고칠 수 있습니다. 하나도 고르지 않고 저장하면 "가능한 시간 없음" 으로 제출합니다.
///   마감·확정·취소된 투표는 칸을 눌러도 고를 수 없고 안내 문구를 보여줍니다. (API 5-3)
/// - 응답 현황: 관리자는 응답·미응답 수와 미응답 구성원 이름을, 구성원은 응답 인원만 봅니다.
/// - 확정(관리자): "일정 확정하기" → 확정 시트에서 후보를 고르면 확정하고, 성공하면 화면을 닫습니다.
///   일정 목록 갱신은 이 화면을 연 쪽(일정 목록)이 돌아올 때 합니다.
///   링크 등으로 바로 열려 닫을 화면이 없으면 일정 목록으로 이동합니다. ([finishVoteScreen])
///
/// 투표는 [voteProvider] 로 조회하고, 확정은 [voteConfirmProvider], 내 응답 제출은 [voteSubmitProvider] 가 관리합니다.
/// 어떤 칸을 골랐는지는 이 화면 안에서만 쓰는 값이라 화면 State 에 둡니다.
class VotePage extends ConsumerStatefulWidget {
  const VotePage({
    super.key,
    required this.meetingId,
    required this.scheduleId,
  });

  final int meetingId;
  final int scheduleId;

  @override
  ConsumerState<VotePage> createState() => _VotePageState();
}

class _VotePageState extends ConsumerState<VotePage> {
  /// 내가 고른 후보 시간입니다. 아직 건드리지 않았으면 null 이고, 이때는 서버에 저장된 내 선택을 보여줍니다.
  Set<DateTime>? _selected;

  VoteId get _id =>
      VoteId(meetingId: widget.meetingId, scheduleId: widget.scheduleId);

  /// 표에 보여주고 저장할 내 선택입니다.
  /// 고를 수 없는 투표는 서버에 저장된 내 선택만 보여주고, 고를 수 있으면 내가 고른 칸을 씁니다.
  Set<DateTime> _selectedOf(Vote vote) =>
      vote.votingOpen ? (_selected ?? vote.mineTimes) : vote.mineTimes;

  /// 칸을 눌렀을 때 할 일입니다. 칸을 고를 수 없으면 null 이라 칸을 누를 수 없습니다.
  /// 투표 중이어도 아래 동안에는 막습니다.
  /// - 저장 중([saving]): 칸을 바꾸면 보내는 선택과 화면 선택이 달라져, 저장됐다는 안내가 틀린 선택을 가리킵니다.
  /// - 다시 불러오는 중([refreshing]): 새 투표를 받기 전에 고른 칸은 지난 투표 기준입니다.
  ValueChanged<DateTime>? _onToggleOf(
    Vote vote, {
    required bool saving,
    required bool refreshing,
  }) => vote.votingOpen && !saving && !refreshing
      ? (time) => _toggle(vote, time)
      : null;

  /// 같은 route 에서 투표 번호만 바뀌면(go) 이 State 를 그대로 쓰므로, 이전 투표에서 고른 칸을 버립니다.
  /// 남겨 두면 새 투표 번호로 이전 투표의 선택을 저장합니다.
  @override
  void didUpdateWidget(VotePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.meetingId != widget.meetingId ||
        oldWidget.scheduleId != widget.scheduleId) {
      _selected = null;
    }
  }

  /// 칸을 누르면 고른 칸이면 빼고, 아니면 더합니다.
  void _toggle(Vote vote, DateTime meetingTime) {
    final next = {..._selectedOf(vote)};
    if (!next.remove(meetingTime)) next.add(meetingTime);
    setState(() => _selected = next);
  }

  /// 고른 칸을 내 응답으로 제출합니다. 하나도 고르지 않았으면 먼저 "가능한 시간 없음" 이 맞는지 묻습니다.
  Future<void> _save(Vote vote) async {
    // 팝업을 기다리는 사이 같은 route 에서 투표가 바뀔 수 있어(go), 보낼 투표를 지금 정해 둡니다.
    final id = _id;
    final selected = _selectedOf(vote);
    if (selected.isEmpty) {
      final confirmed = await showMoaConfirmDialog(
        context,
        title: '가능한 시간이 없다고 보낼까요?',
        confirmLabel: '보내기',
      );
      // 그 사이 다른 투표로 바뀌었으면 이전 투표에서 한 확인이므로 보내지 않습니다. 보내면 새 투표의 응답을 빈 선택으로 덮습니다.
      if (confirmed != true || !mounted || id != _id) return;
    }
    // 후보 순서(오름차순)대로 보냅니다.
    await ref.read(voteSubmitProvider(id).notifier).submit([
      for (final candidate in vote.candidates)
        if (selected.contains(candidate.meetingTime)) candidate.meetingTime,
    ]);
  }

  /// 제출 결과를 알립니다. 성공하면 저장했다고, 실패하면 서버 문구(없으면 기본 문구)를 보여줍니다.
  void _onSubmitChanged(VoteSubmitState? previous, VoteSubmitState next) {
    if (previous?.status == next.status) return;
    switch (next.status) {
      case VoteSubmitStatus.success:
        showMoaSnackBar(context, message: '내 시간을 저장했어요');
      case VoteSubmitStatus.failure:
        showMoaSnackBar(
          context,
          message: next.errorMessage ?? '내 시간을 저장하지 못했어요',
        );
      case _:
        break;
    }
  }

  /// 확정 상태가 바뀌면: 성공이면 화면을 끝내고, 실패하면 안내합니다.
  void _onConfirmChanged(
    BuildContext context,
    VoteConfirmState? previous,
    VoteConfirmState next,
  ) {
    if (previous?.status == next.status) return;
    if (next.status == VoteConfirmStatus.success) {
      finishVoteScreen(
        context,
        ref,
        meetingId: widget.meetingId,
        scheduleId: widget.scheduleId,
      );
    } else if (next.status == VoteConfirmStatus.failure) {
      showMoaSnackBar(context, message: next.errorMessage ?? '일정을 확정하지 못했어요');
    }
  }

  /// 상단 뒤로 버튼입니다. 확정하지 않고 나갈 때도 [finishVoteScreen] 으로 끝내, 링크로 바로 열린 경우 일정 목록으로 보냅니다.
  void _goBack() => finishVoteScreen(
    context,
    ref,
    meetingId: widget.meetingId,
    scheduleId: widget.scheduleId,
  );

  @override
  Widget build(BuildContext context) {
    ref.listen(
      voteConfirmProvider(_id),
      (previous, next) => _onConfirmChanged(context, previous, next),
    );
    ref.listen(voteSubmitProvider(_id), _onSubmitChanged);
    final saving = ref.watch(
      voteSubmitProvider(_id)
          .select((s) => s.status == VoteSubmitStatus.submitting),
    );
    final confirming = ref.watch(
      voteConfirmProvider(_id)
          .select((s) => s.status == VoteConfirmStatus.submitting),
    );
    final vote = ref.watch(voteProvider(_id));
    // 저장·확정 뒤 다시 불러오는 동안에는 지난 투표가 보입니다. 고른 칸이 없으면(다시 연 화면) 지난 내 선택을 보내게 되어
    // 방금 저장한 응답을 되돌리므로, 새 투표를 받을 때까지 칸 선택과 저장·확정을 막습니다.
    final refreshing = vote.isLoading;
    final isAdmin = ref.watch(voteAdminProvider(widget.meetingId));

    // 확정 중에 닫으면 목록이 결과를 받지 못해 갱신되지 않습니다.
    // 시스템 뒤로가기·스와이프는 PopScope 가, 상단 바 버튼(context.pop 이라 PopScope 를 거치지 않음)은 backEnabled 가 막습니다.
    return PopScope(
      canPop: !confirming,
      child: Scaffold(
        backgroundColor: MoaColors.page,
        // 공유 버튼은 투표를 불러온 뒤에만 보여줍니다.
        appBar: MoaAppBar(
          backEnabled: !confirming,
          onBack: _goBack,
          actions: [
            if (vote.value case final loaded?) _ShareButton(vote: loaded),
          ],
        ),
        body: SafeArea(
          // 저장·확정 뒤 다시 불러오는 동안에도 화면을 그대로 두어 고른 칸이 깜빡이지 않게 합니다.
          child: vote.when(
            skipLoadingOnReload: true,
            data: (vote) => Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Heading(vote: vote, isAdmin: isAdmin),
                        _CandidateTable(
                          vote: vote,
                          isAdmin: isAdmin,
                          selected: _selectedOf(vote),
                          onToggle: _onToggleOf(
                            vote,
                            saving: saving,
                            refreshing: refreshing,
                          ),
                        ),
                        _ResponsesCard(id: _id, vote: vote),
                      ],
                    ),
                  ),
                ),
                _ActionBar(
                  id: _id,
                  vote: vote,
                  refreshing: refreshing,
                  onSave: () => _save(vote),
                ),
              ],
            ),
            error: (e, _) => _Message(
              text: e.voteErrorMessage,
              onRetry: () => ref.invalidate(voteProvider(_id)),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
        ),
      ),
    );
  }
}

/// 오른쪽 위의 공유 버튼입니다. (Figma "ph:share-network")
///
/// 공유할 링크가 아직 없어서, 지금은 투표 이름과 상태를 문구로 복사합니다.
/// 공유 시트와 링크는 공유 동작이 정해지면 이어서 붙입니다. (#124)
class _ShareButton extends StatelessWidget {
  const _ShareButton({required this.vote});

  final Vote vote;

  Future<void> _share(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: vote.shareText));
    if (!context.mounted) return;
    showMoaSnackBar(context, message: '투표 내용을 복사했어요');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: IconButton(
        tooltip: '공유',
        onPressed: () => _share(context),
        style: IconButton.styleFrom(
          backgroundColor: MoaColors.fill,
          fixedSize: const Size(40, 40),
        ),
        icon: SvgPicture.asset(
          'assets/icons/share_network.svg',
          width: 20,
          height: 20,
        ),
      ),
    );
  }
}

/// 상태 알약(예: 투표 중 · 9월 20일 마감), 일정 이름, 상태별 안내 문구입니다.
/// 알약은 글자 너비만큼만 차지합니다.
class _Heading extends StatelessWidget {
  const _Heading({required this.vote, required this.isAdmin});

  final Vote vote;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final (pillBackground, pillForeground) = vote.statusPillColors;
    final subtitle = vote.subtitleFor(isAdmin: isAdmin);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Container(
            height: 26,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: pillBackground,
              borderRadius: const BorderRadius.all(Radius.circular(9999)),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                vote.statusLabelFor(isAdmin: isAdmin),
                style: MoaText.captionStrong.copyWith(color: pillForeground),
              ),
            ),
          ),
          Text(vote.title, style: MoaText.titleXl),
          Text(
            subtitle,
            style: MoaText.body.copyWith(color: MoaColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// 후보 표와 색 안내입니다. 열은 후보 날짜, 줄은 후보 시각이고, 그 날짜·시각에 후보가 없으면 빈 칸입니다.
/// (Figma "후보가 많을 때")
///
/// - 날짜가 [voteFlexDates] 개 이하이면 칸이 표 폭을 나눠 채우고, 더 많으면 칸을 [_wideCellWidth] 로 두고 옆으로 넘깁니다.
/// - 시각 줄이 많아 높이가 [_maxBodyHeight] 를 넘으면 그 높이로 고정하고 위아래로 넘깁니다.
/// - 날짜 머리줄과 시각 열은 제자리에 두고, 칸 영역을 넘기면 같은 만큼 따라갑니다.
/// 화면에서 한 단계만 나누므로, 50줄을 넘어도 안에서 다시 나누지 않고 구역을 주석으로 표시합니다.
class _CandidateTable extends StatefulWidget {
  const _CandidateTable({
    required this.vote,
    required this.isAdmin,
    required this.selected,
    required this.onToggle,
  });

  final Vote vote;
  final bool isAdmin;

  /// 테두리로 표시할 내 선택
  final Set<DateTime> selected;

  /// 칸을 눌렀을 때. null 이면 고를 수 없는 투표라 칸이 눌리지 않습니다.
  final ValueChanged<DateTime>? onToggle;

  @override
  State<_CandidateTable> createState() => _CandidateTableState();
}

class _CandidateTableState extends State<_CandidateTable> {
  /// 시각 열 너비
  static const _timeWidth = 44.0;

  /// 날짜가 많을 때 날짜 칸 너비
  static const _wideCellWidth = 76.0;

  /// 칸 영역의 가장 큰 높이. 시각 줄이 6.5개 보이는 높이입니다.
  static const _maxBodyHeight = 286.0;

  static const _gap = 6.0;
  static const _headerHeight = 16.0;
  static const _cellHeight = 38.0;

  static const _cellRadius = BorderRadius.all(Radius.circular(12));
  static const _swatchRadius = BorderRadius.all(Radius.circular(4));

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

  @override
  Widget build(BuildContext context) {
    final vote = widget.vote;
    final isAdmin = widget.isAdmin;
    final dates = vote.candidateDates;
    final times = vote.candidateTimes;
    final captionStyle = MoaText.caption.copyWith(
      color: MoaColors.textSecondary,
    );

    return Opacity(
      opacity: vote.tableOpacity,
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
                // 칸 영역 폭에서 날짜 칸 너비를 정합니다.
                final viewportWidth = constraints.maxWidth - _timeWidth - _gap;
                final dateCount = math.max(dates.length, 1);
                final cellWidth = dates.length <= voteFlexDates
                    ? (viewportWidth - _gap * (dateCount - 1)) / dateCount
                    : _wideCellWidth;
                final contentHeight =
                    times.length * _cellHeight +
                    math.max(times.length - 1, 0) * _gap;
                final bodyHeight = math.min(contentHeight, _maxBodyHeight);

                return Column(
                  spacing: _gap,
                  children: [
                    // 날짜 머리줄 (고정, 옆으로만 따라감)
                    SizedBox(
                      height: _headerHeight,
                      child: Row(
                        spacing: _gap,
                        children: [
                          const SizedBox(width: _timeWidth),
                          Expanded(
                            child: SingleChildScrollView(
                              controller: _datesX,
                              scrollDirection: Axis.horizontal,
                              physics: const NeverScrollableScrollPhysics(),
                              child: Row(
                                spacing: _gap,
                                children: [
                                  for (final date in dates)
                                    SizedBox(
                                      width: cellWidth,
                                      child: Text(
                                        date.shortDateLabel,
                                        textAlign: TextAlign.center,
                                        style: MoaText.captionStrong.copyWith(
                                          color: MoaColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 시각 열(고정, 위아래로만 따라감)과 칸 영역(가로·세로로 넘김)
                    SizedBox(
                      height: bodyHeight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: _gap,
                        children: [
                          SizedBox(
                            width: _timeWidth,
                            child: SingleChildScrollView(
                              controller: _timesY,
                              physics: const NeverScrollableScrollPhysics(),
                              child: Column(
                                spacing: _gap,
                                children: [
                                  for (final time in times)
                                    SizedBox(
                                      height: _cellHeight,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          time.hhmm,
                                          style: captionStyle,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: _GridScrollbar(
                              controller: _gridX,
                              orientation: ScrollbarOrientation.bottom,
                              depth: 1,
                              child: _GridScrollbar(
                                controller: _gridY,
                                orientation: ScrollbarOrientation.right,
                                depth: 0,
                                child: SingleChildScrollView(
                                  key: const Key('vote-grid'),
                                  controller: _gridY,
                                  child: SingleChildScrollView(
                                    controller: _gridX,
                                    scrollDirection: Axis.horizontal,
                                    child: Column(
                                      spacing: _gap,
                                      children: [
                                        for (final time in times)
                                          Row(
                                            spacing: _gap,
                                            children: [
                                              for (final date in dates)
                                                SizedBox(
                                                  width: cellWidth,
                                                  height: _cellHeight,
                                                  child: switch (vote
                                                      .candidateAt(
                                                        date,
                                                        time,
                                                      )) {
                                                    null => null,
                                                    final candidate => Semantics(
                                                      button:
                                                          widget.onToggle !=
                                                          null,
                                                      selected: widget.selected
                                                          .contains(
                                                            candidate
                                                                .meetingTime,
                                                          ),
                                                      child: GestureDetector(
                                                        onTap:
                                                            widget.onToggle ==
                                                                null
                                                            ? null
                                                            : () => widget.onToggle!(
                                                                candidate
                                                                    .meetingTime,
                                                              ),
                                                        child: Opacity(
                                                          opacity: vote
                                                              .cellOpacityOf(
                                                                candidate,
                                                                isAdmin:
                                                                    isAdmin,
                                                              ),
                                                          child: Container(
                                                            alignment: Alignment
                                                                .center,
                                                            decoration: BoxDecoration(
                                                              color: vote
                                                                  .heatColorOf(
                                                                    candidate,
                                                                  ),
                                                              borderRadius:
                                                                  _cellRadius,
                                                              border: voteSelectionBorder(
                                                                selected: widget
                                                                    .selected
                                                                    .contains(
                                                                      candidate
                                                                          .meetingTime,
                                                                    ),
                                                              ),
                                                            ),
                                                            child: Text(
                                                              '${candidate.availableCount}',
                                                              style: MoaText
                                                                  .bodyStrong
                                                                  .copyWith(
                                                                    color: vote
                                                                        .heatTextColorOf(
                                                                          candidate,
                                                                        ),
                                                                  ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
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
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            // 색 안내: 적음 → 많음, 내 선택
            Row(
              spacing: 4,
              children: [
                Text('적음', style: captionStyle),
                for (final color in VoteColors.heat.skip(1))
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: _swatchRadius,
                    ),
                  ),
                Text('많음', style: captionStyle),
                const Spacer(),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    borderRadius: _swatchRadius,
                    border: Border.all(color: MoaColors.textPrimary, width: 2),
                  ),
                ),
                Text('내 선택', style: captionStyle),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 투표 표 칸 영역의 스크롤바입니다. 시안처럼 얇은 회색 막대입니다.
class _GridScrollbar extends StatelessWidget {
  const _GridScrollbar({
    required this.controller,
    required this.orientation,
    required this.depth,
    required this.child,
  });

  final ScrollController controller;
  final ScrollbarOrientation orientation;

  /// 이 막대가 따라갈 스크롤의 깊이입니다. 칸 영역은 세로 스크롤 안에 가로 스크롤이 있어 세로는 0, 가로는 1 입니다.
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
      thumbColor: VoteColors.textDisabled,
      child: child,
    );
  }
}

/// 응답 현황 카드입니다. 관리자는 응답·미응답 수와 미응답 구성원 이름(API 5-4)을, 구성원은 응답 인원만 봅니다.
/// 참여 가능·불참 구분은 정해지지 않아 응답 여부만 보여줍니다.
class _ResponsesCard extends ConsumerWidget {
  const _ResponsesCard({required this.id, required this.vote});

  final VoteId id;
  final Vote vote;

  static const _decoration = BoxDecoration(
    color: MoaColors.fill,
    borderRadius: BorderRadius.all(Radius.circular(24)),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = Text('응답 현황', style: MoaText.bodyStrong);
    final countStyle = MoaText.subStrong.copyWith(color: MoaColors.accentText);

    // 구성원: 응답 인원만. 응답 현황 조회(5-4)는 관리자만 할 수 있어 부르지 않습니다.
    if (!ref.watch(voteAdminProvider(id.meetingId))) {
      return Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(16),
        decoration: _decoration,
        child: Row(
          children: [
            Expanded(child: title),
            Text(vote.respondedSummaryLabel, style: countStyle),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: _decoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            children: [
              Expanded(child: title),
              Text(vote.respondedLabel, style: countStyle),
            ],
          ),
          // 응답 / 미응답 수
          Row(
            spacing: 8,
            children: [
              for (final (count, label, color) in [
                (vote.respondedCount, '응답', MoaColors.accentText),
                (vote.unrespondedCount, '미응답', MoaColors.textTertiary),
              ])
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: const BoxDecoration(
                      color: MoaColors.raised,
                      borderRadius: BorderRadius.all(Radius.circular(18)),
                    ),
                    child: Column(
                      spacing: 2,
                      children: [
                        Text(
                          '$count',
                          style: MoaText.titleM.copyWith(color: color),
                        ),
                        Text(
                          label,
                          style: MoaText.caption.copyWith(
                            color: MoaColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          _UnrespondedNames(id: id),
        ],
      ),
    );
  }
}

/// 미응답 구성원 이름입니다. 응답 현황 조회(5-4)는 투표 조회(5-2)와 따로 실패할 수 있어서
/// 불러오는 중·실패·모두 응답함을 구분합니다. 투표 표와 응답 수는 이 조회와 상관없이 그대로 보입니다.
class _UnrespondedNames extends ConsumerWidget {
  const _UnrespondedNames({required this.id});

  final VoteId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = MoaText.sub.copyWith(color: MoaColors.textSecondary);
    final responses = ref.watch(voteResponsesProvider(id));

    if (responses.hasError && !responses.isLoading) {
      return Row(
        children: [
          Expanded(child: Text('미응답 이름을 불러오지 못했어요', style: style)),
          TextButton(
            onPressed: () => ref.invalidate(voteResponsesProvider(id)),
            child: const Text('다시 시도'),
          ),
        ],
      );
    }
    if (responses.value case final loaded?) {
      final names = loaded.unrespondedNamesLabel;
      // 모두 응답했으면 보여줄 이름이 없습니다.
      return names == null
          ? const SizedBox.shrink()
          : Text(names, style: style);
    }
    return Text('미응답 이름을 불러오는 중이에요', style: style);
  }
}

/// 화면 아래 버튼 줄입니다.
/// - "내 시간 저장": 고를 수 있는 투표(투표 중, 마감 전)에서 관리자·구성원 모두에게 보입니다.
/// - "일정 확정하기": 관리자에게만, 확정할 수 있는 투표에서 보입니다.
/// - 확정된 투표는 모두에게 "일정 보기" 하나만 보여줍니다. (Figma 확정됨)
/// 저장이나 확정이 진행 중이거나 투표를 다시 불러오는 중이면 두 버튼 모두 눌리지 않습니다.
class _ActionBar extends ConsumerWidget {
  const _ActionBar({
    required this.id,
    required this.vote,
    required this.refreshing,
    required this.onSave,
  });

  final VoteId id;
  final Vote vote;

  /// 투표를 다시 불러오는 중입니다. [vote] 는 지난 값입니다.
  final bool refreshing;
  final VoidCallback onSave;

  /// 확정 시트에서 후보를 고르면 확정을 요청합니다. 그냥 닫으면 그대로 둡니다.
  Future<void> _openConfirmSheet(BuildContext context, WidgetRef ref) async {
    final meetingTime = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      // 전체 높이로 열릴 때 상태바·Dynamic Island 아래에서 시작하도록 합니다.
      useSafeArea: true,
      backgroundColor: MoaColors.page,
      barrierColor: MoaColors.scrim,
      shape: const RoundedRectangleBorder(),
      builder: (_) => VoteConfirmSheet(candidates: vote.rankedCandidates),
    );
    if (meetingTime == null || !context.mounted) return;
    ref.read(voteConfirmProvider(id).notifier).confirm(meetingTime);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(voteAdminProvider(id.meetingId));
    final confirming = ref.watch(
      voteConfirmProvider(id)
          .select((s) => s.status == VoteConfirmStatus.submitting),
    );
    if (vote.status == VoteStatus.confirmed) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        // 확정된 일정의 상세로 바꿉니다. 앞서 본 상세가 남아 있어도 확정된 일시를 다시 불러옵니다.
        child: VotePrimaryButton(
          label: '일정 보기',
          onPressed: () => replaceWithScheduleDetail(
            context,
            ref,
            meetingId: id.meetingId,
            scheduleId: id.scheduleId,
          ),
        ),
      );
    }
    // 마감된 투표: 구성원은 안내와 누를 수 없는 저장 버튼을 봅니다. (Figma 마감됨 구성원)
    if (vote.status == VoteStatus.voting && !vote.votingOpen && !isAdmin) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          spacing: 10,
          children: [
            Text(
              '투표가 마감됐어요. 관리자가 일정을 확정하면 알려 드릴게요.',
              textAlign: TextAlign.center,
              style: MoaText.caption.copyWith(color: MoaColors.textSecondary),
            ),
            const VotePrimaryButton(label: '내 시간 저장', onPressed: null),
          ],
        ),
      );
    }
    final saving = ref.watch(
      voteSubmitProvider(id)
          .select((s) => s.status == VoteSubmitStatus.submitting),
    );
    final busy = confirming || saving || refreshing;
    final canConfirm = isAdmin && vote.canConfirm;
    if (!vote.votingOpen && !canConfirm) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Row(
        spacing: 8,
        children: [
          if (vote.votingOpen)
            Expanded(
              child: VotePrimaryButton(
                label: '내 시간 저장',
                // 관리자는 확정이 주 버튼이라 저장은 회색으로 둡니다. (Figma 관리자)
                secondary: canConfirm,
                onPressed: busy ? null : onSave,
              ),
            ),
          if (canConfirm)
            Expanded(
              child: VotePrimaryButton(
                label: '일정 확정하기',
                onPressed: busy ? null : () => _openConfirmSheet(context, ref),
              ),
            ),
        ],
      ),
    );
  }
}

/// 화면 가운데의 안내 문구와 "다시 시도" 버튼입니다.
class _Message extends StatelessWidget {
  const _Message({required this.text, required this.onRetry});

  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: MoaText.body.copyWith(color: MoaColors.textTertiary),
          ),
          TextButton(onPressed: onRetry, child: const Text('다시 시도')),
        ],
      ),
    );
  }
}
