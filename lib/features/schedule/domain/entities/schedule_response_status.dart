/// 일정 참석 응답 (API 2-6·2-7 의 ATTENDING · NOT_ATTENDING · UNDECIDED)
///
/// 아직 응답하지 않은 것은 응답이 없는 것(null)으로 나타냅니다.
enum ScheduleResponseStatus { attending, notAttending, undecided }
