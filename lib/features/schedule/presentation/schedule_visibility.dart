import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';

/// 일정을 어느 화면에 보여줄지 정합니다.
extension ScheduleVisibilityX on Schedule {
  /// 캘린더에 보여줄 일정인지입니다. 바로 만든 일정과 투표로 확정한 일정만 보여줍니다.
  ///
  /// - 투표 중이거나 취소된 일정은 캘린더에 표시하지 않습니다. (PRD 8.3)
  /// - 투표 중 일정의 시작 일시에는 가장 이른 후보 시간이 임시로 들어 있어, 넣으면 일정이 없는 날에 점이 찍힙니다.
  /// - 앱이 모르는 상태의 일정도 시작 일시가 실제 일정인지 알 수 없어 표시하지 않습니다.
  bool get isShownOnCalendar => switch (status) {
    ScheduleStatus.scheduled || ScheduleStatus.confirmed => true,
    ScheduleStatus.voting ||
    ScheduleStatus.canceled ||
    ScheduleStatus.unknown => false,
  };

  /// 목록에 보여줄 일정인지입니다. 투표 중 일정은 "투표 중" 으로 보여줍니다.
  ///
  /// 취소된 일정과 앱이 모르는 상태의 일정은 상태 라벨이 "확정"·"지난 일정" 으로 잘못 보여서 표시하지 않습니다.
  bool get isShownOnList => switch (status) {
    ScheduleStatus.scheduled ||
    ScheduleStatus.confirmed ||
    ScheduleStatus.voting => true,
    ScheduleStatus.canceled || ScheduleStatus.unknown => false,
  };
}
