// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'created_regular_due.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CreatedRegularDue {

 int get id; bool get currentPeriodBilled;
/// Create a copy of CreatedRegularDue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreatedRegularDueCopyWith<CreatedRegularDue> get copyWith => _$CreatedRegularDueCopyWithImpl<CreatedRegularDue>(this as CreatedRegularDue, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreatedRegularDue&&(identical(other.id, id) || other.id == id)&&(identical(other.currentPeriodBilled, currentPeriodBilled) || other.currentPeriodBilled == currentPeriodBilled));
}


@override
int get hashCode => Object.hash(runtimeType,id,currentPeriodBilled);

@override
String toString() {
  return 'CreatedRegularDue(id: $id, currentPeriodBilled: $currentPeriodBilled)';
}


}

/// @nodoc
abstract mixin class $CreatedRegularDueCopyWith<$Res>  {
  factory $CreatedRegularDueCopyWith(CreatedRegularDue value, $Res Function(CreatedRegularDue) _then) = _$CreatedRegularDueCopyWithImpl;
@useResult
$Res call({
 int id, bool currentPeriodBilled
});




}
/// @nodoc
class _$CreatedRegularDueCopyWithImpl<$Res>
    implements $CreatedRegularDueCopyWith<$Res> {
  _$CreatedRegularDueCopyWithImpl(this._self, this._then);

  final CreatedRegularDue _self;
  final $Res Function(CreatedRegularDue) _then;

/// Create a copy of CreatedRegularDue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? currentPeriodBilled = null,}) {
  return _then(CreatedRegularDue(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,currentPeriodBilled: null == currentPeriodBilled ? _self.currentPeriodBilled : currentPeriodBilled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CreatedRegularDue].
extension CreatedRegularDuePatterns on CreatedRegularDue {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreatedRegularDue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreatedRegularDue() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreatedRegularDue value)  $default,){
final _that = this;
switch (_that) {
case _CreatedRegularDue():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreatedRegularDue value)?  $default,){
final _that = this;
switch (_that) {
case _CreatedRegularDue() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  bool currentPeriodBilled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreatedRegularDue() when $default != null:
return $default(_that.id,_that.currentPeriodBilled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  bool currentPeriodBilled)  $default,) {final _that = this;
switch (_that) {
case _CreatedRegularDue():
return $default(_that.id,_that.currentPeriodBilled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  bool currentPeriodBilled)?  $default,) {final _that = this;
switch (_that) {
case _CreatedRegularDue() when $default != null:
return $default(_that.id,_that.currentPeriodBilled);case _:
  return null;

}
}

}

/// @nodoc


class _CreatedRegularDue implements CreatedRegularDue {
  const _CreatedRegularDue({required this.id, required this.currentPeriodBilled});
  

@override final  int id;
@override final  bool currentPeriodBilled;

/// Create a copy of CreatedRegularDue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreatedRegularDueCopyWith<_CreatedRegularDue> get copyWith => __$CreatedRegularDueCopyWithImpl<_CreatedRegularDue>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreatedRegularDue&&(identical(other.id, id) || other.id == id)&&(identical(other.currentPeriodBilled, currentPeriodBilled) || other.currentPeriodBilled == currentPeriodBilled));
}


@override
int get hashCode => Object.hash(runtimeType,id,currentPeriodBilled);

@override
String toString() {
  return 'CreatedRegularDue(id: $id, currentPeriodBilled: $currentPeriodBilled)';
}


}

/// @nodoc
abstract mixin class _$CreatedRegularDueCopyWith<$Res> implements $CreatedRegularDueCopyWith<$Res> {
  factory _$CreatedRegularDueCopyWith(_CreatedRegularDue value, $Res Function(_CreatedRegularDue) _then) = __$CreatedRegularDueCopyWithImpl;
@override @useResult
$Res call({
 int id, bool currentPeriodBilled
});




}
/// @nodoc
class __$CreatedRegularDueCopyWithImpl<$Res>
    implements _$CreatedRegularDueCopyWith<$Res> {
  __$CreatedRegularDueCopyWithImpl(this._self, this._then);

  final _CreatedRegularDue _self;
  final $Res Function(_CreatedRegularDue) _then;

/// Create a copy of CreatedRegularDue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? currentPeriodBilled = null,}) {
  return _then(_CreatedRegularDue(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,currentPeriodBilled: null == currentPeriodBilled ? _self.currentPeriodBilled : currentPeriodBilled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
