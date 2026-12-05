// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'approve_payment_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ApprovePaymentRequest {

@JsonKey(includeToJson: false) int get meetingId;@JsonKey(includeToJson: false) int get settlementId;@JsonKey(includeToJson: false) int get paymentId;
/// Create a copy of ApprovePaymentRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApprovePaymentRequestCopyWith<ApprovePaymentRequest> get copyWith => _$ApprovePaymentRequestCopyWithImpl<ApprovePaymentRequest>(this as ApprovePaymentRequest, _$identity);

  /// Serializes this ApprovePaymentRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApprovePaymentRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.settlementId, settlementId) || other.settlementId == settlementId)&&(identical(other.paymentId, paymentId) || other.paymentId == paymentId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,meetingId,settlementId,paymentId);

@override
String toString() {
  return 'ApprovePaymentRequest(meetingId: $meetingId, settlementId: $settlementId, paymentId: $paymentId)';
}


}

/// @nodoc
abstract mixin class $ApprovePaymentRequestCopyWith<$Res>  {
  factory $ApprovePaymentRequestCopyWith(ApprovePaymentRequest value, $Res Function(ApprovePaymentRequest) _then) = _$ApprovePaymentRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeToJson: false) int meetingId,@JsonKey(includeToJson: false) int settlementId,@JsonKey(includeToJson: false) int paymentId
});




}
/// @nodoc
class _$ApprovePaymentRequestCopyWithImpl<$Res>
    implements $ApprovePaymentRequestCopyWith<$Res> {
  _$ApprovePaymentRequestCopyWithImpl(this._self, this._then);

  final ApprovePaymentRequest _self;
  final $Res Function(ApprovePaymentRequest) _then;

/// Create a copy of ApprovePaymentRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meetingId = null,Object? settlementId = null,Object? paymentId = null,}) {
  return _then(ApprovePaymentRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,settlementId: null == settlementId ? _self.settlementId : settlementId // ignore: cast_nullable_to_non_nullable
as int,paymentId: null == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ApprovePaymentRequest].
extension ApprovePaymentRequestPatterns on ApprovePaymentRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApprovePaymentRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApprovePaymentRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApprovePaymentRequest value)  $default,){
final _that = this;
switch (_that) {
case _ApprovePaymentRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApprovePaymentRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ApprovePaymentRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int settlementId, @JsonKey(includeToJson: false)  int paymentId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApprovePaymentRequest() when $default != null:
return $default(_that.meetingId,_that.settlementId,_that.paymentId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int settlementId, @JsonKey(includeToJson: false)  int paymentId)  $default,) {final _that = this;
switch (_that) {
case _ApprovePaymentRequest():
return $default(_that.meetingId,_that.settlementId,_that.paymentId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int settlementId, @JsonKey(includeToJson: false)  int paymentId)?  $default,) {final _that = this;
switch (_that) {
case _ApprovePaymentRequest() when $default != null:
return $default(_that.meetingId,_that.settlementId,_that.paymentId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ApprovePaymentRequest implements ApprovePaymentRequest {
  const _ApprovePaymentRequest({@JsonKey(includeToJson: false) required this.meetingId, @JsonKey(includeToJson: false) required this.settlementId, @JsonKey(includeToJson: false) required this.paymentId});
  factory _ApprovePaymentRequest.fromJson(Map<String, dynamic> json) => _$ApprovePaymentRequestFromJson(json);

@override@JsonKey(includeToJson: false) final  int meetingId;
@override@JsonKey(includeToJson: false) final  int settlementId;
@override@JsonKey(includeToJson: false) final  int paymentId;

/// Create a copy of ApprovePaymentRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApprovePaymentRequestCopyWith<_ApprovePaymentRequest> get copyWith => __$ApprovePaymentRequestCopyWithImpl<_ApprovePaymentRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApprovePaymentRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApprovePaymentRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.settlementId, settlementId) || other.settlementId == settlementId)&&(identical(other.paymentId, paymentId) || other.paymentId == paymentId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,meetingId,settlementId,paymentId);

@override
String toString() {
  return 'ApprovePaymentRequest(meetingId: $meetingId, settlementId: $settlementId, paymentId: $paymentId)';
}


}

/// @nodoc
abstract mixin class _$ApprovePaymentRequestCopyWith<$Res> implements $ApprovePaymentRequestCopyWith<$Res> {
  factory _$ApprovePaymentRequestCopyWith(_ApprovePaymentRequest value, $Res Function(_ApprovePaymentRequest) _then) = __$ApprovePaymentRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeToJson: false) int meetingId,@JsonKey(includeToJson: false) int settlementId,@JsonKey(includeToJson: false) int paymentId
});




}
/// @nodoc
class __$ApprovePaymentRequestCopyWithImpl<$Res>
    implements _$ApprovePaymentRequestCopyWith<$Res> {
  __$ApprovePaymentRequestCopyWithImpl(this._self, this._then);

  final _ApprovePaymentRequest _self;
  final $Res Function(_ApprovePaymentRequest) _then;

/// Create a copy of ApprovePaymentRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meetingId = null,Object? settlementId = null,Object? paymentId = null,}) {
  return _then(_ApprovePaymentRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,settlementId: null == settlementId ? _self.settlementId : settlementId // ignore: cast_nullable_to_non_nullable
as int,paymentId: null == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
