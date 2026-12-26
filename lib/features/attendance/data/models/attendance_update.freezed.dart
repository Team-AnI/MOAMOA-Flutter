// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attendance_update.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AttendanceUpdate {

 int get memberId; AttendanceUpdateStatus get status;
/// Create a copy of AttendanceUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendanceUpdateCopyWith<AttendanceUpdate> get copyWith => _$AttendanceUpdateCopyWithImpl<AttendanceUpdate>(this as AttendanceUpdate, _$identity);

  /// Serializes this AttendanceUpdate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceUpdate&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,status);

@override
String toString() {
  return 'AttendanceUpdate(memberId: $memberId, status: $status)';
}


}

/// @nodoc
abstract mixin class $AttendanceUpdateCopyWith<$Res>  {
  factory $AttendanceUpdateCopyWith(AttendanceUpdate value, $Res Function(AttendanceUpdate) _then) = _$AttendanceUpdateCopyWithImpl;
@useResult
$Res call({
 int memberId, AttendanceUpdateStatus status
});




}
/// @nodoc
class _$AttendanceUpdateCopyWithImpl<$Res>
    implements $AttendanceUpdateCopyWith<$Res> {
  _$AttendanceUpdateCopyWithImpl(this._self, this._then);

  final AttendanceUpdate _self;
  final $Res Function(AttendanceUpdate) _then;

/// Create a copy of AttendanceUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberId = null,Object? status = null,}) {
  return _then(AttendanceUpdate(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AttendanceUpdateStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [AttendanceUpdate].
extension AttendanceUpdatePatterns on AttendanceUpdate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttendanceUpdate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttendanceUpdate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttendanceUpdate value)  $default,){
final _that = this;
switch (_that) {
case _AttendanceUpdate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttendanceUpdate value)?  $default,){
final _that = this;
switch (_that) {
case _AttendanceUpdate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int memberId,  AttendanceUpdateStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttendanceUpdate() when $default != null:
return $default(_that.memberId,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int memberId,  AttendanceUpdateStatus status)  $default,) {final _that = this;
switch (_that) {
case _AttendanceUpdate():
return $default(_that.memberId,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int memberId,  AttendanceUpdateStatus status)?  $default,) {final _that = this;
switch (_that) {
case _AttendanceUpdate() when $default != null:
return $default(_that.memberId,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AttendanceUpdate implements AttendanceUpdate {
  const _AttendanceUpdate({required this.memberId, required this.status});
  factory _AttendanceUpdate.fromJson(Map<String, dynamic> json) => _$AttendanceUpdateFromJson(json);

@override final  int memberId;
@override final  AttendanceUpdateStatus status;

/// Create a copy of AttendanceUpdate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendanceUpdateCopyWith<_AttendanceUpdate> get copyWith => __$AttendanceUpdateCopyWithImpl<_AttendanceUpdate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttendanceUpdateToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendanceUpdate&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,status);

@override
String toString() {
  return 'AttendanceUpdate(memberId: $memberId, status: $status)';
}


}

/// @nodoc
abstract mixin class _$AttendanceUpdateCopyWith<$Res> implements $AttendanceUpdateCopyWith<$Res> {
  factory _$AttendanceUpdateCopyWith(_AttendanceUpdate value, $Res Function(_AttendanceUpdate) _then) = __$AttendanceUpdateCopyWithImpl;
@override @useResult
$Res call({
 int memberId, AttendanceUpdateStatus status
});




}
/// @nodoc
class __$AttendanceUpdateCopyWithImpl<$Res>
    implements _$AttendanceUpdateCopyWith<$Res> {
  __$AttendanceUpdateCopyWithImpl(this._self, this._then);

  final _AttendanceUpdate _self;
  final $Res Function(_AttendanceUpdate) _then;

/// Create a copy of AttendanceUpdate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberId = null,Object? status = null,}) {
  return _then(_AttendanceUpdate(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AttendanceUpdateStatus,
  ));
}


}

// dart format on
