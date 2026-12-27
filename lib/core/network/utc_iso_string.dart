/// 서버에 보낼 일시를 UTC ISO-8601 문자열로 바꿉니다.
///
/// 요청 모델에서 `@JsonKey(toJson: utcIsoString)` 로 씁니다.
String utcIsoString(DateTime dateTime) => dateTime.toUtc().toIso8601String();

/// 선택 항목 일시를 [utcIsoString] 으로 바꿉니다. 값이 없으면 null 입니다.
String? utcIsoStringOrNull(DateTime? dateTime) =>
    dateTime == null ? null : utcIsoString(dateTime);

/// 여러 일시를 [utcIsoString] 으로 바꿉니다.
List<String> utcIsoStrings(List<DateTime> dateTimes) =>
    dateTimes.map(utcIsoString).toList();
