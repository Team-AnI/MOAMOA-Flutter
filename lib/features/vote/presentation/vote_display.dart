import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/core/utils/profile_name.dart';

import '../domain/entities/vote.dart';
import '../domain/entities/vote_candidate.dart';
import '../domain/entities/vote_responses.dart';
import '../domain/entities/vote_status.dart';
import 'widgets/vote_colors.dart';

/// 날짜가 이 개수를 넘으면 표의 칸 너비를 고정하고 옆으로 넘깁니다. (Figma "후보가 많을 때")
const voteFlexDates = 3;

/// 시각 줄이 이 개수를 넘으면 표 높이를 고정하고 위아래로 넘깁니다. (칸 38 + 간격 6 으로 286 에 들어가는 줄 수)
const voteFlexTimes = 6;

/// 투표 화면에 보여줄 표·상태 값입니다. 서버가 UTC 로 줄 수 있어 시각은 toLocal() 한 값으로 나눕니다.
extension VoteDisplayX on Vote {
  /// 상단 상태 알약 문구. 투표 중이면 마감일을 함께 보여주고,
  /// 관리자는 마감된 뒤에 "확정 전" 이라는 것도 함께 봅니다. (Figma 마감됨 관리자)
  String statusLabelFor({required bool isAdmin}) => switch (status) {
    VoteStatus.voting when votingOpen =>
      '투표 중 · ${voteDeadlineAt.toLocal().month}월 '
          '${voteDeadlineAt.toLocal().day}일 마감',
    VoteStatus.voting when isAdmin => '투표 마감 · 확정 전',
    VoteStatus.voting => '투표 마감',
    VoteStatus.confirmed => '확정',
    VoteStatus.canceled => '취소된 투표',
  };

  /// 알약 배경색. 투표 중·확정은 파랑, 마감·취소는 회색입니다.
  Color get statusPillBackground =>
      _statusPillAccent ? MoaColors.accentTint : MoaColors.fill;

  /// 알약 글자색
  Color get statusPillForeground =>
      _statusPillAccent ? MoaColors.accentText : MoaColors.textSecondary;

  bool get _statusPillAccent =>
      (status == VoteStatus.voting && votingOpen) ||
      status == VoteStatus.confirmed;

  /// 제목 아래 안내 문구입니다. (Figma 투표 중·마감됨·확정됨·취소됨)
  /// 후보가 많아 표를 넘겨야 하면 넘기는 방법을 먼저 안내합니다. (Figma "후보가 많을 때")
  String subtitleFor({required bool isAdmin}) => switch (status) {
    VoteStatus.voting when votingOpen =>
      isTableScrollable ? '날짜는 옆으로, 시간은 위아래로 넘겨 보세요.' : '가능한 시간을 모두 눌러 주세요.',
    VoteStatus.voting => isAdmin ? '투표가 끝났어요. 일정을 확정해 주세요.' : '투표가 끝났어요.',
    VoteStatus.confirmed => '투표로 정한 일정이에요.',
    VoteStatus.canceled => '관리자가 투표를 취소했어요.',
  };

  /// 표의 칸을 보여줄 불투명도입니다.
  /// 구성원이 더 고를 수 없는 마감 뒤에는 흐리게 하되 내가 고른 칸은 그대로 두고, 확정된 뒤에는 모든 칸을 더 흐리게 합니다.
  /// 관리자는 마감 뒤에도 확정해야 해서 흐리게 하지 않습니다. 취소된 투표는 표 전체를 흐리게 하므로([tableOpacity]) 칸은 그대로 둡니다.
  double cellOpacityOf(VoteCandidate candidate, {required bool isAdmin}) =>
      switch (status) {
        VoteStatus.voting when votingOpen => 1,
        VoteStatus.voting => isAdmin || candidate.selectedByMe ? 1 : 0.6,
        VoteStatus.confirmed => 0.4,
        VoteStatus.canceled => 1,
      };

  /// 표를 옆이나 위아래로 넘겨야 하는지. 날짜나 시각 줄이 많을 때입니다.
  bool get isTableScrollable =>
      candidateDates.length > voteFlexDates ||
      candidateTimes.length > voteFlexTimes;

  /// 표 카드 전체의 불투명도. 취소된 투표만 카드째 흐리게 합니다.
  double get tableOpacity => status == VoteStatus.canceled ? 0.4 : 1;

  /// 관리자가 확정할 수 있는지. 마감 전에도 확정할 수 있고, 확정·취소된 뒤에는 바꿀 수 없습니다. (API 5-5)
  bool get canConfirm => status == VoteStatus.voting && candidates.isNotEmpty;

  /// 이 사용자가 일정 확정하기 버튼을 볼 수 있는지. 관리자만, 확정할 수 있는 투표에서 봅니다.
  bool canConfirmFor({required bool isAdmin}) => isAdmin && canConfirm;

  /// 마감된 투표를 구성원이 보고 있어 확정을 기다린다는 안내를 보여줄지. (Figma 마감됨 구성원)
  bool waitingConfirmFor({required bool isAdmin}) =>
      status == VoteStatus.voting && !votingOpen && !isAdmin;

  /// [picked] 에 든 후보 시간을 [candidates] 순서대로 돌려줍니다. 내 응답으로 보낼 때 씁니다.
  /// [candidates] 는 서버 응답을 그대로 두며, 5-2 명세상 후보 시간 오름차순입니다([Vote] 문서 참고).
  List<DateTime> timesInOrder(Set<DateTime> picked) => [
    for (final candidate in candidates)
      if (picked.contains(candidate.meetingTime)) candidate.meetingTime,
  ];

  /// 서버에 저장된 내 선택(내가 고른 후보 시간)
  Set<DateTime> get mineTimes => {
    for (final candidate in candidates)
      if (candidate.selectedByMe) candidate.meetingTime,
  };

  /// 관리자 응답 현황 카드의 숫자: 예: 7/8명, 응답 7, 미응답 1
  ///
  /// 응답 현황(5-4)을 불러왔으면 미응답 이름과 같은 그 결과로 셉니다. 투표(5-2)와 따로 불러와 그사이 응답이 늘 수 있어서입니다.
  /// 아직 불러오지 못했으면([responses] 가 null) 투표의 숫자를 씁니다.
  ({String label, int responded, int unresponded}) responseCountsWith(
    VoteResponses? responses,
  ) {
    final responded = responses?.respondedCount ?? respondedCount;
    final members = responses?.memberCount ?? memberCount;
    return (
      label: '$responded/$members명',
      responded: responded,
      unresponded: members - responded,
    );
  }

  /// 예: 7/8명
  String get respondedLabel => '$respondedCount/$memberCount명';

  /// 구성원 화면의 응답 현황. 예: 응답 7/8명
  String get respondedSummaryLabel => '응답 $respondedLabel';

  /// 표의 열: 후보 날짜 (오름차순)
  List<DateTime> get candidateDates =>
      {for (final candidate in candidates) DateUtils.dateOnly(candidate._local)}
          .toList()
        ..sort();

  /// 표의 줄: 하루 중 후보 시각 (오름차순)
  List<Duration> get candidateTimes =>
      {for (final candidate in candidates) candidate._timeOfDay}.toList()
        ..sort();

  /// 표의 칸 하나에 해당하는 후보. 그 날짜·시각에 후보가 없으면 null 입니다.
  VoteCandidate? candidateAt(DateTime date, Duration time) => candidates
      .where((c) => DateUtils.isSameDay(c._local, date) && c._timeOfDay == time)
      .firstOrNull;

  /// 칸 색 단계(0~4). 전체 인원 대비 가능 인원을 4단계로 나누고, 0명이면 0 입니다.
  int heatOf(VoteCandidate candidate) {
    if (memberCount == 0 || candidate.availableCount == 0) return 0;
    return (candidate.availableCount * 4 / memberCount).ceil().clamp(1, 4);
  }

  Color heatColorOf(VoteCandidate candidate) =>
      VoteColors.heat[heatOf(candidate)];

  /// 가장 진한 칸만 흰 글자입니다.
  Color heatTextColorOf(VoteCandidate candidate) =>
      heatOf(candidate) == 4 ? MoaColors.textInverse : MoaColors.textPrimary;

  /// 확정 시트 순서: 가능 인원이 많은 순, 같으면 이른 시간 순
  List<VoteCandidate> get rankedCandidates => [...candidates]
    ..sort((a, b) {
      final byCount = b.availableCount.compareTo(a.availableCount);
      return byCount != 0 ? byCount : a.meetingTime.compareTo(b.meetingTime);
    });
}

extension on VoteCandidate {
  DateTime get _local => meetingTime.toLocal();

  Duration get _timeOfDay =>
      Duration(hours: _local.hour, minutes: _local.minute);
}

extension VoteResponsesDisplayX on VoteResponses {
  /// 예: 미응답 최민아, 이름 미설정. 모두 응답했으면 null 입니다.
  String? get unrespondedNamesLabel {
    final names = [
      for (final member in members)
        if (!member.responded) member.userName.profileDisplayName,
    ];
    return names.isEmpty ? null : '미응답 ${names.join(', ')}';
  }
}

/// 관리자 응답 현황 카드가 응답 현황 조회(5-4) 결과를 어떻게 쓸지 정합니다.
extension VoteResponsesResultX on AsyncValue<VoteResponses>? {
  /// 조회가 실패해 "다시 시도"를 보여줄 때 true 입니다. 다시 시도하는 중(isLoading)이면 false 입니다.
  bool get failed => switch (this) {
    AsyncValue(hasError: true, isLoading: false) => true,
    _ => false,
  };

  /// 카드 숫자와 미응답 이름에 쓸 응답 현황입니다. 실패했거나 아직 받지 못했으면 null 입니다.
  /// 실패해도 [AsyncValue.value] 는 이전 값을 돌려주므로, 실패면 이전 값을 쓰지 않고 투표(5-2)의 숫자로 돌아가게 합니다.
  VoteResponses? get shown => failed ? null : this?.value;
}
