// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'schedule_response_submit_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScheduleResponseSubmitState {

 ScheduleResponseSubmitStatus get status;/// [status] 가 failure 일 때 보여줄 문구입니다.
 String? get errorMessage;
/// Create a copy of ScheduleResponseSubmitState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleResponseSubmitStateCopyWith<ScheduleResponseSubmitState> get copyWith => _$ScheduleResponseSubmitStateCopyWithImpl<ScheduleResponseSubmitState>(this as ScheduleResponseSubmitState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleResponseSubmitState&&(identical(other.status, status) || other.status == status)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,errorMessage);

@override
String toString() {
  return 'ScheduleResponseSubmitState(status: $status, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $ScheduleResponseSubmitStateCopyWith<$Res>  {
  factory $ScheduleResponseSubmitStateCopyWith(ScheduleResponseSubmitState value, $Res Function(ScheduleResponseSubmitState) _then) = _$ScheduleResponseSubmitStateCopyWithImpl;
@useResult
$Res call({
 ScheduleResponseSubmitStatus status, String? errorMessage
});




}
/// @nodoc
class _$ScheduleResponseSubmitStateCopyWithImpl<$Res>
    implements $ScheduleResponseSubmitStateCopyWith<$Res> {
  _$ScheduleResponseSubmitStateCopyWithImpl(this._self, this._then);

  final ScheduleResponseSubmitState _self;
  final $Res Function(ScheduleResponseSubmitState) _then;

/// Create a copy of ScheduleResponseSubmitState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? errorMessage = freezed,}) {
  return _then(ScheduleResponseSubmitState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ScheduleResponseSubmitStatus,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleResponseSubmitState].
extension ScheduleResponseSubmitStatePatterns on ScheduleResponseSubmitState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleResponseSubmitState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleResponseSubmitState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleResponseSubmitState value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleResponseSubmitState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleResponseSubmitState value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleResponseSubmitState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScheduleResponseSubmitStatus status,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleResponseSubmitState() when $default != null:
return $default(_that.status,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScheduleResponseSubmitStatus status,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _ScheduleResponseSubmitState():
return $default(_that.status,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScheduleResponseSubmitStatus status,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleResponseSubmitState() when $default != null:
return $default(_that.status,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _ScheduleResponseSubmitState implements ScheduleResponseSubmitState {
  const _ScheduleResponseSubmitState({this.status = ScheduleResponseSubmitStatus.initial, this.errorMessage});
  

@override@JsonKey() final  ScheduleResponseSubmitStatus status;
/// [status] 가 failure 일 때 보여줄 문구입니다.
@override final  String? errorMessage;

/// Create a copy of ScheduleResponseSubmitState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleResponseSubmitStateCopyWith<_ScheduleResponseSubmitState> get copyWith => __$ScheduleResponseSubmitStateCopyWithImpl<_ScheduleResponseSubmitState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleResponseSubmitState&&(identical(other.status, status) || other.status == status)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,errorMessage);

@override
String toString() {
  return 'ScheduleResponseSubmitState(status: $status, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$ScheduleResponseSubmitStateCopyWith<$Res> implements $ScheduleResponseSubmitStateCopyWith<$Res> {
  factory _$ScheduleResponseSubmitStateCopyWith(_ScheduleResponseSubmitState value, $Res Function(_ScheduleResponseSubmitState) _then) = __$ScheduleResponseSubmitStateCopyWithImpl;
@override @useResult
$Res call({
 ScheduleResponseSubmitStatus status, String? errorMessage
});




}
/// @nodoc
class __$ScheduleResponseSubmitStateCopyWithImpl<$Res>
    implements _$ScheduleResponseSubmitStateCopyWith<$Res> {
  __$ScheduleResponseSubmitStateCopyWithImpl(this._self, this._then);

  final _ScheduleResponseSubmitState _self;
  final $Res Function(_ScheduleResponseSubmitState) _then;

/// Create a copy of ScheduleResponseSubmitState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? errorMessage = freezed,}) {
  return _then(_ScheduleResponseSubmitState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ScheduleResponseSubmitStatus,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
