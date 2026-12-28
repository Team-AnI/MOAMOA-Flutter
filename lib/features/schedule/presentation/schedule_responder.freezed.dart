// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'schedule_responder.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScheduleResponder {

 String? get userName; ProfileColor get profileColor;
/// Create a copy of ScheduleResponder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleResponderCopyWith<ScheduleResponder> get copyWith => _$ScheduleResponderCopyWithImpl<ScheduleResponder>(this as ScheduleResponder, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleResponder&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.profileColor, profileColor) || other.profileColor == profileColor));
}


@override
int get hashCode => Object.hash(runtimeType,userName,profileColor);

@override
String toString() {
  return 'ScheduleResponder(userName: $userName, profileColor: $profileColor)';
}


}

/// @nodoc
abstract mixin class $ScheduleResponderCopyWith<$Res>  {
  factory $ScheduleResponderCopyWith(ScheduleResponder value, $Res Function(ScheduleResponder) _then) = _$ScheduleResponderCopyWithImpl;
@useResult
$Res call({
 String? userName, ProfileColor profileColor
});




}
/// @nodoc
class _$ScheduleResponderCopyWithImpl<$Res>
    implements $ScheduleResponderCopyWith<$Res> {
  _$ScheduleResponderCopyWithImpl(this._self, this._then);

  final ScheduleResponder _self;
  final $Res Function(ScheduleResponder) _then;

/// Create a copy of ScheduleResponder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userName = freezed,Object? profileColor = null,}) {
  return _then(ScheduleResponder(
userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,profileColor: null == profileColor ? _self.profileColor : profileColor // ignore: cast_nullable_to_non_nullable
as ProfileColor,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleResponder].
extension ScheduleResponderPatterns on ScheduleResponder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleResponder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleResponder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleResponder value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleResponder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleResponder value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleResponder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? userName,  ProfileColor profileColor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleResponder() when $default != null:
return $default(_that.userName,_that.profileColor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? userName,  ProfileColor profileColor)  $default,) {final _that = this;
switch (_that) {
case _ScheduleResponder():
return $default(_that.userName,_that.profileColor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? userName,  ProfileColor profileColor)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleResponder() when $default != null:
return $default(_that.userName,_that.profileColor);case _:
  return null;

}
}

}

/// @nodoc


class _ScheduleResponder implements ScheduleResponder {
  const _ScheduleResponder({required this.userName, required this.profileColor});
  

@override final  String? userName;
@override final  ProfileColor profileColor;

/// Create a copy of ScheduleResponder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleResponderCopyWith<_ScheduleResponder> get copyWith => __$ScheduleResponderCopyWithImpl<_ScheduleResponder>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleResponder&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.profileColor, profileColor) || other.profileColor == profileColor));
}


@override
int get hashCode => Object.hash(runtimeType,userName,profileColor);

@override
String toString() {
  return 'ScheduleResponder(userName: $userName, profileColor: $profileColor)';
}


}

/// @nodoc
abstract mixin class _$ScheduleResponderCopyWith<$Res> implements $ScheduleResponderCopyWith<$Res> {
  factory _$ScheduleResponderCopyWith(_ScheduleResponder value, $Res Function(_ScheduleResponder) _then) = __$ScheduleResponderCopyWithImpl;
@override @useResult
$Res call({
 String? userName, ProfileColor profileColor
});




}
/// @nodoc
class __$ScheduleResponderCopyWithImpl<$Res>
    implements _$ScheduleResponderCopyWith<$Res> {
  __$ScheduleResponderCopyWithImpl(this._self, this._then);

  final _ScheduleResponder _self;
  final $Res Function(_ScheduleResponder) _then;

/// Create a copy of ScheduleResponder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userName = freezed,Object? profileColor = null,}) {
  return _then(_ScheduleResponder(
userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,profileColor: null == profileColor ? _self.profileColor : profileColor // ignore: cast_nullable_to_non_nullable
as ProfileColor,
  ));
}


}

// dart format on
