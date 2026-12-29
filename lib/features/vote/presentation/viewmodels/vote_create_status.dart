/// 투표 만들기 제출 과정의 현재 단계입니다.
enum VoteCreateStatus {
  /// 아직 제출하지 않았습니다.
  initial,

  /// 제출 중입니다. 중복 제출은 무시합니다.
  submitting,

  /// 투표를 만들었습니다.
  success,

  /// 서버가 거절했거나 연결에 실패했습니다. 다시 제출할 수 있습니다.
  failure,
}
