import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';

/// 참석 응답 시트에 보여줄 문구입니다.
extension ScheduleResponseStatusLabelX on ScheduleResponseStatus {
  String get label => switch (this) {
    ScheduleResponseStatus.attending => '참석할게요',
    ScheduleResponseStatus.undecided => '아직 모르겠어요',
    ScheduleResponseStatus.notAttending => '이번엔 불참할게요',
  };
}

/// 일정 상세의 응답 버튼에 붙이는 짧은 문구입니다. 예: 응답 바꾸기 · 참석
extension ScheduleResponseStatusShortLabelX on ScheduleResponseStatus {
  String get shortLabel => switch (this) {
    ScheduleResponseStatus.attending => '참석',
    ScheduleResponseStatus.undecided => '미정',
    ScheduleResponseStatus.notAttending => '불참',
  };
}
