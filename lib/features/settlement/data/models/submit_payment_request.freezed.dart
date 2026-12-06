// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'submit_payment_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SubmitPaymentRequest {

@JsonKey(includeToJson: false) int get meetingId;@JsonKey(includeToJson: false) int get settlementId;
/// Create a copy of SubmitPaymentRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubmitPaymentRequestCopyWith<SubmitPaymentRequest> get copyWith => _$SubmitPaymentRequestCopyWithImpl<SubmitPaymentRequest>(this as SubmitPaymentRequest, _$identity);

  /// Serializes this SubmitPaymentRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmitPaymentRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.settlementId, settlementId) || other.settlementId == settlementId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,meetingId,settlementId);

@override
String toString() {
  return 'SubmitPaymentRequest(meetingId: $meetingId, settlementId: $settlementId)';
}


}

/// @nodoc
abstract mixin class $SubmitPaymentRequestCopyWith<$Res>  {
  factory $SubmitPaymentRequestCopyWith(SubmitPaymentRequest value, $Res Function(SubmitPaymentRequest) _then) = _$SubmitPaymentRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeToJson: false) int meetingId,@JsonKey(includeToJson: false) int settlementId
});




}
/// @nodoc
class _$SubmitPaymentRequestCopyWithImpl<$Res>
    implements $SubmitPaymentRequestCopyWith<$Res> {
  _$SubmitPaymentRequestCopyWithImpl(this._self, this._then);

  final SubmitPaymentRequest _self;
  final $Res Function(SubmitPaymentRequest) _then;

/// Create a copy of SubmitPaymentRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meetingId = null,Object? settlementId = null,}) {
  return _then(SubmitPaymentRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,settlementId: null == settlementId ? _self.settlementId : settlementId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SubmitPaymentRequest].
extension SubmitPaymentRequestPatterns on SubmitPaymentRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubmitPaymentRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubmitPaymentRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubmitPaymentRequest value)  $default,){
final _that = this;
switch (_that) {
case _SubmitPaymentRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubmitPaymentRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SubmitPaymentRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int settlementId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubmitPaymentRequest() when $default != null:
return $default(_that.meetingId,_that.settlementId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int settlementId)  $default,) {final _that = this;
switch (_that) {
case _SubmitPaymentRequest():
return $default(_that.meetingId,_that.settlementId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int settlementId)?  $default,) {final _that = this;
switch (_that) {
case _SubmitPaymentRequest() when $default != null:
return $default(_that.meetingId,_that.settlementId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubmitPaymentRequest implements SubmitPaymentRequest {
  const _SubmitPaymentRequest({@JsonKey(includeToJson: false) required this.meetingId, @JsonKey(includeToJson: false) required this.settlementId});
  factory _SubmitPaymentRequest.fromJson(Map<String, dynamic> json) => _$SubmitPaymentRequestFromJson(json);

@override@JsonKey(includeToJson: false) final  int meetingId;
@override@JsonKey(includeToJson: false) final  int settlementId;

/// Create a copy of SubmitPaymentRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmitPaymentRequestCopyWith<_SubmitPaymentRequest> get copyWith => __$SubmitPaymentRequestCopyWithImpl<_SubmitPaymentRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubmitPaymentRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubmitPaymentRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.settlementId, settlementId) || other.settlementId == settlementId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,meetingId,settlementId);

@override
String toString() {
  return 'SubmitPaymentRequest(meetingId: $meetingId, settlementId: $settlementId)';
}


}

/// @nodoc
abstract mixin class _$SubmitPaymentRequestCopyWith<$Res> implements $SubmitPaymentRequestCopyWith<$Res> {
  factory _$SubmitPaymentRequestCopyWith(_SubmitPaymentRequest value, $Res Function(_SubmitPaymentRequest) _then) = __$SubmitPaymentRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeToJson: false) int meetingId,@JsonKey(includeToJson: false) int settlementId
});




}
/// @nodoc
class __$SubmitPaymentRequestCopyWithImpl<$Res>
    implements _$SubmitPaymentRequestCopyWith<$Res> {
  __$SubmitPaymentRequestCopyWithImpl(this._self, this._then);

  final _SubmitPaymentRequest _self;
  final $Res Function(_SubmitPaymentRequest) _then;

/// Create a copy of SubmitPaymentRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meetingId = null,Object? settlementId = null,}) {
  return _then(_SubmitPaymentRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,settlementId: null == settlementId ? _self.settlementId : settlementId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
