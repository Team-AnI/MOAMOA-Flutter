/// 앱에서 조립하는 모임 목록 탭의 선택 상태입니다.
enum MeetingTab {
  home,
  schedule,
  notice;

  bool get showsMeetingHeader => this != schedule;

  String get homeIcon => this == home ? 'home' : 'home_outline';

  String get scheduleIcon =>
      this == schedule ? 'home_calendar_fill' : 'home_calendar';
}
