import '../../domain/entities/current_group.dart';
import '../../domain/entities/group.dart';
import 'member_role_display.dart';

/// 서버에서 받은 구성원 수의 화면 표시 규칙입니다.
extension GroupDisplayX on Group {
  String? get memberCountText {
    final count = memberCount;
    return count is int && count >= 0 ? '$count명' : null;
  }

  String? get memberCountLabel {
    final text = memberCountText;
    return text == null ? null : '구성원 $text';
  }
}

/// 목록 카드의 인원 수와 역할 대체 문구입니다.
extension CurrentGroupDisplayX on CurrentGroup {
  String get listSubtitle =>
      group.memberCountLabel ?? membership.role.displayLabel;
}
