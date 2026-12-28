// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'schedule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Schedule {

 int get id; String get title; String get description; DateTime get startAt; DateTime? get endAt; String get location;/// 준비물. 없으면 빈 문자열입니다. 상세 조회(2-3)에만 있고 목록에서는 빈 문자열입니다.
 String get preparation;/// 참석 응답 마감. 정하지 않았으면 null 이고, 그때는 시작 일시까지 응답할 수 있습니다. 상세 조회(2-3)에만 있습니다.
 DateTime? get responseDeadlineAt; ScheduleStatus get status;
/// Create a copy of Schedule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleCopyWith<Schedule> get copyWith => _$ScheduleCopyWithImpl<Schedule>(this as Schedule, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Schedule&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt)&&(identical(other.location, location) || other.location == location)&&(identical(other.preparation, preparation) || other.preparation == preparation)&&(identical(other.responseDeadlineAt, responseDeadlineAt) || other.responseDeadlineAt == responseDeadlineAt)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,description,startAt,endAt,location,preparation,responseDeadlineAt,status);

@override
String toString() {
  return 'Schedule(id: $id, title: $title, description: $description, startAt: $startAt, endAt: $endAt, location: $location, preparation: $preparation, responseDeadlineAt: $responseDeadlineAt, status: $status)';
}


}

/// @nodoc
abstract mixin class $ScheduleCopyWith<$Res>  {
  factory $ScheduleCopyWith(Schedule value, $Res Function(Schedule) _then) = _$ScheduleCopyWithImpl;
@useResult
$Res call({
 int id, String title, String description, DateTime startAt, DateTime? endAt, String location, String preparation, DateTime? responseDeadlineAt, ScheduleStatus status
});




}
/// @nodoc
class _$ScheduleCopyWithImpl<$Res>
    implements $ScheduleCopyWith<$Res> {
  _$ScheduleCopyWithImpl(this._self, this._then);

  final Schedule _self;
  final $Res Function(Schedule) _then;

/// Create a copy of Schedule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = null,Object? startAt = null,Object? endAt = freezed,Object? location = null,Object? preparation = null,Object? responseDeadlineAt = freezed,Object? status = null,}) {
  return _then(Schedule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime?,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,preparation: null == preparation ? _self.preparation : preparation // ignore: cast_nullable_to_non_nullable
as String,responseDeadlineAt: freezed == responseDeadlineAt ? _self.responseDeadlineAt : responseDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ScheduleStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [Schedule].
extension SchedulePatterns on Schedule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Schedule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Schedule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Schedule value)  $default,){
final _that = this;
switch (_that) {
case _Schedule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Schedule value)?  $default,){
final _that = this;
switch (_that) {
case _Schedule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String title,  String description,  DateTime startAt,  DateTime? endAt,  String location,  String preparation,  DateTime? responseDeadlineAt,  ScheduleStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Schedule() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.startAt,_that.endAt,_that.location,_that.preparation,_that.responseDeadlineAt,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String title,  String description,  DateTime startAt,  DateTime? endAt,  String location,  String preparation,  DateTime? responseDeadlineAt,  ScheduleStatus status)  $default,) {final _that = this;
switch (_that) {
case _Schedule():
return $default(_that.id,_that.title,_that.description,_that.startAt,_that.endAt,_that.location,_that.preparation,_that.responseDeadlineAt,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String title,  String description,  DateTime startAt,  DateTime? endAt,  String location,  String preparation,  DateTime? responseDeadlineAt,  ScheduleStatus status)?  $default,) {final _that = this;
switch (_that) {
case _Schedule() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.startAt,_that.endAt,_that.location,_that.preparation,_that.responseDeadlineAt,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _Schedule implements Schedule {
  const _Schedule({required this.id, required this.title, this.description = '', required this.startAt, this.endAt, this.location = '', this.preparation = '', this.responseDeadlineAt, this.status = ScheduleStatus.scheduled});
  

@override final  int id;
@override final  String title;
@override@JsonKey() final  String description;
@override final  DateTime startAt;
@override final  DateTime? endAt;
@override@JsonKey() final  String location;
/// 준비물. 없으면 빈 문자열입니다. 상세 조회(2-3)에만 있고 목록에서는 빈 문자열입니다.
@override@JsonKey() final  String preparation;
/// 참석 응답 마감. 정하지 않았으면 null 이고, 그때는 시작 일시까지 응답할 수 있습니다. 상세 조회(2-3)에만 있습니다.
@override final  DateTime? responseDeadlineAt;
@override@JsonKey() final  ScheduleStatus status;

/// Create a copy of Schedule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleCopyWith<_Schedule> get copyWith => __$ScheduleCopyWithImpl<_Schedule>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Schedule&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt)&&(identical(other.location, location) || other.location == location)&&(identical(other.preparation, preparation) || other.preparation == preparation)&&(identical(other.responseDeadlineAt, responseDeadlineAt) || other.responseDeadlineAt == responseDeadlineAt)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,description,startAt,endAt,location,preparation,responseDeadlineAt,status);

@override
String toString() {
  return 'Schedule(id: $id, title: $title, description: $description, startAt: $startAt, endAt: $endAt, location: $location, preparation: $preparation, responseDeadlineAt: $responseDeadlineAt, status: $status)';
}


}

/// @nodoc
abstract mixin class _$ScheduleCopyWith<$Res> implements $ScheduleCopyWith<$Res> {
  factory _$ScheduleCopyWith(_Schedule value, $Res Function(_Schedule) _then) = __$ScheduleCopyWithImpl;
@override @useResult
$Res call({
 int id, String title, String description, DateTime startAt, DateTime? endAt, String location, String preparation, DateTime? responseDeadlineAt, ScheduleStatus status
});




}
/// @nodoc
class __$ScheduleCopyWithImpl<$Res>
    implements _$ScheduleCopyWith<$Res> {
  __$ScheduleCopyWithImpl(this._self, this._then);

  final _Schedule _self;
  final $Res Function(_Schedule) _then;

/// Create a copy of Schedule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = null,Object? startAt = null,Object? endAt = freezed,Object? location = null,Object? preparation = null,Object? responseDeadlineAt = freezed,Object? status = null,}) {
  return _then(_Schedule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime?,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,preparation: null == preparation ? _self.preparation : preparation // ignore: cast_nullable_to_non_nullable
as String,responseDeadlineAt: freezed == responseDeadlineAt ? _self.responseDeadlineAt : responseDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ScheduleStatus,
  ));
}


}

// dart format on
