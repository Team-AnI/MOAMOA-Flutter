// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_exception.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthException {

/// 사용자에게 보여줄 메시지
 String get message;/// 서버 오류 코드 (예: VALIDATION_ERROR, UNAUTHORIZED, NOT_FOUND)
 String? get code;
/// Create a copy of AuthException
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthExceptionCopyWith<AuthException> get copyWith => _$AuthExceptionCopyWithImpl<AuthException>(this as AuthException, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthException&&(identical(other.message, message) || other.message == message)&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode => Object.hash(runtimeType,message,code);

@override
String toString() {
  return 'AuthException(message: $message, code: $code)';
}


}

/// @nodoc
abstract mixin class $AuthExceptionCopyWith<$Res>  {
  factory $AuthExceptionCopyWith(AuthException value, $Res Function(AuthException) _then) = _$AuthExceptionCopyWithImpl;
@useResult
$Res call({
 String message, String? code
});




}
/// @nodoc
class _$AuthExceptionCopyWithImpl<$Res>
    implements $AuthExceptionCopyWith<$Res> {
  _$AuthExceptionCopyWithImpl(this._self, this._then);

  final AuthException _self;
  final $Res Function(AuthException) _then;

/// Create a copy of AuthException
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = null,Object? code = freezed,}) {
  return _then(AuthException(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AuthException].
extension AuthExceptionPatterns on AuthException {
/// A variant of `map` that fallback to returning `orElse`.
@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthException value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthException() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthException value)  $default,){
final _that = this;
switch (_that) {
case _AuthException():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthException value)?  $default,){
final _that = this;
switch (_that) {
case _AuthException() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String message,  String? code)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthException() when $default != null:
return $default(_that.message,_that.code);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String message,  String? code)  $default,) {final _that = this;
switch (_that) {
case _AuthException():
return $default(_that.message,_that.code);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String message,  String? code)?  $default,) {final _that = this;
switch (_that) {
case _AuthException() when $default != null:
return $default(_that.message,_that.code);case _:
  return null;

}
}

}

/// @nodoc


class _AuthException implements AuthException {
  const _AuthException(this.message, {this.code});


/// 사용자에게 보여줄 메시지
@override final  String message;
/// 서버 오류 코드 (예: VALIDATION_ERROR, UNAUTHORIZED, NOT_FOUND)
@override final  String? code;

/// Create a copy of AuthException
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthExceptionCopyWith<_AuthException> get copyWith => __$AuthExceptionCopyWithImpl<_AuthException>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthException&&(identical(other.message, message) || other.message == message)&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode => Object.hash(runtimeType,message,code);

@override
String toString() {
  return 'AuthException(message: $message, code: $code)';
}


}

/// @nodoc
abstract mixin class _$AuthExceptionCopyWith<$Res> implements $AuthExceptionCopyWith<$Res> {
  factory _$AuthExceptionCopyWith(_AuthException value, $Res Function(_AuthException) _then) = __$AuthExceptionCopyWithImpl;
@override @useResult
$Res call({
 String message, String? code
});




}
/// @nodoc
class __$AuthExceptionCopyWithImpl<$Res>
    implements _$AuthExceptionCopyWith<$Res> {
  __$AuthExceptionCopyWithImpl(this._self, this._then);

  final _AuthException _self;
  final $Res Function(_AuthException) _then;

/// Create a copy of AuthException
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,Object? code = freezed,}) {
  return _then(_AuthException(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
