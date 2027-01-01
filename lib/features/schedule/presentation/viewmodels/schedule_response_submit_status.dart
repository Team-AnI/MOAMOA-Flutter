/// 내 참석 응답 보내기 과정의 현재 단계입니다.
enum ScheduleResponseSubmitStatus {
  /// 아직 보내지 않았습니다.
  initial,

  /// 보내는 중입니다. 중복 요청은 무시합니다.
  submitting,

  /// 응답을 저장했습니다.
  success,

  /// 서버가 거절했거나(마감 지남 등) 연결에 실패했습니다. 다시 보낼 수 있습니다.
  failure,
}
