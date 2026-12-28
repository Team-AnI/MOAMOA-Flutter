// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attendance_member.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AttendanceMember {

 int get memberId; String? get userName; ProfileColor get profileColor; AttendanceStatus? get status;
/// Create a copy of AttendanceMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendanceMemberCopyWith<AttendanceMember> get copyWith => _$AttendanceMemberCopyWithImpl<AttendanceMember>(this as AttendanceMember, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceMember&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.profileColor, profileColor) || other.profileColor == profileColor)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,memberId,userName,profileColor,status);

@override
String toString() {
  return 'AttendanceMember(memberId: $memberId, userName: $userName, profileColor: $profileColor, status: $status)';
}


}

/// @nodoc
abstract mixin class $AttendanceMemberCopyWith<$Res>  {
  factory $AttendanceMemberCopyWith(AttendanceMember value, $Res Function(AttendanceMember) _then) = _$AttendanceMemberCopyWithImpl;
@useResult
$Res call({
 int memberId, String? userName, ProfileColor profileColor, AttendanceStatus? status
});




}
/// @nodoc
class _$AttendanceMemberCopyWithImpl<$Res>
    implements $AttendanceMemberCopyWith<$Res> {
  _$AttendanceMemberCopyWithImpl(this._self, this._then);

  final AttendanceMember _self;
  final $Res Function(AttendanceMember) _then;

/// Create a copy of AttendanceMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberId = null,Object? userName = freezed,Object? profileColor = null,Object? status = freezed,}) {
  return _then(AttendanceMember(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as int,userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,profileColor: null == profileColor ? _self.profileColor : profileColor // ignore: cast_nullable_to_non_nullable
as ProfileColor,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AttendanceStatus?,
  ));
}

}


/// Adds pattern-matching-related methods to [AttendanceMember].
extension AttendanceMemberPatterns on AttendanceMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttendanceMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttendanceMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttendanceMember value)  $default,){
final _that = this;
switch (_that) {
case _AttendanceMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttendanceMember value)?  $default,){
final _that = this;
switch (_that) {
case _AttendanceMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int memberId,  String? userName,  ProfileColor profileColor,  AttendanceStatus? status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttendanceMember() when $default != null:
return $default(_that.memberId,_that.userName,_that.profileColor,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int memberId,  String? userName,  ProfileColor profileColor,  AttendanceStatus? status)  $default,) {final _that = this;
switch (_that) {
case _AttendanceMember():
return $default(_that.memberId,_that.userName,_that.profileColor,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int memberId,  String? userName,  ProfileColor profileColor,  AttendanceStatus? status)?  $default,) {final _that = this;
switch (_that) {
case _AttendanceMember() when $default != null:
return $default(_that.memberId,_that.userName,_that.profileColor,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _AttendanceMember implements AttendanceMember {
  const _AttendanceMember({required this.memberId, this.userName, required this.profileColor, this.status});
  

@override final  int memberId;
@override final  String? userName;
@override final  ProfileColor profileColor;
@override final  AttendanceStatus? status;

/// Create a copy of AttendanceMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendanceMemberCopyWith<_AttendanceMember> get copyWith => __$AttendanceMemberCopyWithImpl<_AttendanceMember>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendanceMember&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.profileColor, profileColor) || other.profileColor == profileColor)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,memberId,userName,profileColor,status);

@override
String toString() {
  return 'AttendanceMember(memberId: $memberId, userName: $userName, profileColor: $profileColor, status: $status)';
}


}

/// @nodoc
abstract mixin class _$AttendanceMemberCopyWith<$Res> implements $AttendanceMemberCopyWith<$Res> {
  factory _$AttendanceMemberCopyWith(_AttendanceMember value, $Res Function(_AttendanceMember) _then) = __$AttendanceMemberCopyWithImpl;
@override @useResult
$Res call({
 int memberId, String? userName, ProfileColor profileColor, AttendanceStatus? status
});




}
/// @nodoc
class __$AttendanceMemberCopyWithImpl<$Res>
    implements _$AttendanceMemberCopyWith<$Res> {
  __$AttendanceMemberCopyWithImpl(this._self, this._then);

  final _AttendanceMember _self;
  final $Res Function(_AttendanceMember) _then;

/// Create a copy of AttendanceMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberId = null,Object? userName = freezed,Object? profileColor = null,Object? status = freezed,}) {
  return _then(_AttendanceMember(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as int,userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,profileColor: null == profileColor ? _self.profileColor : profileColor // ignore: cast_nullable_to_non_nullable
as ProfileColor,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AttendanceStatus?,
  ));
}


}

// dart format on
