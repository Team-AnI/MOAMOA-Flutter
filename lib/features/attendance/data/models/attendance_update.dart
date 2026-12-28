import 'package:freezed_annotation/freezed_annotation.dart';

part 'attendance_update.freezed.dart';
part 'attendance_update.g.dart';

/// 출석 처리(6-1) 요청의 구성원 한 명 몫입니다.
///
/// [memberId] 는 구성원 목록(1-7)의 memberId 입니다.
/// [status] 는 서버 값 그대로 PRESENT(출석) · LATE(지각) · ABSENT(결석) 중 하나입니다. 조회 전용 UNCHECKED 는 보낼 수 없습니다.
/// 앱의 출석 상태 값을 서버 값으로 바꾸는 건 Repository 가 맡습니다.
@freezed
abstract class AttendanceUpdate with _$AttendanceUpdate {
  const factory AttendanceUpdate({
    required int memberId,
    required String status,
  }) = _AttendanceUpdate;

  factory AttendanceUpdate.fromJson(Map<String, dynamic> json) =>
      _$AttendanceUpdateFromJson(json);
}
