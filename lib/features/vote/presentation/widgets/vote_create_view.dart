import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/core/widgets/moa_app_bar.dart';
import 'package:moamoa/features/schedule/presentation/schedule_format.dart';

import '../vote_create_form.dart';
import '../vote_time_range.dart';
import 'vote_date_sheet.dart';
import 'vote_field.dart';
import 'vote_primary_button.dart';
import 'vote_time_sheet.dart';

/// 투표로 일정 만들기 화면입니다. (Figma "[P0] 투표형 일정 만들기")
///
/// - 입력: 일정 이름, 후보 날짜(시트), 후보 시간(시트), 투표 마감(날짜·시간 선택창)
/// - 빈 항목이 있으면 시작 버튼이 회색이지만 눌리고, 누르면 [onSubmit] 을 부릅니다.
///   빈 항목마다 오류 문구를 보여줄지는 [form] 의 `showErrors` 로 정합니다.
///
/// 입력값([form])과 만드는 중인지([submitting])를 받아 그리기만 합니다.
/// 고른 값은 콜백으로 알리고, 입력값 보관·제출·화면 닫기는 이 화면을 쓰는 쪽이 맡습니다.
/// 만드는 중에는 화면을 닫거나 입력 창을 열 수 없습니다.
class VoteCreateView extends StatelessWidget {
  const VoteCreateView({
    super.key,
    required this.form,
    required this.submitting,
    required this.onTitleChanged,
    required this.onDatesChanged,
    required this.onTimeRangeChanged,
    required this.onDeadlineChanged,
    required this.onSubmit,
  });

  final VoteCreateForm form;
  final bool submitting;
  final ValueChanged<String> onTitleChanged;

  /// 후보 날짜 시트에서 완료를 누르면 고른 날짜(시각 없음)를 오름차순으로 넘깁니다.
  final ValueChanged<List<DateTime>> onDatesChanged;
  final ValueChanged<VoteTimeRange> onTimeRangeChanged;
  final ValueChanged<DateTime> onDeadlineChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    // 시스템 뒤로가기·스와이프는 PopScope 가, 상단 바 버튼(context.pop 이라 PopScope 를 거치지 않음)은 backEnabled 가 막습니다.
    return PopScope(
      canPop: !submitting,
      child: Scaffold(
        backgroundColor: MoaColors.page,
        appBar: MoaAppBar(backEnabled: !submitting),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: _CreateForm(
                  form: form,
                  submitting: submitting,
                  onTitleChanged: onTitleChanged,
                  onDatesChanged: onDatesChanged,
                  onTimeRangeChanged: onTimeRangeChanged,
                  onDeadlineChanged: onDeadlineChanged,
                ),
              ),
              _SubmitBar(
                form: form,
                submitting: submitting,
                onSubmit: onSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 제목과 입력 칸 4개입니다. 길어질 수 있어서 스크롤됩니다.
/// 날짜·시간은 시트에서, 투표 마감은 날짜·시간 선택창에서 고릅니다.
/// 화면에서 한 단계만 나누므로, 50줄을 넘어도 안에서 다시 나누지 않고 구역을 주석으로 표시합니다.
class _CreateForm extends StatelessWidget {
  const _CreateForm({
    required this.form,
    required this.submitting,
    required this.onTitleChanged,
    required this.onDatesChanged,
    required this.onTimeRangeChanged,
    required this.onDeadlineChanged,
  });

  final VoteCreateForm form;
  final bool submitting;
  final ValueChanged<String> onTitleChanged;
  final ValueChanged<List<DateTime>> onDatesChanged;
  final ValueChanged<VoteTimeRange> onTimeRangeChanged;
  final ValueChanged<DateTime> onDeadlineChanged;

  Future<T?> _showSheet<T>(BuildContext context, Widget sheet) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: MoaColors.page,
      barrierColor: MoaColors.barrier,
      shape: const RoundedRectangleBorder(),
      builder: (_) => sheet,
    );
  }

  /// 만드는 중에는 입력 창을 열지 않습니다. 창이 닫히기 전에 화면이 사라졌으면 값을 알리지 않습니다.
  Future<void> _pickDates(BuildContext context) async {
    if (submitting) return;
    final picked = await _showSheet<List<DateTime>>(
      context,
      VoteDateSheet(initialDates: form.dates),
    );
    if (picked != null && context.mounted) onDatesChanged(picked);
  }

  Future<void> _pickTimeRange(BuildContext context) async {
    if (submitting) return;
    final picked = await _showSheet<VoteTimeRange>(
      context,
      VoteTimeSheet(initialRange: form.timeRange),
    );
    if (picked != null && context.mounted) onTimeRangeChanged(picked);
  }

  /// 날짜를 고른 뒤 이어서 시간을 고릅니다. 오늘 이전 날짜는 고를 수 없고, 둘 중 하나라도 취소하면 그대로 둡니다.
  Future<void> _pickDeadline(BuildContext context) async {
    if (submitting) return;
    final current = form.voteDeadlineAt;
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: current != null && !current.isBefore(today)
          ? current
          : today,
      firstDate: today,
      lastDate: DateTime(today.year + 1, today.month, today.day),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: current != null
          ? TimeOfDay.fromDateTime(current)
          : const TimeOfDay(hour: 23, minute: 59),
    );
    if (time == null || !context.mounted) return;
    onDeadlineChanged(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 18,
        children: [
          // 화면 제목과 안내 문구
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text('일정 만들기', style: MoaText.titleXl),
                Text(
                  '후보 시간을 정하면 투표가 시작돼요.',
                  style: MoaText.body.copyWith(color: MoaColors.textSecondary),
                ),
              ],
            ),
          ),
          // 일정 이름. 서버 제한(50자)을 넘겨 입력하지 않게 막습니다.
          VoteField(
            label: '일정 이름',
            error: form.titleError,
            // 이름 칸은 처음 그릴 때 받은 이름으로 채우고, 이후 입력은 onTitleChanged 로 알립니다.
            input: TextFormField(
              initialValue: form.title,
              onChanged: onTitleChanged,
              readOnly: submitting,
              inputFormatters: [LengthLimitingTextInputFormatter(50)],
              style: MoaText.body,
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: '일정 이름을 입력하세요',
                hintStyle: MoaText.body.copyWith(
                  color: MoaColors.onDarkSecondary,
                ),
              ),
            ),
          ),
          VoteField(
            label: '후보 날짜',
            icon: 'calendar_field',
            value: form.datesLabel,
            placeholder: '날짜를 골라 주세요',
            error: form.datesError,
            onTap: () => _pickDates(context),
          ),
          VoteField(
            label: '후보 시간',
            icon: 'clock_field',
            value: form.timeRange.label,
            error: form.timeRangeError,
            onTap: () => _pickTimeRange(context),
          ),
          VoteField(
            label: '투표 마감',
            icon: 'hourglass_field',
            value: form.voteDeadlineAt?.fieldLabel,
            placeholder: '마감 일시를 골라 주세요',
            error: form.deadlineError,
            onTap: () => _pickDeadline(context),
          ),
        ],
      ),
    );
  }
}

/// 빈 항목 안내와 "투표 시작하기" 버튼입니다.
/// 빈 항목이 있으면 버튼이 회색이지만 눌립니다. 만드는 중에는 눌리지 않습니다.
class _SubmitBar extends StatelessWidget {
  const _SubmitBar({
    required this.form,
    required this.submitting,
    required this.onSubmit,
  });

  final VoteCreateForm form;
  final bool submitting;
  final VoidCallback onSubmit;

  bool get _enabled => form.canSubmit && !submitting;

  VoidCallback? get _onPressed => submitting ? null : onSubmit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        spacing: 10,
        children: [
          if (form.missingHint case final hint?)
            Text(
              hint,
              style: MoaText.caption.copyWith(color: MoaColors.textSecondary),
            ),
          VotePrimaryButton(
            label: '투표 시작하기',
            enabled: _enabled,
            onPressed: _onPressed,
          ),
        ],
      ),
    );
  }
}
