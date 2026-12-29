// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'schedule_response_submit_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScheduleResponseSubmitRequest {

 int get meetingId; int get scheduleId; ScheduleResponseStatus get status;
/// Create a copy of ScheduleResponseSubmitRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleResponseSubmitRequestCopyWith<ScheduleResponseSubmitRequest> get copyWith => _$ScheduleResponseSubmitRequestCopyWithImpl<ScheduleResponseSubmitRequest>(this as ScheduleResponseSubmitRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleResponseSubmitRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,meetingId,scheduleId,status);

@override
String toString() {
  return 'ScheduleResponseSubmitRequest(meetingId: $meetingId, scheduleId: $scheduleId, status: $status)';
}


}

/// @nodoc
abstract mixin class $ScheduleResponseSubmitRequestCopyWith<$Res>  {
  factory $ScheduleResponseSubmitRequestCopyWith(ScheduleResponseSubmitRequest value, $Res Function(ScheduleResponseSubmitRequest) _then) = _$ScheduleResponseSubmitRequestCopyWithImpl;
@useResult
$Res call({
 int meetingId, int scheduleId, ScheduleResponseStatus status
});




}
/// @nodoc
class _$ScheduleResponseSubmitRequestCopyWithImpl<$Res>
    implements $ScheduleResponseSubmitRequestCopyWith<$Res> {
  _$ScheduleResponseSubmitRequestCopyWithImpl(this._self, this._then);

  final ScheduleResponseSubmitRequest _self;
  final $Res Function(ScheduleResponseSubmitRequest) _then;

/// Create a copy of ScheduleResponseSubmitRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meetingId = null,Object? scheduleId = null,Object? status = null,}) {
  return _then(ScheduleResponseSubmitRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,scheduleId: null == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ScheduleResponseStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleResponseSubmitRequest].
extension ScheduleResponseSubmitRequestPatterns on ScheduleResponseSubmitRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleResponseSubmitRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleResponseSubmitRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleResponseSubmitRequest value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleResponseSubmitRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleResponseSubmitRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleResponseSubmitRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int meetingId,  int scheduleId,  ScheduleResponseStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleResponseSubmitRequest() when $default != null:
return $default(_that.meetingId,_that.scheduleId,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int meetingId,  int scheduleId,  ScheduleResponseStatus status)  $default,) {final _that = this;
switch (_that) {
case _ScheduleResponseSubmitRequest():
return $default(_that.meetingId,_that.scheduleId,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int meetingId,  int scheduleId,  ScheduleResponseStatus status)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleResponseSubmitRequest() when $default != null:
return $default(_that.meetingId,_that.scheduleId,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _ScheduleResponseSubmitRequest implements ScheduleResponseSubmitRequest {
  const _ScheduleResponseSubmitRequest({required this.meetingId, required this.scheduleId, required this.status});
  

@override final  int meetingId;
@override final  int scheduleId;
@override final  ScheduleResponseStatus status;

/// Create a copy of ScheduleResponseSubmitRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleResponseSubmitRequestCopyWith<_ScheduleResponseSubmitRequest> get copyWith => __$ScheduleResponseSubmitRequestCopyWithImpl<_ScheduleResponseSubmitRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleResponseSubmitRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,meetingId,scheduleId,status);

@override
String toString() {
  return 'ScheduleResponseSubmitRequest(meetingId: $meetingId, scheduleId: $scheduleId, status: $status)';
}


}

/// @nodoc
abstract mixin class _$ScheduleResponseSubmitRequestCopyWith<$Res> implements $ScheduleResponseSubmitRequestCopyWith<$Res> {
  factory _$ScheduleResponseSubmitRequestCopyWith(_ScheduleResponseSubmitRequest value, $Res Function(_ScheduleResponseSubmitRequest) _then) = __$ScheduleResponseSubmitRequestCopyWithImpl;
@override @useResult
$Res call({
 int meetingId, int scheduleId, ScheduleResponseStatus status
});




}
/// @nodoc
class __$ScheduleResponseSubmitRequestCopyWithImpl<$Res>
    implements _$ScheduleResponseSubmitRequestCopyWith<$Res> {
  __$ScheduleResponseSubmitRequestCopyWithImpl(this._self, this._then);

  final _ScheduleResponseSubmitRequest _self;
  final $Res Function(_ScheduleResponseSubmitRequest) _then;

/// Create a copy of ScheduleResponseSubmitRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meetingId = null,Object? scheduleId = null,Object? status = null,}) {
  return _then(_ScheduleResponseSubmitRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,scheduleId: null == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ScheduleResponseStatus,
  ));
}


}

// dart format on
