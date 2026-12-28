// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'schedule_respondent.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScheduleRespondent {

 int get memberId; String? get userName; ProfileColor get profileColor; DateTime? get respondedAt;
/// Create a copy of ScheduleRespondent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleRespondentCopyWith<ScheduleRespondent> get copyWith => _$ScheduleRespondentCopyWithImpl<ScheduleRespondent>(this as ScheduleRespondent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleRespondent&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.profileColor, profileColor) || other.profileColor == profileColor)&&(identical(other.respondedAt, respondedAt) || other.respondedAt == respondedAt));
}


@override
int get hashCode => Object.hash(runtimeType,memberId,userName,profileColor,respondedAt);

@override
String toString() {
  return 'ScheduleRespondent(memberId: $memberId, userName: $userName, profileColor: $profileColor, respondedAt: $respondedAt)';
}


}

/// @nodoc
abstract mixin class $ScheduleRespondentCopyWith<$Res>  {
  factory $ScheduleRespondentCopyWith(ScheduleRespondent value, $Res Function(ScheduleRespondent) _then) = _$ScheduleRespondentCopyWithImpl;
@useResult
$Res call({
 int memberId, String? userName, ProfileColor profileColor, DateTime? respondedAt
});




}
/// @nodoc
class _$ScheduleRespondentCopyWithImpl<$Res>
    implements $ScheduleRespondentCopyWith<$Res> {
  _$ScheduleRespondentCopyWithImpl(this._self, this._then);

  final ScheduleRespondent _self;
  final $Res Function(ScheduleRespondent) _then;

/// Create a copy of ScheduleRespondent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberId = null,Object? userName = freezed,Object? profileColor = null,Object? respondedAt = freezed,}) {
  return _then(ScheduleRespondent(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as int,userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,profileColor: null == profileColor ? _self.profileColor : profileColor // ignore: cast_nullable_to_non_nullable
as ProfileColor,respondedAt: freezed == respondedAt ? _self.respondedAt : respondedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleRespondent].
extension ScheduleRespondentPatterns on ScheduleRespondent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleRespondent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleRespondent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleRespondent value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleRespondent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleRespondent value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleRespondent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int memberId,  String? userName,  ProfileColor profileColor,  DateTime? respondedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleRespondent() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int memberId,  String? userName,  ProfileColor profileColor,  DateTime? respondedAt)  $default,) {final _that = this;
switch (_that) {
case _ScheduleRespondent():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int memberId,  String? userName,  ProfileColor profileColor,  DateTime? respondedAt)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleRespondent() when $default != null:
return $default(_that.memberId,_that.userName,_that.profileColor,_that.respondedAt);case _:
  return null;

}
}

}

/// @nodoc


class _ScheduleRespondent implements ScheduleRespondent {
  const _ScheduleRespondent({required this.memberId, this.userName, required this.profileColor, this.respondedAt});
  

@override final  int memberId;
@override final  String? userName;
@override final  ProfileColor profileColor;
@override final  DateTime? respondedAt;

/// Create a copy of ScheduleRespondent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleRespondentCopyWith<_ScheduleRespondent> get copyWith => __$ScheduleRespondentCopyWithImpl<_ScheduleRespondent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleRespondent&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.profileColor, profileColor) || other.profileColor == profileColor)&&(identical(other.respondedAt, respondedAt) || other.respondedAt == respondedAt));
}


@override
int get hashCode => Object.hash(runtimeType,memberId,userName,profileColor,respondedAt);

@override
String toString() {
  return 'ScheduleRespondent(memberId: $memberId, userName: $userName, profileColor: $profileColor, respondedAt: $respondedAt)';
}


}

/// @nodoc
abstract mixin class _$ScheduleRespondentCopyWith<$Res> implements $ScheduleRespondentCopyWith<$Res> {
  factory _$ScheduleRespondentCopyWith(_ScheduleRespondent value, $Res Function(_ScheduleRespondent) _then) = __$ScheduleRespondentCopyWithImpl;
@override @useResult
$Res call({
 int memberId, String? userName, ProfileColor profileColor, DateTime? respondedAt
});




}
/// @nodoc
class __$ScheduleRespondentCopyWithImpl<$Res>
    implements _$ScheduleRespondentCopyWith<$Res> {
  __$ScheduleRespondentCopyWithImpl(this._self, this._then);

  final _ScheduleRespondent _self;
  final $Res Function(_ScheduleRespondent) _then;

/// Create a copy of ScheduleRespondent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberId = null,Object? userName = freezed,Object? profileColor = null,Object? respondedAt = freezed,}) {
  return _then(_ScheduleRespondent(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as int,userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,profileColor: null == profileColor ? _self.profileColor : profileColor // ignore: cast_nullable_to_non_nullable
as ProfileColor,respondedAt: freezed == respondedAt ? _self.respondedAt : respondedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
