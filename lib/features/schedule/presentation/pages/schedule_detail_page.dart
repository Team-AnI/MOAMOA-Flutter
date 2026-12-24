import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/core/widgets/moa_app_bar.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';
import 'package:moamoa/features/group/presentation/widgets/group_role_retry_button.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';

import '../providers/schedule_providers.dart';
import '../schedule_format.dart';
import '../schedule_id.dart';
import '../viewmodels/schedule_delete_status.dart';
import '../widgets/schedule_failure_snack_bar.dart';

// Figma 의 alert/text, alert/tint 색입니다. 공통 테마(MoaColors)에 아직 없어서 이 화면에서만 씁니다.
const _alertText = Color(0xFFE30000);
const _alertTint = Color(0xFFFDECEC);

/// 일정 상세 화면입니다. 목록이나 캘린더에서 일정을 누르면 열립니다.
///
/// 위에서부터 뒤로가기 바(관리자는 오른쪽에 수정 버튼, 역할 조회에 실패하면 다시 시도 버튼), 제목, 일시·장소·메모 카드, 일정 취소하기 순서로 보여줍니다.
/// - [meetingId], [scheduleId]: 조회할 모임과 일정. 라우트(`…/schedules/:scheduleId`)에서 전달됩니다.
/// - 불러오는 중에는 로딩 표시, 실패하면 안내 문구를 보여줍니다.
/// - 관리자에게만 수정(연필) 버튼과 "일정 취소하기"가 보입니다. 구성원은 보기만 합니다.
/// - 일정을 취소하면 화면을 닫고, 실패하면 하단 안내(SnackBar)로 알립니다.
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
/// - 관리자에게는 카드 아래에 "일정 취소하기"가 붙습니다. ([id] 는 취소할 일정)
class _Body extends StatelessWidget {
  const _Body({required this.schedule, required this.id});

  final Schedule schedule;
  final ScheduleId id;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 18,
        children: [
          Text(schedule.title, style: MoaText.titleXl),
          _InfoCard(schedule: schedule),
          _CancelButton(id: id),
        ],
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
          _DateBadge(date: start, isVoting: schedule.isVoting),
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

/// 카드 왼쪽의 날짜 배지입니다. 위에 월(`10월`), 아래에 일(`11`)을 보여줍니다.
/// 투표 중([isVoting])이면 일 대신 "투표"를 보여줍니다.
class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.date, required this.isVoting});

  final DateTime date;
  final bool isVoting;

  String get _dayLabel => isVoting ? '투표' : '${date.day}';

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(color: MoaColors.accentText);
    return Container(
      width: 60,
      height: 64,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: MoaColors.accentTint,
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${date.month}월', style: MoaText.captionStrong.merge(style)),
          Text(_dayLabel, style: MoaText.titleL.merge(style)),
        ],
      ),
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

    return Center(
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
