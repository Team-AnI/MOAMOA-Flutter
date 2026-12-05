enum SettlementType {
  general,
  regularDues,
  unknown;

  static SettlementType fromServer(Object? value) => switch (value) {
    'GENERAL' => general,
    'REGULAR_DUES' => regularDues,
    _ => unknown,
  };
}
