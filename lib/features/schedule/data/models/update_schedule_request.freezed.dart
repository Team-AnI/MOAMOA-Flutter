// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_schedule_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UpdateScheduleRequest {

 int get meetingId; int get scheduleId; String? get title; String? get description; DateTime? get startAt; DateTime? get endAt; String? get location; bool get clearEndAt; String? get preparation; DateTime? get responseDeadlineAt; bool get clearResponseDeadlineAt;
/// Create a copy of UpdateScheduleRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateScheduleRequestCopyWith<UpdateScheduleRequest> get copyWith => _$UpdateScheduleRequestCopyWithImpl<UpdateScheduleRequest>(this as UpdateScheduleRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateScheduleRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt)&&(identical(other.location, location) || other.location == location)&&(identical(other.clearEndAt, clearEndAt) || other.clearEndAt == clearEndAt)&&(identical(other.preparation, preparation) || other.preparation == preparation)&&(identical(other.responseDeadlineAt, responseDeadlineAt) || other.responseDeadlineAt == responseDeadlineAt)&&(identical(other.clearResponseDeadlineAt, clearResponseDeadlineAt) || other.clearResponseDeadlineAt == clearResponseDeadlineAt));
}


@override
int get hashCode => Object.hash(runtimeType,meetingId,scheduleId,title,description,startAt,endAt,location,clearEndAt,preparation,responseDeadlineAt,clearResponseDeadlineAt);

@override
String toString() {
  return 'UpdateScheduleRequest(meetingId: $meetingId, scheduleId: $scheduleId, title: $title, description: $description, startAt: $startAt, endAt: $endAt, location: $location, clearEndAt: $clearEndAt, preparation: $preparation, responseDeadlineAt: $responseDeadlineAt, clearResponseDeadlineAt: $clearResponseDeadlineAt)';
}


}

/// @nodoc
abstract mixin class $UpdateScheduleRequestCopyWith<$Res>  {
  factory $UpdateScheduleRequestCopyWith(UpdateScheduleRequest value, $Res Function(UpdateScheduleRequest) _then) = _$UpdateScheduleRequestCopyWithImpl;
@useResult
$Res call({
 int meetingId, int scheduleId, String? title, String? description, DateTime? startAt, DateTime? endAt, String? location, bool clearEndAt, String? preparation, DateTime? responseDeadlineAt, bool clearResponseDeadlineAt
});




}
/// @nodoc
class _$UpdateScheduleRequestCopyWithImpl<$Res>
    implements $UpdateScheduleRequestCopyWith<$Res> {
  _$UpdateScheduleRequestCopyWithImpl(this._self, this._then);

  final UpdateScheduleRequest _self;
  final $Res Function(UpdateScheduleRequest) _then;

/// Create a copy of UpdateScheduleRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meetingId = null,Object? scheduleId = null,Object? title = freezed,Object? description = freezed,Object? startAt = freezed,Object? endAt = freezed,Object? location = freezed,Object? clearEndAt = null,Object? preparation = freezed,Object? responseDeadlineAt = freezed,Object? clearResponseDeadlineAt = null,}) {
  return _then(UpdateScheduleRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,scheduleId: null == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,startAt: freezed == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,clearEndAt: null == clearEndAt ? _self.clearEndAt : clearEndAt // ignore: cast_nullable_to_non_nullable
as bool,preparation: freezed == preparation ? _self.preparation : preparation // ignore: cast_nullable_to_non_nullable
as String?,responseDeadlineAt: freezed == responseDeadlineAt ? _self.responseDeadlineAt : responseDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,clearResponseDeadlineAt: null == clearResponseDeadlineAt ? _self.clearResponseDeadlineAt : clearResponseDeadlineAt // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateScheduleRequest].
extension UpdateScheduleRequestPatterns on UpdateScheduleRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateScheduleRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateScheduleRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateScheduleRequest value)  $default,){
final _that = this;
switch (_that) {
case _UpdateScheduleRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateScheduleRequest value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateScheduleRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int meetingId,  int scheduleId,  String? title,  String? description,  DateTime? startAt,  DateTime? endAt,  String? location,  bool clearEndAt,  String? preparation,  DateTime? responseDeadlineAt,  bool clearResponseDeadlineAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateScheduleRequest() when $default != null:
return $default(_that.meetingId,_that.scheduleId,_that.title,_that.description,_that.startAt,_that.endAt,_that.location,_that.clearEndAt,_that.preparation,_that.responseDeadlineAt,_that.clearResponseDeadlineAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int meetingId,  int scheduleId,  String? title,  String? description,  DateTime? startAt,  DateTime? endAt,  String? location,  bool clearEndAt,  String? preparation,  DateTime? responseDeadlineAt,  bool clearResponseDeadlineAt)  $default,) {final _that = this;
switch (_that) {
case _UpdateScheduleRequest():
return $default(_that.meetingId,_that.scheduleId,_that.title,_that.description,_that.startAt,_that.endAt,_that.location,_that.clearEndAt,_that.preparation,_that.responseDeadlineAt,_that.clearResponseDeadlineAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int meetingId,  int scheduleId,  String? title,  String? description,  DateTime? startAt,  DateTime? endAt,  String? location,  bool clearEndAt,  String? preparation,  DateTime? responseDeadlineAt,  bool clearResponseDeadlineAt)?  $default,) {final _that = this;
switch (_that) {
case _UpdateScheduleRequest() when $default != null:
return $default(_that.meetingId,_that.scheduleId,_that.title,_that.description,_that.startAt,_that.endAt,_that.location,_that.clearEndAt,_that.preparation,_that.responseDeadlineAt,_that.clearResponseDeadlineAt);case _:
  return null;

}
}

}

/// @nodoc


class _UpdateScheduleRequest implements UpdateScheduleRequest {
  const _UpdateScheduleRequest({required this.meetingId, required this.scheduleId, this.title, this.description, this.startAt, this.endAt, this.location, this.clearEndAt = false, this.preparation, this.responseDeadlineAt, this.clearResponseDeadlineAt = false}): assert(!clearEndAt || endAt == null, '종료 일시를 비울 때는 endAt 을 함께 넣지 않습니다.'),assert(!clearResponseDeadlineAt || responseDeadlineAt == null, '참석 응답 마감을 비울 때는 responseDeadlineAt 을 함께 넣지 않습니다.');
  

@override final  int meetingId;
@override final  int scheduleId;
@override final  String? title;
@override final  String? description;
@override final  DateTime? startAt;
@override final  DateTime? endAt;
@override final  String? location;
@override@JsonKey() final  bool clearEndAt;
@override final  String? preparation;
@override final  DateTime? responseDeadlineAt;
@override@JsonKey() final  bool clearResponseDeadlineAt;

/// Create a copy of UpdateScheduleRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateScheduleRequestCopyWith<_UpdateScheduleRequest> get copyWith => __$UpdateScheduleRequestCopyWithImpl<_UpdateScheduleRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateScheduleRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt)&&(identical(other.location, location) || other.location == location)&&(identical(other.clearEndAt, clearEndAt) || other.clearEndAt == clearEndAt)&&(identical(other.preparation, preparation) || other.preparation == preparation)&&(identical(other.responseDeadlineAt, responseDeadlineAt) || other.responseDeadlineAt == responseDeadlineAt)&&(identical(other.clearResponseDeadlineAt, clearResponseDeadlineAt) || other.clearResponseDeadlineAt == clearResponseDeadlineAt));
}


@override
int get hashCode => Object.hash(runtimeType,meetingId,scheduleId,title,description,startAt,endAt,location,clearEndAt,preparation,responseDeadlineAt,clearResponseDeadlineAt);

@override
String toString() {
  return 'UpdateScheduleRequest(meetingId: $meetingId, scheduleId: $scheduleId, title: $title, description: $description, startAt: $startAt, endAt: $endAt, location: $location, clearEndAt: $clearEndAt, preparation: $preparation, responseDeadlineAt: $responseDeadlineAt, clearResponseDeadlineAt: $clearResponseDeadlineAt)';
}


}

/// @nodoc
abstract mixin class _$UpdateScheduleRequestCopyWith<$Res> implements $UpdateScheduleRequestCopyWith<$Res> {
  factory _$UpdateScheduleRequestCopyWith(_UpdateScheduleRequest value, $Res Function(_UpdateScheduleRequest) _then) = __$UpdateScheduleRequestCopyWithImpl;
@override @useResult
$Res call({
 int meetingId, int scheduleId, String? title, String? description, DateTime? startAt, DateTime? endAt, String? location, bool clearEndAt, String? preparation, DateTime? responseDeadlineAt, bool clearResponseDeadlineAt
});




}
/// @nodoc
class __$UpdateScheduleRequestCopyWithImpl<$Res>
    implements _$UpdateScheduleRequestCopyWith<$Res> {
  __$UpdateScheduleRequestCopyWithImpl(this._self, this._then);

  final _UpdateScheduleRequest _self;
  final $Res Function(_UpdateScheduleRequest) _then;

/// Create a copy of UpdateScheduleRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meetingId = null,Object? scheduleId = null,Object? title = freezed,Object? description = freezed,Object? startAt = freezed,Object? endAt = freezed,Object? location = freezed,Object? clearEndAt = null,Object? preparation = freezed,Object? responseDeadlineAt = freezed,Object? clearResponseDeadlineAt = null,}) {
  return _then(_UpdateScheduleRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,scheduleId: null == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,startAt: freezed == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,clearEndAt: null == clearEndAt ? _self.clearEndAt : clearEndAt // ignore: cast_nullable_to_non_nullable
as bool,preparation: freezed == preparation ? _self.preparation : preparation // ignore: cast_nullable_to_non_nullable
as String?,responseDeadlineAt: freezed == responseDeadlineAt ? _self.responseDeadlineAt : responseDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,clearResponseDeadlineAt: null == clearResponseDeadlineAt ? _self.clearResponseDeadlineAt : clearResponseDeadlineAt // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
