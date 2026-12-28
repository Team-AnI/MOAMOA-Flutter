// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attendance_member_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AttendanceMemberItem {

 int get memberId; String? get userName; ProfileColor get profileColor; AttendanceStatus? get status;
/// Create a copy of AttendanceMemberItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendanceMemberItemCopyWith<AttendanceMemberItem> get copyWith => _$AttendanceMemberItemCopyWithImpl<AttendanceMemberItem>(this as AttendanceMemberItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceMemberItem&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.profileColor, profileColor) || other.profileColor == profileColor)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,memberId,userName,profileColor,status);

@override
String toString() {
  return 'AttendanceMemberItem(memberId: $memberId, userName: $userName, profileColor: $profileColor, status: $status)';
}


}

/// @nodoc
abstract mixin class $AttendanceMemberItemCopyWith<$Res>  {
  factory $AttendanceMemberItemCopyWith(AttendanceMemberItem value, $Res Function(AttendanceMemberItem) _then) = _$AttendanceMemberItemCopyWithImpl;
@useResult
$Res call({
 int memberId, String? userName, ProfileColor profileColor, AttendanceStatus? status
});




}
/// @nodoc
class _$AttendanceMemberItemCopyWithImpl<$Res>
    implements $AttendanceMemberItemCopyWith<$Res> {
  _$AttendanceMemberItemCopyWithImpl(this._self, this._then);

  final AttendanceMemberItem _self;
  final $Res Function(AttendanceMemberItem) _then;

/// Create a copy of AttendanceMemberItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberId = null,Object? userName = freezed,Object? profileColor = null,Object? status = freezed,}) {
  return _then(AttendanceMemberItem(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as int,userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,profileColor: null == profileColor ? _self.profileColor : profileColor // ignore: cast_nullable_to_non_nullable
as ProfileColor,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AttendanceStatus?,
  ));
}

}


/// Adds pattern-matching-related methods to [AttendanceMemberItem].
extension AttendanceMemberItemPatterns on AttendanceMemberItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttendanceMemberItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttendanceMemberItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttendanceMemberItem value)  $default,){
final _that = this;
switch (_that) {
case _AttendanceMemberItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttendanceMemberItem value)?  $default,){
final _that = this;
switch (_that) {
case _AttendanceMemberItem() when $default != null:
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
case _AttendanceMemberItem() when $default != null:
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
case _AttendanceMemberItem():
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
case _AttendanceMemberItem() when $default != null:
return $default(_that.memberId,_that.userName,_that.profileColor,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _AttendanceMemberItem implements AttendanceMemberItem {
  const _AttendanceMemberItem({required this.memberId, required this.userName, required this.profileColor, required this.status});
  

@override final  int memberId;
@override final  String? userName;
@override final  ProfileColor profileColor;
@override final  AttendanceStatus? status;

/// Create a copy of AttendanceMemberItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendanceMemberItemCopyWith<_AttendanceMemberItem> get copyWith => __$AttendanceMemberItemCopyWithImpl<_AttendanceMemberItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendanceMemberItem&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.profileColor, profileColor) || other.profileColor == profileColor)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,memberId,userName,profileColor,status);

@override
String toString() {
  return 'AttendanceMemberItem(memberId: $memberId, userName: $userName, profileColor: $profileColor, status: $status)';
}


}

/// @nodoc
abstract mixin class _$AttendanceMemberItemCopyWith<$Res> implements $AttendanceMemberItemCopyWith<$Res> {
  factory _$AttendanceMemberItemCopyWith(_AttendanceMemberItem value, $Res Function(_AttendanceMemberItem) _then) = __$AttendanceMemberItemCopyWithImpl;
@override @useResult
$Res call({
 int memberId, String? userName, ProfileColor profileColor, AttendanceStatus? status
});




}
/// @nodoc
class __$AttendanceMemberItemCopyWithImpl<$Res>
    implements _$AttendanceMemberItemCopyWith<$Res> {
  __$AttendanceMemberItemCopyWithImpl(this._self, this._then);

  final _AttendanceMemberItem _self;
  final $Res Function(_AttendanceMemberItem) _then;

/// Create a copy of AttendanceMemberItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberId = null,Object? userName = freezed,Object? profileColor = null,Object? status = freezed,}) {
  return _then(_AttendanceMemberItem(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as int,userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,profileColor: null == profileColor ? _self.profileColor : profileColor // ignore: cast_nullable_to_non_nullable
as ProfileColor,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AttendanceStatus?,
  ));
}


}

// dart format on
