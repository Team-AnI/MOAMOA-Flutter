import 'package:freezed_annotation/freezed_annotation.dart';

/// 출석 처리(6-1)로 보낼 수 있는 출석 상태입니다.
///
/// 조회 응답 전용 값인 UNCHECKED(미체크)는 요청에 보낼 수 없어 넣지 않습니다.
enum AttendanceUpdateStatus {
  @JsonValue('PRESENT')
  present,
  @JsonValue('LATE')
  late,
  @JsonValue('ABSENT')
  absent,
}
