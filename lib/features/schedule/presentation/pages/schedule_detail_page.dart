import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/core/utils/moa_snack_bar.dart';
import 'package:moamoa/core/widgets/moa_app_bar.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';
import 'package:moamoa/features/group/presentation/widgets/group_role_retry_button.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses.dart';

import '../providers/schedule_providers.dart';
import '../schedule_format.dart';
import '../schedule_id.dart';
import '../schedule_responses_display.dart';
import '../viewmodels/schedule_delete_status.dart';
import '../viewmodels/schedule_response_submit_status.dart';
import '../widgets/schedule_date_badge.dart';
import '../widgets/schedule_failure_snack_bar.dart';
import '../widgets/schedule_response_section.dart';
import '../widgets/schedule_response_sheet.dart';

// Figma 의 alert/text, alert/tint 색입니다. 공통 테마(MoaColors)에 아직 없어서 이 화면에서만 씁니다.
const _alertText = Color(0xFFE30000);
const _alertTint = Color(0xFFFDECEC);

/// 일정 상세 화면입니다. 목록이나 캘린더에서 일정을 누르면 열립니다.
///
/// 위에서부터 뒤로가기 바(관리자는 오른쪽에 수정 버튼, 역할 조회에 실패하면 다시 시도 버튼), 제목, 일시·장소·메모 카드, 참석 응답, 일정 취소하기 순서로 보여주고,
/// 아래에 참석 응답 버튼을 둡니다.
/// - [meetingId], [scheduleId]: 조회할 모임과 일정. 라우트(`…/schedules/:scheduleId`)에서 전달됩니다.
/// - 불러오는 중에는 로딩 표시, 실패하면 안내 문구를 보여줍니다.
/// - 관리자에게만 수정(연필) 버튼과 "일정 취소하기"가 보입니다. 구성원은 보기만 합니다.
/// - 일정을 취소하면 화면을 닫고, 실패하면 하단 안내(SnackBar)로 알립니다.
/// - 참석 응답을 보내다 실패하면(마감 지남 등) 서버 문구를 하단 안내로 보여줍니다.
class ScheduleDetailPage extends ConsumerWidget {
  const ScheduleDetailPage({
    super.key,
    required this.meetingId,
    required this.scheduleId,
  });

  final int meetingId;
  final int scheduleId;

  /// 취소 요청 상태가 바뀌면: 성공이면 화면을 닫고, 실패하면 안내합니다.
  void _onDeleteChanged(BuildContext context, ScheduleDeleteStatus next) {
    if (next == ScheduleDeleteStatus.success) {
      context.pop();
    } else if (next == ScheduleDeleteStatus.failure) {
      ScaffoldMessenger.of(context)
          .showSnackBar(ScheduleFailureSnackBar(message: '일정을 취소하지 못했어요'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ScheduleId(meetingId: meetingId, scheduleId: scheduleId);
    final schedule = ref.watch(scheduleDetailProvider(id));
    ref.listen(
      scheduleDeleteProvider(id).select((state) => state.status),
      (_, next) => _onDeleteChanged(context, next),
    );
    // 삭제와 같이 상태가 바뀔 때만 보고, 실패하면 그때 문구를 읽어 안내합니다.
    ref.listen(
      scheduleResponseSubmitProvider(id).select((state) => state.status),
      (_, next) {
        if (next != ScheduleResponseSubmitStatus.failure) return;
        showMoaSnackBar(
          context,
          message:
              ref.read(scheduleResponseSubmitProvider(id)).errorMessage ??
              const AppFailure.unexpected().userMessage,
        );
      },
    );

    return Scaffold(
      backgroundColor: MoaColors.page,
      appBar: MoaAppBar(
        actions: [
          _RoleRetryButton(meetingId: meetingId),
          _EditButton(id: id),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: schedule.when(
                data: (s) => _Body(schedule: s, id: id),
                error: (_, _) => Center(
                  child: Text(
                    '일정을 불러오지 못했어요',
                    style: MoaText.body.copyWith(color: MoaColors.textTertiary),
                  ),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
              ),
            ),
            _ResponseBar(id: id),
          ],
        ),
      ),
    );
  }
}

/// 불러온 일정의 내용입니다. 길어질 수 있어서 스크롤됩니다.
///
/// - 카드: 날짜 배지, 요일과 시작 시각, 진행 시간(종료 일시가 있을 때만), 장소, 메모
/// - 투표 중 일정: 시작 일시에 가장 이른 후보 시간이 임시로 들어 있어, 배지에 일 대신 "투표"를, 시각 대신 투표 중 문구를 보여줍니다.
/// - 장소, 메모: 비어 있으면 그 줄을 그리지 않습니다.
/// - 카드 아래에 참석 응답 영역이 붙습니다. 투표 중인 일정은 응답을 받지 않아 없습니다.
/// - 관리자에게는 맨 아래에 "일정 취소하기"가 붙습니다. ([id] 는 취소할 일정)
class _Body extends StatelessWidget {
  const _Body({required this.schedule, required this.id});

  final Schedule schedule;
  final ScheduleId id;

  @override
  Widget build(BuildContext context) {
    // 참석 응답 영역은 좌우 여백(20)을 스스로 가져서, 나머지만 여백을 둡니다.
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 18,
              children: [
                Text(schedule.title, style: MoaText.titleXl),
                _InfoCard(schedule: schedule),
              ],
            ),
          ),
          if (schedule.showsResponses) _ResponseArea(id: id),
          // 취소 버튼 위 간격은 버튼이 스스로 둡니다. 관리자가 아니면 버튼과 간격이 함께 사라집니다.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _CancelButton(id: id),
          ),
        ],
      ),
    );
  }
}

/// 참석 응답 영역입니다. (API 2-7, Figma "참석 응답")
///
/// 응답별 인원과 "n/m명 응답"을 보여주고, 관리자에게는 참석자 프로필도 보여줍니다.
/// 불러오는 중이면 로딩 표시, 실패하면 안내와 다시 시도 버튼을 보여줍니다. 일정 내용과는 따로 실패할 수 있습니다.
class _ResponseArea extends ConsumerWidget {
  const _ResponseArea({required this.id});

  final ScheduleId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(
      groupRoleAccessProvider(id.meetingId)
          .select((a) => a.role?.canManageSchedules ?? false),
    );
    final responses = ref.watch(scheduleResponsesProvider(id));
    // 실패를 값보다 먼저 봅니다. 다시 불러오기가 실패하면 Provider 가 이전 값도 들고 있어서,
    // 값을 먼저 보면 지난 인원만 남고 다시 시도할 방법이 없습니다. 다시 시도하는 동안은 이전 값을 보여줍니다.
    return switch (responses) {
      AsyncValue(hasError: true, isLoading: false) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '참석 현황을 불러오지 못했어요',
                style: MoaText.sub.copyWith(color: MoaColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () => ref.invalidate(scheduleResponsesProvider(id)),
              child: const Text('다시 시도'),
            ),
          ],
        ),
      ),
      AsyncValue(:final value?) => ScheduleResponseSection(
        attendingCount: value.summary.attendingCount,
        notAttendingCount: value.summary.notAttendingCount,
        undecidedCount: value.summary.undecidedCount,
        noResponseCount: value.summary.noResponseCount,
        attendees: isAdmin ? value.attendees : null,
      ),
      _ => const Padding(
        padding: EdgeInsets.only(top: 24),
        child: Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

/// 화면 아래의 참석 응답 버튼입니다. 누르면 응답 시트를 열고, 고른 답을 보냅니다.
///
/// 취소된 일정이거나 응답 마감이 지났으면 버튼을 막고 이유를 보여줍니다.
/// 참석 현황을 불러오기 전이거나 보내는 중이면 누를 수 없습니다.
/// 일정을 불러오기 전이거나 투표 중인 일정이면 그리지 않습니다.
class _ResponseBar extends ConsumerWidget {
  const _ResponseBar({required this.id});

  final ScheduleId id;

  /// 화면을 열어 둔 사이 마감이 지났을 수 있어, 누를 때 한 번 더 확인하고 지났으면 시트 대신 이유를 안내합니다.
  Future<void> _openSheet(
    BuildContext context,
    WidgetRef ref, {
    required Schedule schedule,
    required ScheduleResponses responses,
  }) async {
    if (responses.blockedReasonFor(schedule) case final reason?) {
      showMoaSnackBar(context, message: reason);
      return;
    }
    final picked = await showModalBottomSheet<ScheduleResponseStatus>(
      context: context,
      isScrollControlled: true,
      // 전체 높이로 열릴 때 상태바·Dynamic Island 아래에서 시작하도록 합니다.
      useSafeArea: true,
      backgroundColor: MoaColors.page,
      barrierColor: MoaColors.barrier,
      shape: const RoundedRectangleBorder(),
      builder: (_) => ScheduleResponseSheet(
        scheduleTitle: schedule.title,
        responseDeadline: responses.deadlineFor(schedule),
        initialOption: responses.myStatus,
      ),
    );
    if (picked == null || !context.mounted) return;
    ref.read(scheduleResponseSubmitProvider(id).notifier).submit(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(scheduleDetailProvider(id));
    final schedule = detail.value;
    if (schedule == null || !schedule.showsResponses) {
      return const SizedBox.shrink();
    }
    final loaded = ref.watch(scheduleResponsesProvider(id));
    final responses = loaded.value;
    final submitting = ref.watch(
      scheduleResponseSubmitProvider(id)
          .select((s) => s.status == ScheduleResponseSubmitStatus.submitting),
    );
    final blockedReason = responses?.blockedReasonFor(schedule);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (blockedReason case final reason?)
            Text(
              reason,
              style: MoaText.caption.copyWith(color: MoaColors.textSecondary),
            ),
          _ResponseButton(
            label: responses?.respondButtonLabel ?? '참석할게요',
            // 보낸 뒤 현황·일정을 다시 불러오는 동안에는 이전 내 응답이나 이전 일정 상태로 시트가 열려
            // 같은 응답을 또 보낼 수 있어 막습니다. (422 뒤에는 일정 상세도 다시 불러옵니다)
            onPressed:
                responses == null ||
                    !loaded.isSettled ||
                    !detail.isSettled ||
                    blockedReason != null ||
                    submitting
                ? null
                : () => _openSheet(
                    context,
                    ref,
                    schedule: schedule,
                    responses: responses,
                  ),
          ),
        ],
      ),
    );
  }
}

/// 참석 응답 버튼 모양입니다. [onPressed] 가 null 이면 회색으로 꺼집니다.
class _ResponseButton extends StatelessWidget {
  const _ResponseButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: MoaColors.accent,
          foregroundColor: MoaColors.textInverse,
          disabledBackgroundColor: MoaColors.fill,
          disabledForegroundColor: MoaColors.onDarkSecondary,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          // 버튼 글자 스타일은 앱 테마 글꼴을 물려받지 않아서 글꼴을 직접 지정합니다.
          textStyle: MoaText.button.copyWith(fontFamily: 'Pretendard'),
        ),
        child: Text(label),
      ),
    );
  }
}

/// 상단 바 오른쪽의 권한 확인 다시 시도 버튼입니다. [meetingId] 모임에서 내 역할 조회에 실패했을 때만 보입니다.
class _RoleRetryButton extends ConsumerWidget {
  const _RoleRetryButton({required this.meetingId});

  final int meetingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final retryRole = ref.watch(groupRoleAccessProvider(meetingId)).retryRole;
    if (retryRole == null) return const SizedBox.shrink();

    // 수정 버튼과 같은 오른쪽 여백(16)에 맞춥니다. IconButton 이 아이콘 둘레에 12 를 두므로 4 만 더합니다.
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: GroupRoleRetryButton(onPressed: retryRole),
    );
  }
}

/// 상단 바 오른쪽의 수정(연필) 버튼입니다. 관리자에게만 보이고, 누르면 [id] 일정의 수정 화면으로 이동합니다.
class _EditButton extends ConsumerWidget {
  const _EditButton({required this.id});

  final ScheduleId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(
      groupRoleAccessProvider(id.meetingId)
          .select((a) => a.role?.canManageSchedules ?? false),
    );
    if (!isAdmin) {
      return const SizedBox.shrink();
    }
    final isCancelling = ref.watch(
      scheduleDeleteProvider(id)
          .select((s) => s.status == ScheduleDeleteStatus.submitting),
    );

    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Material(
        color: MoaColors.fill,
        shape: const CircleBorder(),
        child: InkWell(
          key: const Key('schedule-edit-button'),
          customBorder: const CircleBorder(),
          onTap: isCancelling
              ? null
              : () => context.push(
                  '/meetings/${id.meetingId}/schedules/${id.scheduleId}/edit',
                ),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: SvgPicture.asset(
                'assets/icons/pencil_simple.svg',
                width: 20,
                height: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 일정 정보 카드입니다.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.schedule});

  final Schedule schedule;

  @override
  Widget build(BuildContext context) {
    final start = schedule.startAt.toLocal();
    final end = schedule.endAt?.toLocal();
    final description = schedule.description;
    final location = schedule.location;

    // 줄(날짜, 장소, 메모) 사이마다 흰 구분선을 넣습니다. 장소나 메모가 없으면 그 줄과 선은 없습니다.
    final rows = [
      Row(
        spacing: 14,
        children: [
          ScheduleDateBadge(date: start, isVoting: schedule.isVoting),
          if (schedule.isVoting)
            Flexible(child: Text('투표로 시간을 정하는 중이에요', style: MoaText.titleS))
          else
            _TimeLabel(start: start, end: end),
        ],
      ),
      if (location.isNotEmpty)
        _InfoRow(
          icon: SvgPicture.asset('assets/icons/map_pin_field.svg'),
          text: location,
        ),
      if (description.isNotEmpty)
        _InfoRow(
          icon: SvgPicture.asset(
            'assets/icons/note.svg',
            width: 18,
            height: 18,
          ),
          label: '메모',
          text: description,
        ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        color: MoaColors.fill,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const _CardLine(),
            rows[i],
          ],
        ],
      ),
    );
  }
}

/// 카드 안의 줄 사이 구분선입니다. 높이 1, 흰색입니다.
class _CardLine extends StatelessWidget {
  const _CardLine();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: double.infinity,
      height: 1,
      child: ColoredBox(color: MoaColors.page),
    );
  }
}

/// 요일과 시작 시각(`수요일 오후 7:00`), 종료 일시([end])가 있으면 진행 시간(`약 2시간 진행`)입니다.
class _TimeLabel extends StatelessWidget {
  const _TimeLabel({required this.start, required this.end});

  final DateTime start;
  final DateTime? end;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${start.weekdayKo}요일 ${start.meridiemTime}',
          style: MoaText.titleS,
        ),
        if (end != null)
          Text(
            '약 ${durationLabel(end!.difference(start))} 진행',
            style: MoaText.sub.copyWith(color: MoaColors.textSecondary),
          ),
      ],
    );
  }
}

/// 흰 둥근 상자 안의 아이콘과 글자 한 줄입니다.
///
/// - [label] 이 없으면 한 줄 글자(굵게)를 상자와 세로 가운데에 맞추고,
///   있으면 [label] 아래에 [text] 를 놓고 상자는 위쪽에 맞춥니다.
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text, this.label});

  final Widget icon;
  final String text;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final label = this.label;

    return Row(
      spacing: 12,
      crossAxisAlignment: label == null
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        _IconTile(child: icon),
        Expanded(
          child: label == null
              ? Text(text, style: MoaText.bodyStrong)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      label,
                      style: MoaText.sub.copyWith(
                        color: MoaColors.textSecondary,
                      ),
                    ),
                    Text(text, style: MoaText.body),
                  ],
                ),
        ),
      ],
    );
  }
}

/// 아이콘을 담는 36×36 흰 둥근 상자입니다.
class _IconTile extends StatelessWidget {
  const _IconTile({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: MoaColors.page,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: child,
    );
  }
}

/// 관리자에게만 보이는 "일정 취소하기" 글자 버튼입니다.
/// 누르면 확인 팝업을 띄우고, 확인하면 [id] 일정을 취소합니다.
class _CancelButton extends ConsumerWidget {
  const _CancelButton({required this.id});

  final ScheduleId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(
      groupRoleAccessProvider(id.meetingId)
          .select((a) => a.role?.canManageSchedules ?? false),
    );
    if (!isAdmin) {
      return const SizedBox.shrink();
    }
    final isCancelling = ref.watch(
      scheduleDeleteProvider(id)
          .select((s) => s.status == ScheduleDeleteStatus.submitting),
    );

    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.only(top: 18),
      child: TextButton(
        key: const Key('schedule-cancel-button'),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 10),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: isCancelling
            ? null
            : () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (_) => const _CancelConfirmDialog(),
                );
                if (confirmed != true) return;
                ref.read(scheduleDeleteProvider(id).notifier).cancel();
              },
        child: Text(
          '이 일정 취소하기',
          style: MoaText.subStrong.copyWith(color: _alertText),
        ),
      ),
    );
  }
}

/// 일정 취소 확인 팝업입니다. "일정 취소" 를 누르면 true, "닫기" 를 누르면 false 로 닫힙니다.
///
/// Figma 의 Dialog 를 따라 흰 바탕에 둥근 모서리, 제목·안내 문구, 같은 폭의 버튼 두 개로 구성합니다.
class _CancelConfirmDialog extends StatelessWidget {
  const _CancelConfirmDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: MoaColors.page,
      surfaceTintColor: MoaColors.page,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 20,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text('이 일정을 취소할까요?', style: MoaText.titleM),
                Text(
                  '취소한 일정은 되돌릴 수 없어요.',
                  style: MoaText.body.copyWith(color: MoaColors.textSecondary),
                ),
              ],
            ),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: _DialogButton(
                    label: '닫기',
                    background: MoaColors.fill,
                    foreground: MoaColors.textPrimary,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                Expanded(
                  child: _DialogButton(
                    label: '일정 취소',
                    background: _alertTint,
                    foreground: _alertText,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 팝업 아래의 둥근 채움 버튼입니다. 높이 56, 가로는 부모([Expanded])가 정합니다.
class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          textStyle: MoaText.button,
        ),
        child: Text(label),
      ),
    );
  }
}
