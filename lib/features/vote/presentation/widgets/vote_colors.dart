import 'package:flutter/material.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

/// 투표 화면에서 쓰는 Figma 색 중 공통 토큰([MoaColors])에 없는 값입니다.
abstract final class VoteColors {
  /// heat/0~4: 투표 표의 칸 색. 가능 인원이 많을수록 진합니다. 0명(0단계)은 흰 칸입니다.
  static const heat = [
    MoaColors.raised,
    MoaColors.accentTint,
    Color(0xFFB8D4F2),
    Color(0xFF66A3E0),
    MoaColors.accentText,
  ];
}
