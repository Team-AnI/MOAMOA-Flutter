// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_schedule_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateScheduleRequest {

@JsonKey(includeToJson: false) int get meetingId; String get title;@JsonKey(includeIfNull: false) String? get description;@JsonKey(toJson: utcIsoString) DateTime get startAt;@JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull) DateTime? get endAt;@JsonKey(includeIfNull: false) String? get location;@JsonKey(includeIfNull: false) String? get preparation;@JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull) DateTime? get responseDeadlineAt;
/// Create a copy of CreateScheduleRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateScheduleRequestCopyWith<CreateScheduleRequest> get copyWith => _$CreateScheduleRequestCopyWithImpl<CreateScheduleRequest>(this as CreateScheduleRequest, _$identity);

  /// Serializes this CreateScheduleRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateScheduleRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt)&&(identical(other.location, location) || other.location == location)&&(identical(other.preparation, preparation) || other.preparation == preparation)&&(identical(other.responseDeadlineAt, responseDeadlineAt) || other.responseDeadlineAt == responseDeadlineAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,meetingId,title,description,startAt,endAt,location,preparation,responseDeadlineAt);

@override
String toString() {
  return 'CreateScheduleRequest(meetingId: $meetingId, title: $title, description: $description, startAt: $startAt, endAt: $endAt, location: $location, preparation: $preparation, responseDeadlineAt: $responseDeadlineAt)';
}


}

/// @nodoc
abstract mixin class $CreateScheduleRequestCopyWith<$Res>  {
  factory $CreateScheduleRequestCopyWith(CreateScheduleRequest value, $Res Function(CreateScheduleRequest) _then) = _$CreateScheduleRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeToJson: false) int meetingId, String title,@JsonKey(includeIfNull: false) String? description,@JsonKey(toJson: utcIsoString) DateTime startAt,@JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull) DateTime? endAt,@JsonKey(includeIfNull: false) String? location,@JsonKey(includeIfNull: false) String? preparation,@JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull) DateTime? responseDeadlineAt
});




}
/// @nodoc
class _$CreateScheduleRequestCopyWithImpl<$Res>
    implements $CreateScheduleRequestCopyWith<$Res> {
  _$CreateScheduleRequestCopyWithImpl(this._self, this._then);

  final CreateScheduleRequest _self;
  final $Res Function(CreateScheduleRequest) _then;

/// Create a copy of CreateScheduleRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meetingId = null,Object? title = null,Object? description = freezed,Object? startAt = null,Object? endAt = freezed,Object? location = freezed,Object? preparation = freezed,Object? responseDeadlineAt = freezed,}) {
  return _then(CreateScheduleRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,preparation: freezed == preparation ? _self.preparation : preparation // ignore: cast_nullable_to_non_nullable
as String?,responseDeadlineAt: freezed == responseDeadlineAt ? _self.responseDeadlineAt : responseDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateScheduleRequest].
extension CreateScheduleRequestPatterns on CreateScheduleRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateScheduleRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateScheduleRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateScheduleRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateScheduleRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateScheduleRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateScheduleRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeToJson: false)  int meetingId,  String title, @JsonKey(includeIfNull: false)  String? description, @JsonKey(toJson: utcIsoString)  DateTime startAt, @JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull)  DateTime? endAt, @JsonKey(includeIfNull: false)  String? location, @JsonKey(includeIfNull: false)  String? preparation, @JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull)  DateTime? responseDeadlineAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateScheduleRequest() when $default != null:
return $default(_that.meetingId,_that.title,_that.description,_that.startAt,_that.endAt,_that.location,_that.preparation,_that.responseDeadlineAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeToJson: false)  int meetingId,  String title, @JsonKey(includeIfNull: false)  String? description, @JsonKey(toJson: utcIsoString)  DateTime startAt, @JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull)  DateTime? endAt, @JsonKey(includeIfNull: false)  String? location, @JsonKey(includeIfNull: false)  String? preparation, @JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull)  DateTime? responseDeadlineAt)  $default,) {final _that = this;
switch (_that) {
case _CreateScheduleRequest():
return $default(_that.meetingId,_that.title,_that.description,_that.startAt,_that.endAt,_that.location,_that.preparation,_that.responseDeadlineAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeToJson: false)  int meetingId,  String title, @JsonKey(includeIfNull: false)  String? description, @JsonKey(toJson: utcIsoString)  DateTime startAt, @JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull)  DateTime? endAt, @JsonKey(includeIfNull: false)  String? location, @JsonKey(includeIfNull: false)  String? preparation, @JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull)  DateTime? responseDeadlineAt)?  $default,) {final _that = this;
switch (_that) {
case _CreateScheduleRequest() when $default != null:
return $default(_that.meetingId,_that.title,_that.description,_that.startAt,_that.endAt,_that.location,_that.preparation,_that.responseDeadlineAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateScheduleRequest implements CreateScheduleRequest {
  const _CreateScheduleRequest({@JsonKey(includeToJson: false) required this.meetingId, required this.title, @JsonKey(includeIfNull: false) this.description, @JsonKey(toJson: utcIsoString) required this.startAt, @JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull) this.endAt, @JsonKey(includeIfNull: false) this.location, @JsonKey(includeIfNull: false) this.preparation, @JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull) this.responseDeadlineAt});
  factory _CreateScheduleRequest.fromJson(Map<String, dynamic> json) => _$CreateScheduleRequestFromJson(json);

@override@JsonKey(includeToJson: false) final  int meetingId;
@override final  String title;
@override@JsonKey(includeIfNull: false) final  String? description;
@override@JsonKey(toJson: utcIsoString) final  DateTime startAt;
@override@JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull) final  DateTime? endAt;
@override@JsonKey(includeIfNull: false) final  String? location;
@override@JsonKey(includeIfNull: false) final  String? preparation;
@override@JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull) final  DateTime? responseDeadlineAt;

/// Create a copy of CreateScheduleRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateScheduleRequestCopyWith<_CreateScheduleRequest> get copyWith => __$CreateScheduleRequestCopyWithImpl<_CreateScheduleRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateScheduleRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateScheduleRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt)&&(identical(other.location, location) || other.location == location)&&(identical(other.preparation, preparation) || other.preparation == preparation)&&(identical(other.responseDeadlineAt, responseDeadlineAt) || other.responseDeadlineAt == responseDeadlineAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,meetingId,title,description,startAt,endAt,location,preparation,responseDeadlineAt);

@override
String toString() {
  return 'CreateScheduleRequest(meetingId: $meetingId, title: $title, description: $description, startAt: $startAt, endAt: $endAt, location: $location, preparation: $preparation, responseDeadlineAt: $responseDeadlineAt)';
}


}

/// @nodoc
abstract mixin class _$CreateScheduleRequestCopyWith<$Res> implements $CreateScheduleRequestCopyWith<$Res> {
  factory _$CreateScheduleRequestCopyWith(_CreateScheduleRequest value, $Res Function(_CreateScheduleRequest) _then) = __$CreateScheduleRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeToJson: false) int meetingId, String title,@JsonKey(includeIfNull: false) String? description,@JsonKey(toJson: utcIsoString) DateTime startAt,@JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull) DateTime? endAt,@JsonKey(includeIfNull: false) String? location,@JsonKey(includeIfNull: false) String? preparation,@JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull) DateTime? responseDeadlineAt
});




}
/// @nodoc
class __$CreateScheduleRequestCopyWithImpl<$Res>
    implements _$CreateScheduleRequestCopyWith<$Res> {
  __$CreateScheduleRequestCopyWithImpl(this._self, this._then);

  final _CreateScheduleRequest _self;
  final $Res Function(_CreateScheduleRequest) _then;

/// Create a copy of CreateScheduleRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meetingId = null,Object? title = null,Object? description = freezed,Object? startAt = null,Object? endAt = freezed,Object? location = freezed,Object? preparation = freezed,Object? responseDeadlineAt = freezed,}) {
  return _then(_CreateScheduleRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,preparation: freezed == preparation ? _self.preparation : preparation // ignore: cast_nullable_to_non_nullable
as String?,responseDeadlineAt: freezed == responseDeadlineAt ? _self.responseDeadlineAt : responseDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
