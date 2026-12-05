enum DuesCycle {
  weekly,
  monthly,
  unknown;

  static DuesCycle fromServer(Object? value) => switch (value) {
    'WEEKLY' => weekly,
    'MONTHLY' => monthly,
    _ => unknown,
  };
  String get serverValue => name.toUpperCase();
}
