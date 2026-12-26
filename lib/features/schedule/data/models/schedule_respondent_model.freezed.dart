// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'schedule_respondent_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScheduleRespondentModel {

 int get memberId; String? get userName;/// LIGHT_BLUE · GRAY · BLUE · DARK
 String? get profileColor;/// 마지막으로 응답한 일시. noResponseMembers 항목에는 없습니다.
 DateTime? get respondedAt;
/// Create a copy of ScheduleRespondentModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleRespondentModelCopyWith<ScheduleRespondentModel> get copyWith => _$ScheduleRespondentModelCopyWithImpl<ScheduleRespondentModel>(this as ScheduleRespondentModel, _$identity);

  /// Serializes this ScheduleRespondentModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleRespondentModel&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.profileColor, profileColor) || other.profileColor == profileColor)&&(identical(other.respondedAt, respondedAt) || other.respondedAt == respondedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,userName,profileColor,respondedAt);

@override
String toString() {
  return 'ScheduleRespondentModel(memberId: $memberId, userName: $userName, profileColor: $profileColor, respondedAt: $respondedAt)';
}


}

/// @nodoc
abstract mixin class $ScheduleRespondentModelCopyWith<$Res>  {
  factory $ScheduleRespondentModelCopyWith(ScheduleRespondentModel value, $Res Function(ScheduleRespondentModel) _then) = _$ScheduleRespondentModelCopyWithImpl;
@useResult
$Res call({
 int memberId, String? userName, String? profileColor, DateTime? respondedAt
});




}
/// @nodoc
class _$ScheduleRespondentModelCopyWithImpl<$Res>
    implements $ScheduleRespondentModelCopyWith<$Res> {
  _$ScheduleRespondentModelCopyWithImpl(this._self, this._then);

  final ScheduleRespondentModel _self;
  final $Res Function(ScheduleRespondentModel) _then;

/// Create a copy of ScheduleRespondentModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberId = null,Object? userName = freezed,Object? profileColor = freezed,Object? respondedAt = freezed,}) {
  return _then(ScheduleRespondentModel(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as int,userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,profileColor: freezed == profileColor ? _self.profileColor : profileColor // ignore: cast_nullable_to_non_nullable
as String?,respondedAt: freezed == respondedAt ? _self.respondedAt : respondedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleRespondentModel].
extension ScheduleRespondentModelPatterns on ScheduleRespondentModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleRespondentModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleRespondentModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleRespondentModel value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleRespondentModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleRespondentModel value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleRespondentModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int memberId,  String? userName,  String? profileColor,  DateTime? respondedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleRespondentModel() when $default != null:
return $default(_that.memberId,_that.userName,_that.profileColor,_that.respondedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int memberId,  String? userName,  String? profileColor,  DateTime? respondedAt)  $default,) {final _that = this;
switch (_that) {
case _ScheduleRespondentModel():
return $default(_that.memberId,_that.userName,_that.profileColor,_that.respondedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int memberId,  String? userName,  String? profileColor,  DateTime? respondedAt)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleRespondentModel() when $default != null:
return $default(_that.memberId,_that.userName,_that.profileColor,_that.respondedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScheduleRespondentModel implements ScheduleRespondentModel {
  const _ScheduleRespondentModel({required this.memberId, this.userName, this.profileColor, this.respondedAt});
  factory _ScheduleRespondentModel.fromJson(Map<String, dynamic> json) => _$ScheduleRespondentModelFromJson(json);

@override final  int memberId;
@override final  String? userName;
/// LIGHT_BLUE · GRAY · BLUE · DARK
@override final  String? profileColor;
/// 마지막으로 응답한 일시. noResponseMembers 항목에는 없습니다.
@override final  DateTime? respondedAt;

/// Create a copy of ScheduleRespondentModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleRespondentModelCopyWith<_ScheduleRespondentModel> get copyWith => __$ScheduleRespondentModelCopyWithImpl<_ScheduleRespondentModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScheduleRespondentModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleRespondentModel&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.profileColor, profileColor) || other.profileColor == profileColor)&&(identical(other.respondedAt, respondedAt) || other.respondedAt == respondedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,userName,profileColor,respondedAt);

@override
String toString() {
  return 'ScheduleRespondentModel(memberId: $memberId, userName: $userName, profileColor: $profileColor, respondedAt: $respondedAt)';
}


}

/// @nodoc
abstract mixin class _$ScheduleRespondentModelCopyWith<$Res> implements $ScheduleRespondentModelCopyWith<$Res> {
  factory _$ScheduleRespondentModelCopyWith(_ScheduleRespondentModel value, $Res Function(_ScheduleRespondentModel) _then) = __$ScheduleRespondentModelCopyWithImpl;
@override @useResult
$Res call({
 int memberId, String? userName, String? profileColor, DateTime? respondedAt
});




}
/// @nodoc
class __$ScheduleRespondentModelCopyWithImpl<$Res>
    implements _$ScheduleRespondentModelCopyWith<$Res> {
  __$ScheduleRespondentModelCopyWithImpl(this._self, this._then);

  final _ScheduleRespondentModel _self;
  final $Res Function(_ScheduleRespondentModel) _then;

/// Create a copy of ScheduleRespondentModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberId = null,Object? userName = freezed,Object? profileColor = freezed,Object? respondedAt = freezed,}) {
  return _then(_ScheduleRespondentModel(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as int,userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,profileColor: freezed == profileColor ? _self.profileColor : profileColor // ignore: cast_nullable_to_non_nullable
as String?,respondedAt: freezed == respondedAt ? _self.respondedAt : respondedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
