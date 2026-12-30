import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_member.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_status.dart';

part 'attendance_member_item.freezed.dart';

/// 출석 관리 화면의 구성원 한 줄입니다. [status] 가 null 이면 아직 체크하지 않았습니다.
@freezed
abstract class AttendanceMemberItem with _$AttendanceMemberItem {
  const factory AttendanceMemberItem({
    required int memberId,
    required String? userName,
    required ProfileColor profileColor,
    required AttendanceStatus? status,
  }) = _AttendanceMemberItem;
}

/// 인원 칸에 보여줄 상태별 인원입니다.
extension AttendanceMemberItemsX on List<AttendanceMemberItem> {
  int countOf(AttendanceStatus status) =>
      where((member) => member.status == status).length;

  int get uncheckedCount => where((member) => member.status == null).length;
}

/// 출석 현황(API 6-2)의 구성원을 화면의 한 줄로 바꿉니다.
extension AttendanceMemberItemX on AttendanceMember {
  AttendanceMemberItem get item => AttendanceMemberItem(
    memberId: memberId,
    userName: userName,
    profileColor: profileColor,
    status: status,
  );
}
