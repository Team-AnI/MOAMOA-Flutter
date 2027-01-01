import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/core/utils/moa_dialogs.dart';
import 'package:moamoa/core/widgets/moa_app_bar.dart';

import '../../domain/entities/vote.dart';
import '../../domain/entities/vote_responses.dart';
import '../vote_display.dart';
import 'vote_candidate_table.dart';
import 'vote_confirm_sheet.dart';
import 'vote_primary_button.dart';
import 'vote_secondary_button.dart';

/// 일정 투표 화면입니다. 후보 시간마다 가능 인원을 표로 보여주고, 투표 중이면 내 가능 시간을 골라 저장합니다.
/// 관리자는 응답 현황을 보고 일정을 확정합니다.
/// (Figma "[P0] 일정 투표" 관리자 44:16095, 구성원 533:1120, 가능한 시간 없음 팝업 533:1223, 확정 시트 44:16198)
///
/// - 표: 열은 후보 날짜, 줄은 후보 시각입니다. 내 선택은 테두리로 표시합니다.
/// - 내 가능 시간(관리자·구성원 모두): 투표 중이고 마감 전이면 칸을 눌러 여러 개 고르고 "내 시간 저장" 으로 [onSave] 를 부릅니다.
///   하나도 고르지 않고 저장하면 "가능한 시간이 없다고 보낼까요?" 를 묻고, 보내기를 누르면 빈 목록으로 부릅니다.
///   마감·확정·취소된 투표는 칸이 눌리지 않고 서버에 저장된 내 선택만 보여줍니다.
/// - 응답 현황: 관리자는 응답·미응답 수와 미응답 구성원 이름을, 구성원은 응답 인원만 봅니다.
/// - 확정(관리자): "일정 확정하기" → 확정 시트에서 후보를 고르면 [onConfirm] 으로 그 후보 시간을 알립니다.
///
/// 불러온 투표([vote])와 저장·확정 중인지([saving]·[confirming])를 받아 그립니다.
/// 어떤 칸을 골랐는지는 이 화면 안에서만 쓰는 값이라 화면 State 가 들고 있습니다.
/// 투표 조회·저장·확정 요청·화면 닫기는 이 화면을 쓰는 쪽이 맡습니다.
/// 저장·확정 중에는 칸을 바꾸거나 다시 저장·확정할 수 없고, 확정 중에는 화면도 닫을 수 없습니다.
class VoteResultView extends StatefulWidget {
  const VoteResultView({
    super.key,
    required this.vote,
    required this.isAdmin,
    required this.responses,
    required this.saving,
    required this.confirming,
    required this.onRetryResponses,
    required this.onSave,
    required this.onConfirm,
  });

  final Vote vote;
  final bool isAdmin;

  /// 응답 현황 조회(5-4) 결과. 관리자만 조회할 수 있어 구성원 화면에서는 null 입니다.
  /// 투표 조회(5-2)와 따로 실패할 수 있어서, 실패해도 표와 응답 수는 그대로 보여줍니다.
  final AsyncValue<VoteResponses>? responses;

  /// 내 가능 시간을 저장하는 중
  final bool saving;
  final bool confirming;

  /// 응답 현황 조회가 실패했을 때 "다시 시도"를 누르면 부릅니다.
  final VoidCallback onRetryResponses;

  /// 고른 후보 시간을 후보 순서대로 넘깁니다. 가능한 시간이 없다고 보내면 빈 목록입니다.
  final ValueChanged<List<DateTime>> onSave;

  /// 확정 시트에서 고른 후보 시간을 넘깁니다. 시트를 그냥 닫으면 부르지 않습니다.
  final ValueChanged<DateTime> onConfirm;

  @override
  State<VoteResultView> createState() => _VoteResultViewState();
}

class _VoteResultViewState extends State<VoteResultView> {
  /// 내가 고른 후보 시간입니다. 아직 칸을 누르지 않았으면 null 이고, 이때는 서버에 저장된 내 선택을 보여줍니다.
  Set<DateTime>? _picked;

  Vote get _vote => widget.vote;

  /// 표에 테두리로 보여주고 저장할 내 선택입니다. 고를 수 없는 투표는 서버에 저장된 내 선택만 보여줍니다.
  Set<DateTime> get _selected =>
      _vote.votingOpen ? (_picked ?? _vote.mineTimes) : _vote.mineTimes;

  /// 저장·확정 중이면 칸을 바꿀 수 없습니다. 바꾸면 보내는 선택과 화면 선택이 달라집니다.
  bool get _busy => widget.saving || widget.confirming;

  /// 칸을 눌렀을 때 할 일입니다. 고를 수 없으면 null 이라 칸이 눌리지 않습니다.
  ValueChanged<DateTime>? get _onToggle =>
      _vote.votingOpen && !_busy ? _toggle : null;

  /// 다른 투표를 받으면 이전 투표에서 고른 칸을 버립니다. 남기면 새 투표에 이전 선택을 저장합니다.
  @override
  void didUpdateWidget(VoteResultView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.vote.scheduleId != widget.vote.scheduleId) _picked = null;
  }

  /// 고른 칸이면 빼고, 아니면 더합니다.
  void _toggle(DateTime meetingTime) {
    final next = {..._selected};
    if (!next.remove(meetingTime)) next.add(meetingTime);
    setState(() => _picked = next);
  }

  /// 고른 칸을 저장합니다. 하나도 고르지 않았으면 먼저 가능한 시간이 없다고 보낼지 묻습니다.
  Future<void> _save() async {
    // 팝업을 기다리는 사이 다른 투표를 받을 수 있어, 보낼 투표와 선택을 지금 정해 둡니다.
    final vote = _vote;
    final times = vote.timesInOrder(_selected);
    if (times.isEmpty) {
      final confirmed = await showMoaConfirmDialog(
        context,
        title: '가능한 시간이 없다고 보낼까요?',
        confirmLabel: '보내기',
      );
      if (confirmed != true || !mounted || !_canStillSave(vote)) return;
    }
    widget.onSave(times);
  }

  /// 팝업을 기다린 뒤에도 [vote] 에 저장할 수 있는지 다시 봅니다.
  /// 그사이 다른 투표를 받았거나, 같은 투표가 마감·확정됐거나, 저장·확정이 시작됐으면 보내지 않습니다.
  bool _canStillSave(Vote vote) =>
      widget.vote.scheduleId == vote.scheduleId &&
      widget.vote.votingOpen &&
      !_busy;

  @override
  Widget build(BuildContext context) {
    // 시스템 뒤로가기·스와이프는 PopScope 가, 상단 바 버튼(context.pop 이라 PopScope 를 거치지 않음)은 backEnabled 가 막습니다.
    return PopScope(
      canPop: !widget.confirming,
      child: Scaffold(
        backgroundColor: MoaColors.page,
        appBar: MoaAppBar(backEnabled: !widget.confirming),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Heading(vote: _vote, isAdmin: widget.isAdmin),
                      VoteCandidateTable(
                        vote: _vote,
                        isAdmin: widget.isAdmin,
                        selected: _selected,
                        onToggle: _onToggle,
                      ),
                      _ResponsesCard(
                        vote: _vote,
                        isAdmin: widget.isAdmin,
                        responses: widget.responses,
                        onRetry: widget.onRetryResponses,
                      ),
                    ],
                  ),
                ),
              ),
              _ActionBar(
                vote: _vote,
                isAdmin: widget.isAdmin,
                busy: _busy,
                onSave: _save,
                onConfirm: widget.onConfirm,
              ),
            ],
          ),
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
              color: vote.statusPillBackground,
              borderRadius: const BorderRadius.all(Radius.circular(9999)),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                vote.statusLabelFor(isAdmin: isAdmin),
                style: MoaText.captionStrong.copyWith(
                  color: vote.statusPillForeground,
                ),
              ),
            ),
          ),
          Text(vote.title, style: MoaText.titleXl),
          Text(
            vote.subtitleFor(isAdmin: isAdmin),
            style: MoaText.body.copyWith(color: MoaColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// 응답 현황 카드입니다. 관리자는 응답·미응답 수와 미응답 구성원 이름(API 5-4)을, 구성원은 응답 인원만 봅니다.
/// 참여 가능·불참 구분은 정해지지 않아 응답 여부만 보여줍니다.
///
/// 미응답 이름은 응답 현황 조회가 불러오는 중·실패·모두 응답함을 구분해 보여줍니다.
/// 화면에서 한 단계만 나누므로, 50줄을 넘어도 안에서 다시 나누지 않고 구역을 주석으로 표시합니다.
class _ResponsesCard extends StatelessWidget {
  const _ResponsesCard({
    required this.vote,
    required this.isAdmin,
    required this.responses,
    required this.onRetry,
  });

  final Vote vote;
  final bool isAdmin;
  final AsyncValue<VoteResponses>? responses;
  final VoidCallback onRetry;

  static const _decoration = BoxDecoration(
    color: MoaColors.fill,
    borderRadius: BorderRadius.all(Radius.circular(24)),
  );

  @override
  Widget build(BuildContext context) {
    final title = Text('응답 현황', style: MoaText.bodyStrong);
    final countStyle = MoaText.subStrong.copyWith(color: MoaColors.accentText);
    final nameStyle = MoaText.sub.copyWith(color: MoaColors.textSecondary);

    // 구성원: 응답 인원만 봅니다.
    if (!isAdmin) {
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

    final shown = responses.shown;
    final counts = vote.responseCountsWith(shown);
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
              Text(counts.label, style: countStyle),
            ],
          ),
          // 응답 / 미응답 수
          Row(
            spacing: 8,
            children: [
              for (final (count, label, color) in [
                (counts.responded, '응답', MoaColors.accentText),
                (counts.unresponded, '미응답', MoaColors.textTertiary),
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
          // 미응답 이름: 실패 → 다시 시도, 불러옴 → 이름(모두 응답했으면 없음), 그 밖 → 불러오는 중
          switch (shown) {
            _ when responses.failed => Row(
              children: [
                Expanded(child: Text('미응답 이름을 불러오지 못했어요', style: nameStyle)),
                TextButton(onPressed: onRetry, child: const Text('다시 시도')),
              ],
            ),
            final loaded? => switch (loaded.unrespondedNamesLabel) {
              null => const SizedBox.shrink(),
              final names => Text(names, style: nameStyle),
            },
            _ => Text('미응답 이름을 불러오는 중이에요', style: nameStyle),
          },
        ],
      ),
    );
  }
}

/// 화면 아래 버튼 줄입니다.
/// - "내 시간 저장": 투표 중이고 마감 전이면 관리자·구성원 모두에게 보입니다.
///   구성원은 이 버튼 하나만, 관리자는 왼쪽에 "내 시간 저장", 오른쪽에 "일정 확정하기" 를 둡니다. (Figma 구성원 533:1120, 관리자 44:16095)
/// - "일정 확정하기": 관리자에게만, 확정할 수 있는 투표에서 보입니다.
/// - 마감된 투표를 보는 구성원에게는 확정을 기다린다는 안내를 보여줍니다. (Figma 마감됨 구성원)
/// 저장·확정 중([busy])에는 버튼이 눌리지 않습니다.
class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.vote,
    required this.isAdmin,
    required this.busy,
    required this.onSave,
    required this.onConfirm,
  });

  final Vote vote;
  final bool isAdmin;
  final bool busy;
  final VoidCallback onSave;
  final ValueChanged<DateTime> onConfirm;

  /// 저장·확정 중이면 null 이라 버튼이 눌리지 않습니다.
  VoidCallback? get _onSave => busy ? null : onSave;

  VoidCallback? _onConfirmOf(BuildContext context) =>
      busy ? null : () => _openConfirmSheet(context);

  /// 확정 시트에서 후보를 고르면 [onConfirm] 을 부릅니다. 그냥 닫거나 그새 화면이 사라졌으면 그대로 둡니다.
  Future<void> _openConfirmSheet(BuildContext context) async {
    final meetingTime = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      // 전체 높이로 열릴 때 상태바·Dynamic Island 아래에서 시작하도록 합니다.
      useSafeArea: true,
      backgroundColor: MoaColors.page,
      barrierColor: MoaColors.barrier,
      shape: const RoundedRectangleBorder(),
      builder: (_) => VoteConfirmSheet(candidates: vote.rankedCandidates),
    );
    if (meetingTime == null || !context.mounted) return;
    onConfirm(meetingTime);
  }

  @override
  Widget build(BuildContext context) {
    if (vote.waitingConfirmFor(isAdmin: isAdmin)) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Text(
          '투표가 마감됐어요. 관리자가 일정을 확정하면 알려 드릴게요.',
          textAlign: TextAlign.center,
          style: MoaText.caption.copyWith(color: MoaColors.textSecondary),
        ),
      );
    }
    if (!vote.votingOpen && !vote.canConfirmFor(isAdmin: isAdmin)) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: switch ((vote.votingOpen, vote.canConfirmFor(isAdmin: isAdmin))) {
        (true, true) => Row(
          spacing: 8,
          children: [
            Expanded(
              child: VoteSecondaryButton(label: '내 시간 저장', onPressed: _onSave),
            ),
            Expanded(
              child: VotePrimaryButton(
                label: '일정 확정하기',
                onPressed: _onConfirmOf(context),
              ),
            ),
          ],
        ),
        (true, false) => VotePrimaryButton(
          label: '내 시간 저장',
          onPressed: _onSave,
        ),
        _ => VotePrimaryButton(
          label: '일정 확정하기',
          onPressed: _onConfirmOf(context),
        ),
      },
    );
  }
}
