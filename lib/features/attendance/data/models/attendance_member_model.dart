import 'package:freezed_annotation/freezed_annotation.dart';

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
