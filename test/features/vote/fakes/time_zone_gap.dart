/// 테스트를 돌리는 기기 시간대에서 서머타임이 시작돼 없는 시각이 있는 날과 그 시(hour)입니다.
///
/// 내년 1년 동안 날마다 0~23시를 만들어 보고, 만든 시가 그대로가 아니면(예: 02:00 → 03:00) 그 날과 시를 돌려줍니다.
/// 서머타임이 없는 시간대(KST·UTC)면 null 입니다. 서머타임 테스트는 `TZ=America/New_York flutter test` 처럼 돌려 확인합니다.
(DateTime, int)? timeZoneGap() {
  final year = DateTime.now().year + 1;
  for (
    var day = DateTime(year);
    day.year == year;
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    for (var hour = 0; hour < 24; hour++) {
      if (DateTime(day.year, day.month, day.day, hour).hour != hour) {
        return (DateTime(day.year, day.month, day.day), hour);
      }
    }
  }
  return null;
}
