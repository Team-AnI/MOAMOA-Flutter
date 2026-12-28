/// 관리자가 체크한 출석 상태 (API 6-1·6-2 의 PRESENT · LATE · ABSENT)
///
/// 아직 체크하지 않은 미체크(UNCHECKED)는 상태가 없는 것(null)으로 나타냅니다.
enum AttendanceStatus { present, late, absent }
