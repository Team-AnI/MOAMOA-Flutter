import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/core/constants/profile_color.dart';

part 'schedule_responder.freezed.dart';

/// 참석 응답 섹션의 프로필 동그라미 한 개에 쓰는 구성원 이름과 프로필 색입니다.
@freezed
abstract class ScheduleResponder with _$ScheduleResponder {
  const factory ScheduleResponder({
    required String? userName,
    required ProfileColor profileColor,
  }) = _ScheduleResponder;
}
