enum DuesCycle {
  weekly,
  monthly,
  unknown;

  static DuesCycle fromServer(Object? value) => switch (value) {
    'WEEKLY' => weekly,
    'MONTHLY' => monthly,
    _ => unknown,
  };

  /// 응답에서만 허용하는 unknown은 생성·수정 요청에 사용할 수 없습니다.
  String get serverValue => switch (this) {
    weekly => 'WEEKLY',
    monthly => 'MONTHLY',
    unknown => throw StateError('알 수 없는 회비 주기는 전송할 수 없습니다.'),
  };
}
