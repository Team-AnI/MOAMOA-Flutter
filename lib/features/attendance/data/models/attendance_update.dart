import 'package:freezed_annotation/freezed_annotation.dart';

import 'attendance_update_status.dart';

part 'attendance_update.freezed.dart';
part 'attendance_update.g.dart';

/// 출석 처리(6-1) 요청의 구성원 한 명 몫입니다.
///
/// [memberId] 는 구성원 목록(1-7)의 memberId 입니다.
@freezed
abstract class AttendanceUpdate with _$AttendanceUpdate {
  const factory AttendanceUpdate({
    required int memberId,
    required AttendanceUpdateStatus status,
  }) = _AttendanceUpdate;

  factory AttendanceUpdate.fromJson(Map<String, dynamic> json) =>
      _$AttendanceUpdateFromJson(json);
}
