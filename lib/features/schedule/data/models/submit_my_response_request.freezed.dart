// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'submit_my_response_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SubmitMyResponseRequest {

@JsonKey(includeToJson: false) int get meetingId;@JsonKey(includeToJson: false) int get scheduleId; ScheduleResponseStatus get status;
/// Create a copy of SubmitMyResponseRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubmitMyResponseRequestCopyWith<SubmitMyResponseRequest> get copyWith => _$SubmitMyResponseRequestCopyWithImpl<SubmitMyResponseRequest>(this as SubmitMyResponseRequest, _$identity);

  /// Serializes this SubmitMyResponseRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmitMyResponseRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,meetingId,scheduleId,status);

@override
String toString() {
  return 'SubmitMyResponseRequest(meetingId: $meetingId, scheduleId: $scheduleId, status: $status)';
}


}

/// @nodoc
abstract mixin class $SubmitMyResponseRequestCopyWith<$Res>  {
  factory $SubmitMyResponseRequestCopyWith(SubmitMyResponseRequest value, $Res Function(SubmitMyResponseRequest) _then) = _$SubmitMyResponseRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeToJson: false) int meetingId,@JsonKey(includeToJson: false) int scheduleId, ScheduleResponseStatus status
});




}
/// @nodoc
class _$SubmitMyResponseRequestCopyWithImpl<$Res>
    implements $SubmitMyResponseRequestCopyWith<$Res> {
  _$SubmitMyResponseRequestCopyWithImpl(this._self, this._then);

  final SubmitMyResponseRequest _self;
  final $Res Function(SubmitMyResponseRequest) _then;

/// Create a copy of SubmitMyResponseRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meetingId = null,Object? scheduleId = null,Object? status = null,}) {
  return _then(SubmitMyResponseRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,scheduleId: null == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ScheduleResponseStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [SubmitMyResponseRequest].
extension SubmitMyResponseRequestPatterns on SubmitMyResponseRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubmitMyResponseRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubmitMyResponseRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubmitMyResponseRequest value)  $default,){
final _that = this;
switch (_that) {
case _SubmitMyResponseRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubmitMyResponseRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SubmitMyResponseRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int scheduleId,  ScheduleResponseStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubmitMyResponseRequest() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int scheduleId,  ScheduleResponseStatus status)  $default,) {final _that = this;
switch (_that) {
case _SubmitMyResponseRequest():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int scheduleId,  ScheduleResponseStatus status)?  $default,) {final _that = this;
switch (_that) {
case _SubmitMyResponseRequest() when $default != null:
return $default(_that.meetingId,_that.scheduleId,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubmitMyResponseRequest implements SubmitMyResponseRequest {
  const _SubmitMyResponseRequest({@JsonKey(includeToJson: false) required this.meetingId, @JsonKey(includeToJson: false) required this.scheduleId, required this.status});
  factory _SubmitMyResponseRequest.fromJson(Map<String, dynamic> json) => _$SubmitMyResponseRequestFromJson(json);

@override@JsonKey(includeToJson: false) final  int meetingId;
@override@JsonKey(includeToJson: false) final  int scheduleId;
@override final  ScheduleResponseStatus status;

/// Create a copy of SubmitMyResponseRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmitMyResponseRequestCopyWith<_SubmitMyResponseRequest> get copyWith => __$SubmitMyResponseRequestCopyWithImpl<_SubmitMyResponseRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubmitMyResponseRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubmitMyResponseRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,meetingId,scheduleId,status);

@override
String toString() {
  return 'SubmitMyResponseRequest(meetingId: $meetingId, scheduleId: $scheduleId, status: $status)';
}


}

/// @nodoc
abstract mixin class _$SubmitMyResponseRequestCopyWith<$Res> implements $SubmitMyResponseRequestCopyWith<$Res> {
  factory _$SubmitMyResponseRequestCopyWith(_SubmitMyResponseRequest value, $Res Function(_SubmitMyResponseRequest) _then) = __$SubmitMyResponseRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeToJson: false) int meetingId,@JsonKey(includeToJson: false) int scheduleId, ScheduleResponseStatus status
});




}
/// @nodoc
class __$SubmitMyResponseRequestCopyWithImpl<$Res>
    implements _$SubmitMyResponseRequestCopyWith<$Res> {
  __$SubmitMyResponseRequestCopyWithImpl(this._self, this._then);

  final _SubmitMyResponseRequest _self;
  final $Res Function(_SubmitMyResponseRequest) _then;

/// Create a copy of SubmitMyResponseRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meetingId = null,Object? scheduleId = null,Object? status = null,}) {
  return _then(_SubmitMyResponseRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,scheduleId: null == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ScheduleResponseStatus,
  ));
}


}

// dart format on
