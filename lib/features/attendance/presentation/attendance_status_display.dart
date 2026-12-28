import 'package:flutter/material.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_status.dart';

/// 칩·인원 칸에 보여줄 문구와 색입니다.
extension AttendanceStatusDisplayX on AttendanceStatus {
  String get label => switch (this) {
    AttendanceStatus.present => '출석',
    AttendanceStatus.late => '지각',
    AttendanceStatus.absent => '결석',
  };

  /// 골랐을 때 칩 바탕색. 결석만 빨간색입니다.
  Color get pickedColor => switch (this) {
    AttendanceStatus.present || AttendanceStatus.late => MoaColors.accent,
    AttendanceStatus.absent => MoaColors.danger,
  };

  /// 인원 칸의 숫자 색입니다.
  Color get countColor => switch (this) {
    AttendanceStatus.present => MoaColors.accentText,
    AttendanceStatus.late => MoaColors.textPrimary,
    AttendanceStatus.absent => MoaColors.danger,
  };
}
