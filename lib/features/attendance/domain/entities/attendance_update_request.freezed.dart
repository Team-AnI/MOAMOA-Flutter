// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attendance_update_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AttendanceUpdateRequest {

 int get meetingId; int get scheduleId; Map<int, AttendanceStatus> get statuses;
/// Create a copy of AttendanceUpdateRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendanceUpdateRequestCopyWith<AttendanceUpdateRequest> get copyWith => _$AttendanceUpdateRequestCopyWithImpl<AttendanceUpdateRequest>(this as AttendanceUpdateRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceUpdateRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&const DeepCollectionEquality().equals(other.statuses, statuses));
}


@override
int get hashCode => Object.hash(runtimeType,meetingId,scheduleId,const DeepCollectionEquality().hash(statuses));

@override
String toString() {
  return 'AttendanceUpdateRequest(meetingId: $meetingId, scheduleId: $scheduleId, statuses: $statuses)';
}


}

/// @nodoc
abstract mixin class $AttendanceUpdateRequestCopyWith<$Res>  {
  factory $AttendanceUpdateRequestCopyWith(AttendanceUpdateRequest value, $Res Function(AttendanceUpdateRequest) _then) = _$AttendanceUpdateRequestCopyWithImpl;
@useResult
$Res call({
 int meetingId, int scheduleId, Map<int, AttendanceStatus> statuses
});




}
/// @nodoc
class _$AttendanceUpdateRequestCopyWithImpl<$Res>
    implements $AttendanceUpdateRequestCopyWith<$Res> {
  _$AttendanceUpdateRequestCopyWithImpl(this._self, this._then);

  final AttendanceUpdateRequest _self;
  final $Res Function(AttendanceUpdateRequest) _then;

/// Create a copy of AttendanceUpdateRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meetingId = null,Object? scheduleId = null,Object? statuses = null,}) {
  return _then(AttendanceUpdateRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,scheduleId: null == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int,statuses: null == statuses ? _self.statuses : statuses // ignore: cast_nullable_to_non_nullable
as Map<int, AttendanceStatus>,
  ));
}

}


/// Adds pattern-matching-related methods to [AttendanceUpdateRequest].
extension AttendanceUpdateRequestPatterns on AttendanceUpdateRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttendanceUpdateRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttendanceUpdateRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttendanceUpdateRequest value)  $default,){
final _that = this;
switch (_that) {
case _AttendanceUpdateRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttendanceUpdateRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AttendanceUpdateRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int meetingId,  int scheduleId,  Map<int, AttendanceStatus> statuses)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttendanceUpdateRequest() when $default != null:
return $default(_that.meetingId,_that.scheduleId,_that.statuses);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int meetingId,  int scheduleId,  Map<int, AttendanceStatus> statuses)  $default,) {final _that = this;
switch (_that) {
case _AttendanceUpdateRequest():
return $default(_that.meetingId,_that.scheduleId,_that.statuses);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int meetingId,  int scheduleId,  Map<int, AttendanceStatus> statuses)?  $default,) {final _that = this;
switch (_that) {
case _AttendanceUpdateRequest() when $default != null:
return $default(_that.meetingId,_that.scheduleId,_that.statuses);case _:
  return null;

}
}

}

/// @nodoc


class _AttendanceUpdateRequest implements AttendanceUpdateRequest {
   _AttendanceUpdateRequest({required this.meetingId, required this.scheduleId, required  Map<int, AttendanceStatus> statuses}): assert(statuses.isNotEmpty, '출석은 1명 이상 담아야 합니다.'),_statuses = statuses;
  

@override final  int meetingId;
@override final  int scheduleId;
 final  Map<int, AttendanceStatus> _statuses;
@override Map<int, AttendanceStatus> get statuses {
  if (_statuses is EqualUnmodifiableMapView) return _statuses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_statuses);
}


/// Create a copy of AttendanceUpdateRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendanceUpdateRequestCopyWith<_AttendanceUpdateRequest> get copyWith => __$AttendanceUpdateRequestCopyWithImpl<_AttendanceUpdateRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendanceUpdateRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&const DeepCollectionEquality().equals(other._statuses, _statuses));
}


@override
int get hashCode => Object.hash(runtimeType,meetingId,scheduleId,const DeepCollectionEquality().hash(_statuses));

@override
String toString() {
  return 'AttendanceUpdateRequest(meetingId: $meetingId, scheduleId: $scheduleId, statuses: $statuses)';
}


}

/// @nodoc
abstract mixin class _$AttendanceUpdateRequestCopyWith<$Res> implements $AttendanceUpdateRequestCopyWith<$Res> {
  factory _$AttendanceUpdateRequestCopyWith(_AttendanceUpdateRequest value, $Res Function(_AttendanceUpdateRequest) _then) = __$AttendanceUpdateRequestCopyWithImpl;
@override @useResult
$Res call({
 int meetingId, int scheduleId, Map<int, AttendanceStatus> statuses
});




}
/// @nodoc
class __$AttendanceUpdateRequestCopyWithImpl<$Res>
    implements _$AttendanceUpdateRequestCopyWith<$Res> {
  __$AttendanceUpdateRequestCopyWithImpl(this._self, this._then);

  final _AttendanceUpdateRequest _self;
  final $Res Function(_AttendanceUpdateRequest) _then;

/// Create a copy of AttendanceUpdateRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meetingId = null,Object? scheduleId = null,Object? statuses = null,}) {
  return _then(_AttendanceUpdateRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,scheduleId: null == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int,statuses: null == statuses ? _self._statuses : statuses // ignore: cast_nullable_to_non_nullable
as Map<int, AttendanceStatus>,
  ));
}


}

// dart format on
