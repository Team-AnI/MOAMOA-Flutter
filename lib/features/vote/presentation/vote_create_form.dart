import 'package:freezed_annotation/freezed_annotation.dart';

import 'vote_format.dart';
import 'vote_time_range.dart';

part 'vote_create_form.freezed.dart';

/// 투표 만들기 화면의 입력값입니다. 화면은 이 값을 그리기만 하고, 값을 바꾸는 일은 화면을 쓰는 쪽이 합니다.
@freezed
abstract class VoteCreateForm with _$VoteCreateForm {
  const factory VoteCreateForm({
    @Default('') String title,

    /// 후보 날짜(시각 없음). 오름차순입니다.
    @Default(<DateTime>[]) List<DateTime> dates,
    @Default(VoteTimeRange()) VoteTimeRange timeRange,
    DateTime? voteDeadlineAt,

    /// 마지막으로 확인했을 때(고를 때·제출할 때) [voteDeadlineAt] 이 지금 이전이었으면 true 입니다.
    @Default(false) bool deadlinePassed,

    /// 빈 항목이 있는데 시작 버튼을 누르면 true 가 되어 항목마다 오류 문구를 보여줍니다.
    @Default(false) bool showErrors,
  }) = _VoteCreateForm;
}

extension VoteCreateFormX on VoteCreateForm {
  bool get _titleMissing => title.trim().isEmpty;

  /// 아직 채우지 않은 항목(이름, 후보 날짜, 투표 마감) 수
  int get missingCount => [
    _titleMissing,
    dates.isEmpty,
    voteDeadlineAt == null,
  ].where((missing) => missing).length;

  /// 모든 항목을 채웠고 마감이 지나지 않았으며 후보 시간 범위가 맞고 모든 후보 시각이 있으면 true 입니다.
  bool get canSubmit =>
      missingCount == 0 &&
      !deadlinePassed &&
      timeRange.isValid &&
      !hasSkippedTimes;

  /// 후보 날짜마다 후보 시각을 붙인 후보 시간 목록 (날짜 순, 같은 날은 시각 순)
  /// 자정에 시간을 더하지 않고 시·분으로 만들어 서머타임이 바뀌는 날에도 시각이 밀리지 않습니다.
  /// 서머타임이 시작돼 그날 없는 시각(예: 02:00 → 03:00)은 다른 후보와 겹치므로 빼고, [hasSkippedTimes] 로 알립니다.
  List<DateTime> get meetingTimes => [
    for (final (time, exists) in _candidates)
      if (exists) time,
  ];

  /// 서머타임 때문에 그날 없는 후보 시각이 있으면 true 입니다. 이때는 후보 시간을 바꿔야 투표를 시작할 수 있습니다.
  bool get hasSkippedTimes => _candidates.any((candidate) => !candidate.$2);

  /// (후보 시간, 그날 실제로 있는 시각인지)
  List<(DateTime, bool)> get _candidates => [
    for (final date in dates)
      for (final slot in timeRange.slots) _candidateOf(date, slot),
  ];

  /// 예: 2개 항목을 채우면 투표를 시작할 수 있어요. 다 채웠으면 null 입니다.
  String? get missingHint =>
      missingCount == 0 ? null : '$missingCount개 항목을 채우면 투표를 시작할 수 있어요';

  String? get titleError =>
      showErrors && _titleMissing ? '일정 이름을 입력해 주세요' : null;

  String? get datesError =>
      showErrors && dates.isEmpty ? '후보 날짜를 하나 이상 골라 주세요' : null;

  /// 서머타임 때문에 없는 후보 시각은 고르자마자 알려 줍니다. (서버는 겹치는 후보를 400 으로 거절합니다)
  String? get timeRangeError =>
      hasSkippedTimes ? '서머타임으로 없는 시간이 있어요. 후보 시간을 바꿔 주세요' : null;

  /// 지난 마감은 고르자마자 알려 주고, 빈 마감은 시작 버튼을 누른 뒤에 알려 줍니다.
  String? get deadlineError {
    if (deadlinePassed) return '투표 마감은 지금 이후로 골라 주세요';
    return showErrors && voteDeadlineAt == null ? '투표 마감을 골라 주세요' : null;
  }

  /// 예: 10/13 화 · 10/14 수. 고른 날짜가 없으면 null 입니다.
  String? get datesLabel => dates.isEmpty
      ? null
      : dates.map((date) => date.shortDateLabel).join(' · ');
}

/// [date] 의 [slot] 시각을 후보 시간으로 만듭니다.
/// 합친 결과가 고른 날짜·시·분 그대로면 그날 있는 시각이고, 서머타임이 시작돼 밀렸으면 없는 시각입니다.
(DateTime, bool) _candidateOf(DateTime date, Duration slot) {
  final time = DateTime(date.year, date.month, date.day, 0, slot.inMinutes);
  final exists =
      time.day == date.day && time.hour * 60 + time.minute == slot.inMinutes;
  return (time, exists);
}
