import 'package:moamoa/features/schedule/presentation/schedule_format.dart';

/// 출석 관리 화면의 일정 날짜 문구입니다.
extension AttendanceScheduleDateLabelX on DateTime {
  /// 예: 9월 9일(수)
  String get attendanceDateLabel => '$month월 $day일($weekdayKo)';
}
