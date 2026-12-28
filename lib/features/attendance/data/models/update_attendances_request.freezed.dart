// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_attendances_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateAttendancesRequest {

@JsonKey(includeToJson: false) int get meetingId;@JsonKey(includeToJson: false) int get scheduleId;@JsonKey(toJson: _attendancesToJson) List<AttendanceUpdate> get attendances;
/// Create a copy of UpdateAttendancesRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateAttendancesRequestCopyWith<UpdateAttendancesRequest> get copyWith => _$UpdateAttendancesRequestCopyWithImpl<UpdateAttendancesRequest>(this as UpdateAttendancesRequest, _$identity);

  /// Serializes this UpdateAttendancesRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateAttendancesRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&const DeepCollectionEquality().equals(other.attendances, attendances));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,meetingId,scheduleId,const DeepCollectionEquality().hash(attendances));

@override
String toString() {
  return 'UpdateAttendancesRequest(meetingId: $meetingId, scheduleId: $scheduleId, attendances: $attendances)';
}


}

/// @nodoc
abstract mixin class $UpdateAttendancesRequestCopyWith<$Res>  {
  factory $UpdateAttendancesRequestCopyWith(UpdateAttendancesRequest value, $Res Function(UpdateAttendancesRequest) _then) = _$UpdateAttendancesRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeToJson: false) int meetingId,@JsonKey(includeToJson: false) int scheduleId,@JsonKey(toJson: _attendancesToJson) List<AttendanceUpdate> attendances
});




}
/// @nodoc
class _$UpdateAttendancesRequestCopyWithImpl<$Res>
    implements $UpdateAttendancesRequestCopyWith<$Res> {
  _$UpdateAttendancesRequestCopyWithImpl(this._self, this._then);

  final UpdateAttendancesRequest _self;
  final $Res Function(UpdateAttendancesRequest) _then;

/// Create a copy of UpdateAttendancesRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meetingId = null,Object? scheduleId = null,Object? attendances = null,}) {
  return _then(UpdateAttendancesRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,scheduleId: null == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int,attendances: null == attendances ? _self.attendances : attendances // ignore: cast_nullable_to_non_nullable
as List<AttendanceUpdate>,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateAttendancesRequest].
extension UpdateAttendancesRequestPatterns on UpdateAttendancesRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateAttendancesRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateAttendancesRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateAttendancesRequest value)  $default,){
final _that = this;
switch (_that) {
case _UpdateAttendancesRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateAttendancesRequest value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateAttendancesRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int scheduleId, @JsonKey(toJson: _attendancesToJson)  List<AttendanceUpdate> attendances)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateAttendancesRequest() when $default != null:
return $default(_that.meetingId,_that.scheduleId,_that.attendances);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int scheduleId, @JsonKey(toJson: _attendancesToJson)  List<AttendanceUpdate> attendances)  $default,) {final _that = this;
switch (_that) {
case _UpdateAttendancesRequest():
return $default(_that.meetingId,_that.scheduleId,_that.attendances);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int scheduleId, @JsonKey(toJson: _attendancesToJson)  List<AttendanceUpdate> attendances)?  $default,) {final _that = this;
switch (_that) {
case _UpdateAttendancesRequest() when $default != null:
return $default(_that.meetingId,_that.scheduleId,_that.attendances);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateAttendancesRequest implements UpdateAttendancesRequest {
   _UpdateAttendancesRequest({@JsonKey(includeToJson: false) required this.meetingId, @JsonKey(includeToJson: false) required this.scheduleId, @JsonKey(toJson: _attendancesToJson) required  List<AttendanceUpdate> attendances}): assert(attendances.isNotEmpty, '출석은 1명 이상 담아야 합니다.'),assert(attendances.map((a) => a.memberId).toSet().length == attendances.length, '같은 구성원을 두 번 담을 수 없습니다.'),_attendances = attendances;
  factory _UpdateAttendancesRequest.fromJson(Map<String, dynamic> json) => _$UpdateAttendancesRequestFromJson(json);

@override@JsonKey(includeToJson: false) final  int meetingId;
@override@JsonKey(includeToJson: false) final  int scheduleId;
 final  List<AttendanceUpdate> _attendances;
@override@JsonKey(toJson: _attendancesToJson) List<AttendanceUpdate> get attendances {
  if (_attendances is EqualUnmodifiableListView) return _attendances;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attendances);
}


/// Create a copy of UpdateAttendancesRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateAttendancesRequestCopyWith<_UpdateAttendancesRequest> get copyWith => __$UpdateAttendancesRequestCopyWithImpl<_UpdateAttendancesRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateAttendancesRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateAttendancesRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&const DeepCollectionEquality().equals(other._attendances, _attendances));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,meetingId,scheduleId,const DeepCollectionEquality().hash(_attendances));

@override
String toString() {
  return 'UpdateAttendancesRequest(meetingId: $meetingId, scheduleId: $scheduleId, attendances: $attendances)';
}


}

/// @nodoc
abstract mixin class _$UpdateAttendancesRequestCopyWith<$Res> implements $UpdateAttendancesRequestCopyWith<$Res> {
  factory _$UpdateAttendancesRequestCopyWith(_UpdateAttendancesRequest value, $Res Function(_UpdateAttendancesRequest) _then) = __$UpdateAttendancesRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeToJson: false) int meetingId,@JsonKey(includeToJson: false) int scheduleId,@JsonKey(toJson: _attendancesToJson) List<AttendanceUpdate> attendances
});




}
/// @nodoc
class __$UpdateAttendancesRequestCopyWithImpl<$Res>
    implements _$UpdateAttendancesRequestCopyWith<$Res> {
  __$UpdateAttendancesRequestCopyWithImpl(this._self, this._then);

  final _UpdateAttendancesRequest _self;
  final $Res Function(_UpdateAttendancesRequest) _then;

/// Create a copy of UpdateAttendancesRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meetingId = null,Object? scheduleId = null,Object? attendances = null,}) {
  return _then(_UpdateAttendancesRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,scheduleId: null == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int,attendances: null == attendances ? _self._attendances : attendances // ignore: cast_nullable_to_non_nullable
as List<AttendanceUpdate>,
  ));
}


}

// dart format on
