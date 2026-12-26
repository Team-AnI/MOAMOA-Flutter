import 'package:freezed_annotation/freezed_annotation.dart';

/// 내 참석 응답(2-6)으로 보낼 수 있는 참석 여부입니다.
enum ScheduleResponseStatus {
  @JsonValue('ATTENDING')
  attending,
  @JsonValue('NOT_ATTENDING')
  notAttending,
  @JsonValue('UNDECIDED')
  undecided,
}
