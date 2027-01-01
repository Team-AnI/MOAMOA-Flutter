import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_member.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_status.dart';

part 'attendance_member_model.freezed.dart';
part 'attendance_member_model.g.dart';

/// 출석 현황 조회(6-2) 응답의 attendances 항목. 모임의 현재 구성원 한 명입니다.
@freezed
abstract class AttendanceMemberModel with _$AttendanceMemberModel {
  const factory AttendanceMemberModel({
    required int memberId,
    String? userName,

    /// LIGHT_BLUE · GRAY · BLUE · DARK
    String? profileColor,

    /// PRESENT(출석) · LATE(지각) · ABSENT(결석) · UNCHECKED(관리자가 아직 체크하지 않음)
    required String status,
  }) = _AttendanceMemberModel;

  factory AttendanceMemberModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceMemberModelFromJson(json);
}

extension AttendanceMemberModelX on AttendanceMemberModel {
  AttendanceMember toEntity() => AttendanceMember(
    memberId: memberId,
    userName: userName,
    profileColor: ProfileColor.fromServer(profileColor),
    status: _status,
  );

  /// 미체크(UNCHECKED)는 상태가 없는 것(null)입니다. 모르는 값이면 FormatException 을 던져 Repository 가 `UnexpectedFailure` 로 바꾸게 합니다.
  AttendanceStatus? get _status => switch (status) {
    'PRESENT' => AttendanceStatus.present,
    'LATE' => AttendanceStatus.late,
    'ABSENT' => AttendanceStatus.absent,
    'UNCHECKED' => null,
    _ => throw FormatException('알 수 없는 출석 상태입니다: $status'),
  };
}
