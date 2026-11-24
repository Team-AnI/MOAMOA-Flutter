// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'api_exception.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ApiException {

 ApiErrorCode get code;/// 서버가 보낸 안내 문구. 응답을 받지 못했거나 문구가 없으면 null 입니다.
 String? get message;/// 입력 항목별 검증 실패 이유. VALIDATION_ERROR 에만 있고, 없으면 빈 목록입니다.
 List<ApiFieldError> get details;
/// Create a copy of ApiException
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApiExceptionCopyWith<ApiException> get copyWith => _$ApiExceptionCopyWithImpl<ApiException>(this as ApiException, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApiException&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other.details, details));
}


@override
int get hashCode => Object.hash(runtimeType,code,message,const DeepCollectionEquality().hash(details));

@override
String toString() {
  return 'ApiException(code: $code, message: $message, details: $details)';
}


}

/// @nodoc
abstract mixin class $ApiExceptionCopyWith<$Res>  {
  factory $ApiExceptionCopyWith(ApiException value, $Res Function(ApiException) _then) = _$ApiExceptionCopyWithImpl;
@useResult
$Res call({
 ApiErrorCode code, String? message, List<ApiFieldError> details
});




}
/// @nodoc
class _$ApiExceptionCopyWithImpl<$Res>
    implements $ApiExceptionCopyWith<$Res> {
  _$ApiExceptionCopyWithImpl(this._self, this._then);

  final ApiException _self;
  final $Res Function(ApiException) _then;

/// Create a copy of ApiException
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? message = freezed,Object? details = null,}) {
  return _then(ApiException(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as ApiErrorCode,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as List<ApiFieldError>,
  ));
}

}


/// Adds pattern-matching-related methods to [ApiException].
extension ApiExceptionPatterns on ApiException {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApiException value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApiException() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApiException value)  $default,){
final _that = this;
switch (_that) {
case _ApiException():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApiException value)?  $default,){
final _that = this;
switch (_that) {
case _ApiException() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ApiErrorCode code,  String? message,  List<ApiFieldError> details)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApiException() when $default != null:
return $default(_that.code,_that.message,_that.details);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ApiErrorCode code,  String? message,  List<ApiFieldError> details)  $default,) {final _that = this;
switch (_that) {
case _ApiException():
return $default(_that.code,_that.message,_that.details);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ApiErrorCode code,  String? message,  List<ApiFieldError> details)?  $default,) {final _that = this;
switch (_that) {
case _ApiException() when $default != null:
return $default(_that.code,_that.message,_that.details);case _:
  return null;

}
}

}

/// @nodoc


class _ApiException implements ApiException {
  const _ApiException({required this.code, this.message,  List<ApiFieldError> details = const <ApiFieldError>[]}): _details = details;
  

@override final  ApiErrorCode code;
/// 서버가 보낸 안내 문구. 응답을 받지 못했거나 문구가 없으면 null 입니다.
@override final  String? message;
/// 입력 항목별 검증 실패 이유. VALIDATION_ERROR 에만 있고, 없으면 빈 목록입니다.
 final  List<ApiFieldError> _details;
/// 입력 항목별 검증 실패 이유. VALIDATION_ERROR 에만 있고, 없으면 빈 목록입니다.
@override@JsonKey() List<ApiFieldError> get details {
  if (_details is EqualUnmodifiableListView) return _details;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_details);
}


/// Create a copy of ApiException
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApiExceptionCopyWith<_ApiException> get copyWith => __$ApiExceptionCopyWithImpl<_ApiException>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApiException&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other._details, _details));
}


@override
int get hashCode => Object.hash(runtimeType,code,message,const DeepCollectionEquality().hash(_details));

@override
String toString() {
  return 'ApiException(code: $code, message: $message, details: $details)';
}


}

/// @nodoc
abstract mixin class _$ApiExceptionCopyWith<$Res> implements $ApiExceptionCopyWith<$Res> {
  factory _$ApiExceptionCopyWith(_ApiException value, $Res Function(_ApiException) _then) = __$ApiExceptionCopyWithImpl;
@override @useResult
$Res call({
 ApiErrorCode code, String? message, List<ApiFieldError> details
});




}
/// @nodoc
class __$ApiExceptionCopyWithImpl<$Res>
    implements _$ApiExceptionCopyWith<$Res> {
  __$ApiExceptionCopyWithImpl(this._self, this._then);

  final _ApiException _self;
  final $Res Function(_ApiException) _then;

/// Create a copy of ApiException
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? message = freezed,Object? details = null,}) {
  return _then(_ApiException(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as ApiErrorCode,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,details: null == details ? _self._details : details // ignore: cast_nullable_to_non_nullable
as List<ApiFieldError>,
  ));
}


}

/// @nodoc
mixin _$ApiFieldError {

/// 요청 필드 이름 (예: name, email)
 String get field;/// 화면에 보여줄 이유 (예: "모임 이름은 필수입니다.")
 String get reason;
/// Create a copy of ApiFieldError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApiFieldErrorCopyWith<ApiFieldError> get copyWith => _$ApiFieldErrorCopyWithImpl<ApiFieldError>(this as ApiFieldError, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApiFieldError&&(identical(other.field, field) || other.field == field)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode => Object.hash(runtimeType,field,reason);

@override
String toString() {
  return 'ApiFieldError(field: $field, reason: $reason)';
}


}

/// @nodoc
abstract mixin class $ApiFieldErrorCopyWith<$Res>  {
  factory $ApiFieldErrorCopyWith(ApiFieldError value, $Res Function(ApiFieldError) _then) = _$ApiFieldErrorCopyWithImpl;
@useResult
$Res call({
 String field, String reason
});




}
/// @nodoc
class _$ApiFieldErrorCopyWithImpl<$Res>
    implements $ApiFieldErrorCopyWith<$Res> {
  _$ApiFieldErrorCopyWithImpl(this._self, this._then);

  final ApiFieldError _self;
  final $Res Function(ApiFieldError) _then;

/// Create a copy of ApiFieldError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? field = null,Object? reason = null,}) {
  return _then(ApiFieldError(
field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ApiFieldError].
extension ApiFieldErrorPatterns on ApiFieldError {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApiFieldError value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApiFieldError() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApiFieldError value)  $default,){
final _that = this;
switch (_that) {
case _ApiFieldError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApiFieldError value)?  $default,){
final _that = this;
switch (_that) {
case _ApiFieldError() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String field,  String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApiFieldError() when $default != null:
return $default(_that.field,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String field,  String reason)  $default,) {final _that = this;
switch (_that) {
case _ApiFieldError():
return $default(_that.field,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String field,  String reason)?  $default,) {final _that = this;
switch (_that) {
case _ApiFieldError() when $default != null:
return $default(_that.field,_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class _ApiFieldError implements ApiFieldError {
  const _ApiFieldError({required this.field, required this.reason});
  

/// 요청 필드 이름 (예: name, email)
@override final  String field;
/// 화면에 보여줄 이유 (예: "모임 이름은 필수입니다.")
@override final  String reason;

/// Create a copy of ApiFieldError
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApiFieldErrorCopyWith<_ApiFieldError> get copyWith => __$ApiFieldErrorCopyWithImpl<_ApiFieldError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApiFieldError&&(identical(other.field, field) || other.field == field)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode => Object.hash(runtimeType,field,reason);

@override
String toString() {
  return 'ApiFieldError(field: $field, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$ApiFieldErrorCopyWith<$Res> implements $ApiFieldErrorCopyWith<$Res> {
  factory _$ApiFieldErrorCopyWith(_ApiFieldError value, $Res Function(_ApiFieldError) _then) = __$ApiFieldErrorCopyWithImpl;
@override @useResult
$Res call({
 String field, String reason
});




}
/// @nodoc
class __$ApiFieldErrorCopyWithImpl<$Res>
    implements _$ApiFieldErrorCopyWith<$Res> {
  __$ApiFieldErrorCopyWithImpl(this._self, this._then);

  final _ApiFieldError _self;
  final $Res Function(_ApiFieldError) _then;

/// Create a copy of ApiFieldError
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? field = null,Object? reason = null,}) {
  return _then(_ApiFieldError(
field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
