import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';

/// 참석 응답 시트에 보여줄 문구입니다.
extension ScheduleResponseStatusLabelX on ScheduleResponseStatus {
  String get label => switch (this) {
    ScheduleResponseStatus.attending => '참석할게요',
    ScheduleResponseStatus.undecided => '아직 모르겠어요',
    ScheduleResponseStatus.notAttending => '이번엔 불참할게요',
  };
}
