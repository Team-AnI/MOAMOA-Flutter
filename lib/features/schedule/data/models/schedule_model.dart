import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';

part 'schedule_model.freezed.dart';
part 'schedule_model.g.dart';

/// 일정 목록/상세 응답. 일시는 ISO=8601 문자열이 DateTime으로 변환됩니다.
/// 목록 응답에는 description이 없습니다
/// status 는 서버 값(SCHEDULED·VOTING·CONFIRMED·CANCELED) 그대로 받고, 없으면 도메인 기본값과 같은 SCHEDULED 로 읽습니다.
@freezed
abstract class ScheduleModel with _$ScheduleModel {
  const factory ScheduleModel({
    @JsonKey(name: 'scheduleId') required int id,
    required String title,
    @Default('') String description,
    required DateTime startAt,
    DateTime? endAt,
    @Default('') String location,
    @Default('SCHEDULED') String status,
  }) = _ScheduleModel;

  factory ScheduleModel.fromJson(Map<String, dynamic> json) =>
      _$ScheduleModelFromJson(json);
}

/// 응답 DTO 를 도메인 Entity 로 변환합니다.
extension ScheduleModelX on ScheduleModel {
  Schedule toEntity() => Schedule(
    id: id,
    title: title,
    description: description,
    startAt: startAt,
    endAt: endAt,
    location: location,
    status: _status,
  );

  /// 앱이 모르는 상태 값이면 목록이 깨지지 않게 [ScheduleStatus.unknown] 으로 바꿉니다.
  ScheduleStatus get _status => switch (status) {
    'SCHEDULED' => ScheduleStatus.scheduled,
    'VOTING' => ScheduleStatus.voting,
    'CONFIRMED' => ScheduleStatus.confirmed,
    'CANCELED' => ScheduleStatus.canceled,
    _ => ScheduleStatus.unknown,
  };
}
