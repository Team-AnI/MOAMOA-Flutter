import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/core/widgets/moa_app_bar.dart';

import '../../domain/entities/vote.dart';
import '../../domain/entities/vote_responses.dart';
import '../vote_display.dart';
import 'vote_candidate_table.dart';
import 'vote_confirm_sheet.dart';
import 'vote_primary_button.dart';

/// 일정 투표 결과 화면입니다. 후보 시간마다 가능 인원을 표로 보여주고, 관리자는 응답 현황을 보고 일정을 확정합니다.
/// (Figma "[P0] 일정 투표" 관리자 44:16095, 구성원 533:1120, 확정 시트 44:16198)
///
/// - 표: 열은 후보 날짜, 줄은 후보 시각입니다. 서버에 저장된 내 선택은 테두리로 표시합니다.
/// - 응답 현황: 관리자는 응답·미응답 수와 미응답 구성원 이름을, 구성원은 응답 인원만 봅니다.
/// - 확정(관리자): "일정 확정하기" → 확정 시트에서 후보를 고르면 [onConfirm] 으로 그 후보 시간을 알립니다.
///
/// 불러온 투표([vote])와 확정 중인지([confirming])를 받아 그리기만 합니다.
/// 투표 조회·확정 요청·화면 닫기는 이 화면을 쓰는 쪽이 맡습니다. 확정 중에는 화면을 닫거나 다시 확정할 수 없습니다.
class VoteResultView extends StatelessWidget {
  const VoteResultView({
    super.key,
    required this.vote,
    required this.isAdmin,
    required this.responses,
    required this.confirming,
    required this.onRetryResponses,
    required this.onConfirm,
  });

  final Vote vote;
  final bool isAdmin;

  /// 응답 현황 조회(5-4) 결과. 관리자만 조회할 수 있어 구성원 화면에서는 null 입니다.
  /// 투표 조회(5-2)와 따로 실패할 수 있어서, 실패해도 표와 응답 수는 그대로 보여줍니다.
  final AsyncValue<VoteResponses>? responses;
  final bool confirming;

  /// 응답 현황 조회가 실패했을 때 "다시 시도"를 누르면 부릅니다.
  final VoidCallback onRetryResponses;

  /// 확정 시트에서 고른 후보 시간을 넘깁니다. 시트를 그냥 닫으면 부르지 않습니다.
  final ValueChanged<DateTime> onConfirm;

  @override
  Widget build(BuildContext context) {
    // 시스템 뒤로가기·스와이프는 PopScope 가, 상단 바 버튼(context.pop 이라 PopScope 를 거치지 않음)은 backEnabled 가 막습니다.
    return PopScope(
      canPop: !confirming,
      child: Scaffold(
        backgroundColor: MoaColors.page,
        appBar: MoaAppBar(backEnabled: !confirming),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Heading(vote: vote, isAdmin: isAdmin),
                      VoteCandidateTable(
                        vote: vote,
                        isAdmin: isAdmin,
                        selected: vote.mineTimes,
                      ),
                      _ResponsesCard(
                        vote: vote,
                        isAdmin: isAdmin,
                        responses: responses,
                        onRetry: onRetryResponses,
                      ),
                    ],
                  ),
                ),
              ),
              _ActionBar(
                vote: vote,
                isAdmin: isAdmin,
                confirming: confirming,
                onConfirm: onConfirm,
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

    final counts = vote.responseCountsWith(responses?.value);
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
          switch (responses) {
            AsyncValue(hasError: true, isLoading: false) => Row(
              children: [
                Expanded(child: Text('미응답 이름을 불러오지 못했어요', style: nameStyle)),
                TextButton(onPressed: onRetry, child: const Text('다시 시도')),
              ],
            ),
            AsyncValue(:final value?) => switch (value.unrespondedNamesLabel) {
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
/// - "일정 확정하기": 관리자에게만, 확정할 수 있는 투표에서 보입니다. 확정 중에는 눌리지 않습니다.
/// - 마감된 투표를 보는 구성원에게는 확정을 기다린다는 안내를 보여줍니다. (Figma 마감됨 구성원)
class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.vote,
    required this.isAdmin,
    required this.confirming,
    required this.onConfirm,
  });

  final Vote vote;
  final bool isAdmin;
  final bool confirming;
  final ValueChanged<DateTime> onConfirm;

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
    if (!(isAdmin && vote.canConfirm)) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: VotePrimaryButton(
        label: '일정 확정하기',
        onPressed: confirming ? null : () => _openConfirmSheet(context),
      ),
    );
  }
}
