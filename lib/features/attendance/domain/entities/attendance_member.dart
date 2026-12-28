import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_status.dart';

part 'attendance_member.freezed.dart';

/// 출석 현황의 구성원 한 명입니다. (API 6-2)
///
/// [memberId] 는 구성원 목록(1-7)의 memberId 입니다. [status] 가 null 이면 관리자가 아직 체크하지 않았습니다.
@freezed
abstract class AttendanceMember with _$AttendanceMember {
  const factory AttendanceMember({
    required int memberId,
    String? userName,
    required ProfileColor profileColor,
    AttendanceStatus? status,
  }) = _AttendanceMember;
}
