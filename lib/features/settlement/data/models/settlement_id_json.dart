/// JSON 식별자를 소수 절삭이나 문자열 변환 없이 읽습니다.
int readSettlementId(Object? value) {
  if (value is int) return value;
  if (value is double && value.isFinite) {
    final integer = value.toInt();
    if (integer.toDouble() == value) return integer;
  }
  throw const FormatException('Expected an integer identifier');
}

int? readOptionalSettlementId(Object? value) =>
    value == null ? null : readSettlementId(value);
