/// 출석 저장 과정의 현재 단계입니다.
enum AttendanceUpdateStatus {
  /// 아직 저장하지 않았습니다.
  initial,

  /// 저장 중입니다. 그동안 다른 칩을 눌러도 무시합니다.
  submitting,

  /// 저장했습니다.
  success,

  /// 서버가 거절했거나 연결에 실패했습니다. 다시 누를 수 있습니다.
  failure,
}
