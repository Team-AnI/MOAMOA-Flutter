// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reject_payment_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RejectPaymentRequest {

@JsonKey(includeToJson: false) int get meetingId;@JsonKey(includeToJson: false) int get settlementId;@JsonKey(includeToJson: false) int get paymentId;@JsonKey(includeIfNull: false) String? get reason;
/// Create a copy of RejectPaymentRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RejectPaymentRequestCopyWith<RejectPaymentRequest> get copyWith => _$RejectPaymentRequestCopyWithImpl<RejectPaymentRequest>(this as RejectPaymentRequest, _$identity);

  /// Serializes this RejectPaymentRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RejectPaymentRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.settlementId, settlementId) || other.settlementId == settlementId)&&(identical(other.paymentId, paymentId) || other.paymentId == paymentId)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,meetingId,settlementId,paymentId,reason);

@override
String toString() {
  return 'RejectPaymentRequest(meetingId: $meetingId, settlementId: $settlementId, paymentId: $paymentId, reason: $reason)';
}


}

/// @nodoc
abstract mixin class $RejectPaymentRequestCopyWith<$Res>  {
  factory $RejectPaymentRequestCopyWith(RejectPaymentRequest value, $Res Function(RejectPaymentRequest) _then) = _$RejectPaymentRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeToJson: false) int meetingId,@JsonKey(includeToJson: false) int settlementId,@JsonKey(includeToJson: false) int paymentId,@JsonKey(includeIfNull: false) String? reason
});




}
/// @nodoc
class _$RejectPaymentRequestCopyWithImpl<$Res>
    implements $RejectPaymentRequestCopyWith<$Res> {
  _$RejectPaymentRequestCopyWithImpl(this._self, this._then);

  final RejectPaymentRequest _self;
  final $Res Function(RejectPaymentRequest) _then;

/// Create a copy of RejectPaymentRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meetingId = null,Object? settlementId = null,Object? paymentId = null,Object? reason = freezed,}) {
  return _then(RejectPaymentRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,settlementId: null == settlementId ? _self.settlementId : settlementId // ignore: cast_nullable_to_non_nullable
as int,paymentId: null == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as int,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RejectPaymentRequest].
extension RejectPaymentRequestPatterns on RejectPaymentRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RejectPaymentRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RejectPaymentRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RejectPaymentRequest value)  $default,){
final _that = this;
switch (_that) {
case _RejectPaymentRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RejectPaymentRequest value)?  $default,){
final _that = this;
switch (_that) {
case _RejectPaymentRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int settlementId, @JsonKey(includeToJson: false)  int paymentId, @JsonKey(includeIfNull: false)  String? reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RejectPaymentRequest() when $default != null:
return $default(_that.meetingId,_that.settlementId,_that.paymentId,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int settlementId, @JsonKey(includeToJson: false)  int paymentId, @JsonKey(includeIfNull: false)  String? reason)  $default,) {final _that = this;
switch (_that) {
case _RejectPaymentRequest():
return $default(_that.meetingId,_that.settlementId,_that.paymentId,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeToJson: false)  int meetingId, @JsonKey(includeToJson: false)  int settlementId, @JsonKey(includeToJson: false)  int paymentId, @JsonKey(includeIfNull: false)  String? reason)?  $default,) {final _that = this;
switch (_that) {
case _RejectPaymentRequest() when $default != null:
return $default(_that.meetingId,_that.settlementId,_that.paymentId,_that.reason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RejectPaymentRequest implements RejectPaymentRequest {
  const _RejectPaymentRequest({@JsonKey(includeToJson: false) required this.meetingId, @JsonKey(includeToJson: false) required this.settlementId, @JsonKey(includeToJson: false) required this.paymentId, @JsonKey(includeIfNull: false) this.reason});
  factory _RejectPaymentRequest.fromJson(Map<String, dynamic> json) => _$RejectPaymentRequestFromJson(json);

@override@JsonKey(includeToJson: false) final  int meetingId;
@override@JsonKey(includeToJson: false) final  int settlementId;
@override@JsonKey(includeToJson: false) final  int paymentId;
@override@JsonKey(includeIfNull: false) final  String? reason;

/// Create a copy of RejectPaymentRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RejectPaymentRequestCopyWith<_RejectPaymentRequest> get copyWith => __$RejectPaymentRequestCopyWithImpl<_RejectPaymentRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RejectPaymentRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RejectPaymentRequest&&(identical(other.meetingId, meetingId) || other.meetingId == meetingId)&&(identical(other.settlementId, settlementId) || other.settlementId == settlementId)&&(identical(other.paymentId, paymentId) || other.paymentId == paymentId)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,meetingId,settlementId,paymentId,reason);

@override
String toString() {
  return 'RejectPaymentRequest(meetingId: $meetingId, settlementId: $settlementId, paymentId: $paymentId, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$RejectPaymentRequestCopyWith<$Res> implements $RejectPaymentRequestCopyWith<$Res> {
  factory _$RejectPaymentRequestCopyWith(_RejectPaymentRequest value, $Res Function(_RejectPaymentRequest) _then) = __$RejectPaymentRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeToJson: false) int meetingId,@JsonKey(includeToJson: false) int settlementId,@JsonKey(includeToJson: false) int paymentId,@JsonKey(includeIfNull: false) String? reason
});




}
/// @nodoc
class __$RejectPaymentRequestCopyWithImpl<$Res>
    implements _$RejectPaymentRequestCopyWith<$Res> {
  __$RejectPaymentRequestCopyWithImpl(this._self, this._then);

  final _RejectPaymentRequest _self;
  final $Res Function(_RejectPaymentRequest) _then;

/// Create a copy of RejectPaymentRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meetingId = null,Object? settlementId = null,Object? paymentId = null,Object? reason = freezed,}) {
  return _then(_RejectPaymentRequest(
meetingId: null == meetingId ? _self.meetingId : meetingId // ignore: cast_nullable_to_non_nullable
as int,settlementId: null == settlementId ? _self.settlementId : settlementId // ignore: cast_nullable_to_non_nullable
as int,paymentId: null == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as int,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
