import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_list_request.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';
import 'package:moamoa/features/vote/presentation/vote_routes.dart';

import '../providers/schedule_providers.dart';
import '../schedule_create_mode.dart';
import '../schedule_format.dart';
import '../schedule_id.dart';
import '../widgets/schedule_calendar.dart';
import '../widgets/schedule_card.dart';
import '../widgets/schedule_create_mode_sheet.dart';
import '../widgets/schedule_event_tile.dart';

/// 일정 화면들의 라우트 기본 경로입니다. 예: `/meetings/1/schedules`
/// (일정 만들기는 `…/new`, 상세는 `…/{일정 id}` 로 이어집니다.)
String _basePath(int meetingId) => '/meetings/$meetingId/schedules';

/// 캘린더 탭이 조회하는 기간입니다. [month] 달의 1일 ~ 말일
ScheduleListRequest _monthRequest(int meetingId, DateTime month) =>
    ScheduleListRequest(
      meetingId: meetingId,
      startDate: month,
      endDate: DateTime(month.year, month.month + 1, 0),
    );

/// 캘린더에 보여줄 일정입니다. 바로 만든 일정과 투표로 확정한 일정만 보여줍니다.
/// 투표 중이거나 취소된 일정은 캘린더에 표시하지 않습니다. (PRD 8.3)
/// 투표 중 일정의 시작 일시에는 가장 이른 후보 시간이 임시로 들어 있어, 넣으면 일정이 없는 날에 점이 찍힙니다.
extension _CalendarSchedulesX on List<Schedule> {
  Iterable<Schedule> get _shown => where(
    (s) => switch (s.status) {
      ScheduleStatus.scheduled || ScheduleStatus.confirmed => true,
      ScheduleStatus.voting || ScheduleStatus.canceled => false,
    },
  );

  /// 달력에 점을 찍을 날짜(시각 제외)입니다.
  Set<DateTime> get calendarDays => {
    for (final s in _shown) DateUtils.dateOnly(s.startAt.toLocal()),
  };

  /// [day] 아래에 보여줄 일정입니다.
  List<Schedule> calendarEventsOn(DateTime day) => _shown
      .where((s) => DateUtils.isSameDay(s.startAt.toLocal(), day))
      .toList();
}

/// 일정을 엽니다. 투표 중인 일정은 투표 화면으로 가고, 그 밖의 일정은 상세로 갑니다.
/// 투표 화면에서 돌아오면 일정 목록·상세를 다시 불러옵니다.
/// 내가 확정하지 않았어도 그 사이 다른 관리자가 확정·취소했을 수 있어(투표 화면은 422 뒤 새 상태를 봅니다) 결과와 상관없이 갱신합니다.
/// 투표 쪽이 일정 Provider 를 알지 않도록 갱신은 이 화면에서 합니다.
Future<void> _openSchedule(
  BuildContext context,
  WidgetRef ref,
  int meetingId,
  Schedule schedule,
) async {
  if (!schedule.isVoting) {
    context.push('${_basePath(meetingId)}/${schedule.id}');
    return;
  }
  await context.push<void>(votePath(meetingId, schedule.id));
  if (!context.mounted) return;
  ref.invalidate(scheduleListProvider);
  ref.invalidate(
    scheduleDetailProvider(
      ScheduleId(meetingId: meetingId, scheduleId: schedule.id),
    ),
  );
}

/// 일정 탭 화면. 위에서부터 다음 순서로 구성됩니다.
///
/// 1. 헤더: 제목 "일정"과 일정 만들기 `+` 버튼(관리자에게만 보임)
/// 2. 목록 / 캘린더 전환 토글
/// 3. 선택한 탭의 내용([_ListTab] 또는 [_CalendarTab])
///
/// - [meetingId]: 일정을 볼 모임. 라우트(`/meetings/:meetingId/schedules`)에서 전달됩니다.
/// - 토글 상태는 이 화면 안에서만 쓰여서 State 가 직접 들고 있습니다.
/// - 캘린더의 월/선택 날짜는 [ScheduleCalendarViewModel] 이 들고 있어서 토글을 오가도 유지됩니다.
class ScheduleListPage extends ConsumerStatefulWidget {
  const ScheduleListPage({super.key, required this.meetingId});

  final int meetingId;

  @override
  ConsumerState<ScheduleListPage> createState() => _ScheduleListPageState();
}

class _ScheduleListPageState extends ConsumerState<ScheduleListPage> {
  bool _calendar = false;

  /// 바로 만들지, 투표로 정할지 고른 뒤 해당 만들기 화면으로 이동합니다. 시트를 닫으면 그대로 둡니다.
  Future<void> _selectCreateMode() async {
    final mode = await showModalBottomSheet<ScheduleCreateMode>(
      context: context,
      backgroundColor: MoaColors.page,
      barrierColor: MoaColors.scrim,
      shape: const RoundedRectangleBorder(),
      builder: (_) => const ScheduleCreateModeSheet(),
    );
    if (mode == null || !mounted) return;
    switch (mode) {
      case ScheduleCreateMode.direct:
        context.push('${_basePath(widget.meetingId)}/new');
      case ScheduleCreateMode.vote:
        await _createByVote();
    }
  }

  /// 투표 만들기 화면은 만든 일정 id 를 돌려주며 닫힙니다. 만들었을 때만 목록을 다시 불러옵니다.
  /// 투표 쪽이 일정 Provider 를 알지 않도록 목록 갱신은 이 화면에서 합니다.
  Future<void> _createByVote() async {
    final createdScheduleId = await context.push<int>(
      voteCreatePath(widget.meetingId),
    );
    if (createdScheduleId == null || !mounted) return;
    ref.invalidate(scheduleListProvider);
  }

  @override
  Widget build(BuildContext context) {
    // 목록 탭으로 가서 캘린더 탭이 사라져도 보던 달/선택 날짜가 남도록 구독을 유지합니다.
    ref.listen(scheduleCalendarProvider, (_, _) {});

    return Scaffold(
      backgroundColor: MoaColors.page,
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              showAdd: ref.watch(scheduleAdminProvider(widget.meetingId)),
              onAdd: _selectCreateMode,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: _Segmented(
                calendar: _calendar,
                onChanged: (value) => setState(() => _calendar = value),
              ),
            ),
            Expanded(
              child: _calendar
                  ? _CalendarTab(meetingId: widget.meetingId)
                  : _ListTab(meetingId: widget.meetingId),
            ),
          ],
        ),
      ),
    );
  }
}

/// 목록 탭: 지난 3개월 ~ 앞으로 1년의 일정을 시작 일시 순으로 카드로 보여줍니다.
///
/// 불러오는 중에는 로딩 표시, 실패하면 "다시 시도" 버튼이 있는 안내, 일정이 없으면 빈 안내를 보여줍니다.
/// 카드를 누르면 일정 상세 화면(투표 중이면 투표 화면)으로 이동합니다.
class _ListTab extends ConsumerWidget {
  const _ListTab({required this.meetingId});

  final int meetingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = DateUtils.dateOnly(DateTime.now());
    final schedules = ref.watch(
      scheduleListProvider(
        ScheduleListRequest(
          meetingId: meetingId,
          startDate: DateTime(today.year, today.month - 3),
          endDate: DateTime(today.year, today.month + 13, 0),
        ),
      ),
    );

    return schedules.when(
      data: (list) => list.isEmpty
          ? const _Message(text: '등록된 일정이 없어요')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => ScheduleCard(
                schedule: list[i],
                onTap: () => _openSchedule(context, ref, meetingId, list[i]),
              ),
            ),
      error: (_, _) => _Message(
        text: '일정을 불러오지 못했어요',
        onRetry: () => ref.invalidate(scheduleListProvider),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }
}

/// 캘린더 탭: 보고 있는 달의 일정을 조회해서 달력에 점으로 표시하고,
/// 선택한 날짜의 일정을 아래에 보여줍니다. 투표 중·취소된 일정은 빼고 보여줍니다. ([_CalendarSchedulesX])
///
/// 보고 있는 달과 선택 날짜는 [scheduleCalendarProvider] 에서 읽고, 월 이동/날짜 선택은
/// 그 ViewModel 의 메서드로 바꿉니다. 이 위젯은 값을 들고 있지 않습니다.
class _CalendarTab extends ConsumerWidget {
  const _CalendarTab({required this.meetingId});

  final int meetingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendar = ref.watch(scheduleCalendarProvider);
    final viewModel = ref.read(scheduleCalendarProvider.notifier);
    final schedules = ref.watch(
      scheduleListProvider(_monthRequest(meetingId, calendar.month)),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      children: [
        ScheduleCalendar(
          month: calendar.month,
          selected: calendar.selected,
          markedDays: (schedules.value ?? const <Schedule>[]).calendarDays,
          onMonthChanged: viewModel.changeMonth,
          onSelected: viewModel.select,
        ),
        const SizedBox(height: 24),
        Text(
          '${calendar.selected.month}월 ${calendar.selected.day}일 '
          '${calendar.selected.weekdayKo}요일',
          style: MoaText.titleM,
        ),
        const SizedBox(height: 12),
        _SelectedDaySchedules(meetingId: meetingId),
      ],
    );
  }
}

/// 선택한 날짜의 일정 영역. 달력은 그대로 두고 이 영역에서만 상태를 처리합니다.
///
/// 불러오는 중이면 로딩 표시, 실패하면 "다시 시도" 안내, 그날 일정이 없으면 빈 안내,
/// 있으면 시작 일시 순으로 일정 줄([ScheduleEventTile])을 보여줍니다.
class _SelectedDaySchedules extends ConsumerWidget {
  const _SelectedDaySchedules({required this.meetingId});

  final int meetingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendar = ref.watch(scheduleCalendarProvider);
    final state = ref.watch(
      scheduleListProvider(_monthRequest(meetingId, calendar.month)),
    );

    const padding = EdgeInsets.symmetric(vertical: 20);
    if (state.isLoading) {
      return const Padding(
        padding: padding,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.hasError) {
      return Padding(
        padding: padding,
        child: _Message(
          text: '일정을 불러오지 못했어요',
          onRetry: () => ref.invalidate(scheduleListProvider),
        ),
      );
    }

    final events = (state.value ?? const <Schedule>[]).calendarEventsOn(
      calendar.selected,
    );
    if (events.isEmpty) {
      return const Padding(
        padding: padding,
        child: _Message(text: '선택한 날짜에 일정이 없어요'),
      );
    }
    return Column(
      spacing: 12,
      children: [
        for (final s in events)
          ScheduleEventTile(
            schedule: s,
            onTap: () => _openSchedule(context, ref, meetingId, s),
          ),
      ],
    );
  }
}

/// 화면 맨 위의 제목과 일정 만들기 `+` 버튼입니다.
/// [showAdd] 가 false 이면(관리자가 아니면) 버튼을 그리지 않습니다.
class _Header extends StatelessWidget {
  const _Header({required this.showAdd, required this.onAdd});

  final bool showAdd;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Row(
        children: [
          Expanded(child: Text('일정', style: MoaText.titleXl)),
          // 관리자에게만 보입니다.
          if (showAdd)
            GestureDetector(
              key: const Key('schedule-add-button'),
              onTap: onAdd,
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: MoaColors.accent,
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset('assets/icons/plus.svg'),
              ),
            ),
        ],
      ),
    );
  }
}

/// 목록 / 캘린더 전환 토글. [calendar] 가 true 이면 캘린더가 선택된 상태이고,
/// 누르면 [onChanged] 로 선택한 쪽(true: 캘린더, false: 목록)을 알립니다.
class _Segmented extends StatelessWidget {
  const _Segmented({required this.calendar, required this.onChanged});

  final bool calendar;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: MoaColors.fill,
        borderRadius: BorderRadius.all(Radius.circular(9999)),
      ),
      child: Row(
        spacing: 4,
        children: [
          for (final (label, value) in [('목록', false), ('캘린더', true)])
            Expanded(
              child: _SegmentButton(
                label: label,
                selected: calendar == value,
                onTap: () => onChanged(value),
              ),
            ),
        ],
      ),
    );
  }
}

/// 토글의 버튼 하나. [selected] 이면 흰 배경과 그림자로 선택된 모양을 보여줍니다.
class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? MoaColors.raised : null,
          borderRadius: const BorderRadius.all(Radius.circular(9999)),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x14000000),
                    offset: Offset(0, 2),
                    blurRadius: 4,
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: (selected ? MoaText.bodyStrong : MoaText.body).copyWith(
            color: selected ? MoaColors.textPrimary : MoaColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// 화면 가운데의 안내 문구. [onRetry] 를 주면 "다시 시도" 버튼이 함께 보입니다.
class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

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
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('다시 시도')),
        ],
      ),
    );
  }
}
