// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fetch_schedules_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FetchSchedulesRequest {

 int get meetingId; String get from; String get to;
/// Create a copy of FetchSchedulesRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FetchSchedulesRequestCopyWith<FetchSchedulesRequest> get copyWith => _$FetchSchedulesRequestCopyWithImpl<FetchSchedulesRequest>(this as FetchSchedulesRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FetchSchedulesRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to));
}


@override
int get hashCode => Object.hash(runtimeType,meetingId,from,to);

@override
String toString() {
  return 'FetchSchedulesRequest(meetingId: $meetingId, from: $from, to: $to)';
}


}

/// @nodoc
abstract mixin class $FetchSchedulesRequestCopyWith<$Res>  {
  factory $FetchSchedulesRequestCopyWith(FetchSchedulesRequest value, $Res Function(FetchSchedulesRequest) _then) = _$FetchSchedulesRequestCopyWithImpl;
@useResult
$Res call({
 int meetingId, String from, String to
});




}
/// @nodoc
class _$FetchSchedulesRequestCopyWithImpl<$Res>
    implements $FetchSchedulesRequestCopyWith<$Res> {
  _$FetchSchedulesRequestCopyWithImpl(this._self, this._then);

  final FetchSchedulesRequest _self;
  final $Res Function(FetchSchedulesRequest) _then;

/// Create a copy of FetchSchedulesRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meetingId = null,Object? from = null,Object? to = null,}) {
  return _then(FetchSchedulesRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FetchSchedulesRequest].
extension FetchSchedulesRequestPatterns on FetchSchedulesRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FetchSchedulesRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FetchSchedulesRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FetchSchedulesRequest value)  $default,){
final _that = this;
switch (_that) {
case _FetchSchedulesRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FetchSchedulesRequest value)?  $default,){
final _that = this;
switch (_that) {
case _FetchSchedulesRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int meetingId,  String from,  String to)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FetchSchedulesRequest() when $default != null:
return $default(_that.meetingId,_that.from,_that.to);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int meetingId,  String from,  String to)  $default,) {final _that = this;
switch (_that) {
case _FetchSchedulesRequest():
return $default(_that.meetingId,_that.from,_that.to);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int meetingId,  String from,  String to)?  $default,) {final _that = this;
switch (_that) {
case _FetchSchedulesRequest() when $default != null:
return $default(_that.meetingId,_that.from,_that.to);case _:
  return null;

}
}

}

/// @nodoc


class _FetchSchedulesRequest extends FetchSchedulesRequest {
  const _FetchSchedulesRequest({required this.meetingId, required this.from, required this.to}): super._();
  

@override final  int meetingId;
@override final  String from;
@override final  String to;

/// Create a copy of FetchSchedulesRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FetchSchedulesRequestCopyWith<_FetchSchedulesRequest> get copyWith => __$FetchSchedulesRequestCopyWithImpl<_FetchSchedulesRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FetchSchedulesRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to));
}


@override
int get hashCode => Object.hash(runtimeType,meetingId,from,to);

@override
String toString() {
  return 'FetchSchedulesRequest(meetingId: $meetingId, from: $from, to: $to)';
}


}

/// @nodoc
abstract mixin class _$FetchSchedulesRequestCopyWith<$Res> implements $FetchSchedulesRequestCopyWith<$Res> {
  factory _$FetchSchedulesRequestCopyWith(_FetchSchedulesRequest value, $Res Function(_FetchSchedulesRequest) _then) = __$FetchSchedulesRequestCopyWithImpl;
@override @useResult
$Res call({
 int meetingId, String from, String to
});




}
/// @nodoc
class __$FetchSchedulesRequestCopyWithImpl<$Res>
    implements _$FetchSchedulesRequestCopyWith<$Res> {
  __$FetchSchedulesRequestCopyWithImpl(this._self, this._then);

  final _FetchSchedulesRequest _self;
  final $Res Function(_FetchSchedulesRequest) _then;

/// Create a copy of FetchSchedulesRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meetingId = null,Object? from = null,Object? to = null,}) {
  return _then(_FetchSchedulesRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
