// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'regular_due_create_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RegularDueCreateModel _$RegularDueCreateModelFromJson(
  Map<String, dynamic> json,
) => _RegularDueCreateModel(
  regularDuesId: readSettlementId(json['regularDuesId']),
  title: json['title'] as String,
  isActive: json['isActive'] as bool,
  currentPeriodBilled: json['currentPeriodBilled'] as bool,
);

Map<String, dynamic> _$RegularDueCreateModelToJson(
  _RegularDueCreateModel instance,
) => <String, dynamic>{
  'regularDuesId': instance.regularDuesId,
  'title': instance.title,
  'isActive': instance.isActive,
  'currentPeriodBilled': instance.currentPeriodBilled,
};
