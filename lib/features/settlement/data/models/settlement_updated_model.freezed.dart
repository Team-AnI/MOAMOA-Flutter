// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settlement_updated_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SettlementUpdatedModel {

@JsonKey(fromJson: readSettlementId) int get settlementId; String get title;@JsonKey(fromJson: readOptionalSettlementId) int? get scheduleId; int get totalAmount; int get memberCount; String get bankName; String get accountNumber; String get accountHolder; DateTime get dueAt; String get status;@JsonKey(fromJson: readOptionalSettlementId) int? get noticeId;
/// Create a copy of SettlementUpdatedModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettlementUpdatedModelCopyWith<SettlementUpdatedModel> get copyWith => _$SettlementUpdatedModelCopyWithImpl<SettlementUpdatedModel>(this as SettlementUpdatedModel, _$identity);

  /// Serializes this SettlementUpdatedModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettlementUpdatedModel&&(identical(other.settlementId, settlementId) || other.settlementId == settlementId)&&(identical(other.title, title) || other.title == title)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.memberCount, memberCount) || other.memberCount == memberCount)&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.accountNumber, accountNumber) || other.accountNumber == accountNumber)&&(identical(other.accountHolder, accountHolder) || other.accountHolder == accountHolder)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.noticeId, noticeId) || other.noticeId == noticeId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,settlementId,title,scheduleId,totalAmount,memberCount,bankName,accountNumber,accountHolder,dueAt,status,noticeId);

@override
String toString() {
  return 'SettlementUpdatedModel(settlementId: $settlementId, title: $title, scheduleId: $scheduleId, totalAmount: $totalAmount, memberCount: $memberCount, bankName: $bankName, accountNumber: $accountNumber, accountHolder: $accountHolder, dueAt: $dueAt, status: $status, noticeId: $noticeId)';
}


}

/// @nodoc
abstract mixin class $SettlementUpdatedModelCopyWith<$Res>  {
  factory $SettlementUpdatedModelCopyWith(SettlementUpdatedModel value, $Res Function(SettlementUpdatedModel) _then) = _$SettlementUpdatedModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: readSettlementId) int settlementId, String title,@JsonKey(fromJson: readOptionalSettlementId) int? scheduleId, int totalAmount, int memberCount, String bankName, String accountNumber, String accountHolder, DateTime dueAt, String status,@JsonKey(fromJson: readOptionalSettlementId) int? noticeId
});




}
/// @nodoc
class _$SettlementUpdatedModelCopyWithImpl<$Res>
    implements $SettlementUpdatedModelCopyWith<$Res> {
  _$SettlementUpdatedModelCopyWithImpl(this._self, this._then);

  final SettlementUpdatedModel _self;
  final $Res Function(SettlementUpdatedModel) _then;

/// Create a copy of SettlementUpdatedModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? settlementId = null,Object? title = null,Object? scheduleId = freezed,Object? totalAmount = null,Object? memberCount = null,Object? bankName = null,Object? accountNumber = null,Object? accountHolder = null,Object? dueAt = null,Object? status = null,Object? noticeId = freezed,}) {
  return _then(SettlementUpdatedModel(
settlementId: null == settlementId ? _self.settlementId : settlementId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,scheduleId: freezed == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int?,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int,memberCount: null == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int,bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,accountNumber: null == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String,accountHolder: null == accountHolder ? _self.accountHolder : accountHolder // ignore: cast_nullable_to_non_nullable
as String,dueAt: null == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,noticeId: freezed == noticeId ? _self.noticeId : noticeId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [SettlementUpdatedModel].
extension SettlementUpdatedModelPatterns on SettlementUpdatedModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SettlementUpdatedModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SettlementUpdatedModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SettlementUpdatedModel value)  $default,){
final _that = this;
switch (_that) {
case _SettlementUpdatedModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SettlementUpdatedModel value)?  $default,){
final _that = this;
switch (_that) {
case _SettlementUpdatedModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: readSettlementId)  int settlementId,  String title, @JsonKey(fromJson: readOptionalSettlementId)  int? scheduleId,  int totalAmount,  int memberCount,  String bankName,  String accountNumber,  String accountHolder,  DateTime dueAt,  String status, @JsonKey(fromJson: readOptionalSettlementId)  int? noticeId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SettlementUpdatedModel() when $default != null:
return $default(_that.settlementId,_that.title,_that.scheduleId,_that.totalAmount,_that.memberCount,_that.bankName,_that.accountNumber,_that.accountHolder,_that.dueAt,_that.status,_that.noticeId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: readSettlementId)  int settlementId,  String title, @JsonKey(fromJson: readOptionalSettlementId)  int? scheduleId,  int totalAmount,  int memberCount,  String bankName,  String accountNumber,  String accountHolder,  DateTime dueAt,  String status, @JsonKey(fromJson: readOptionalSettlementId)  int? noticeId)  $default,) {final _that = this;
switch (_that) {
case _SettlementUpdatedModel():
return $default(_that.settlementId,_that.title,_that.scheduleId,_that.totalAmount,_that.memberCount,_that.bankName,_that.accountNumber,_that.accountHolder,_that.dueAt,_that.status,_that.noticeId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: readSettlementId)  int settlementId,  String title, @JsonKey(fromJson: readOptionalSettlementId)  int? scheduleId,  int totalAmount,  int memberCount,  String bankName,  String accountNumber,  String accountHolder,  DateTime dueAt,  String status, @JsonKey(fromJson: readOptionalSettlementId)  int? noticeId)?  $default,) {final _that = this;
switch (_that) {
case _SettlementUpdatedModel() when $default != null:
return $default(_that.settlementId,_that.title,_that.scheduleId,_that.totalAmount,_that.memberCount,_that.bankName,_that.accountNumber,_that.accountHolder,_that.dueAt,_that.status,_that.noticeId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SettlementUpdatedModel implements SettlementUpdatedModel {
  const _SettlementUpdatedModel({@JsonKey(fromJson: readSettlementId) required this.settlementId, required this.title, @JsonKey(fromJson: readOptionalSettlementId) this.scheduleId, required this.totalAmount, required this.memberCount, required this.bankName, required this.accountNumber, required this.accountHolder, required this.dueAt, required this.status, @JsonKey(fromJson: readOptionalSettlementId) this.noticeId});
  factory _SettlementUpdatedModel.fromJson(Map<String, dynamic> json) => _$SettlementUpdatedModelFromJson(json);

@override@JsonKey(fromJson: readSettlementId) final  int settlementId;
@override final  String title;
@override@JsonKey(fromJson: readOptionalSettlementId) final  int? scheduleId;
@override final  int totalAmount;
@override final  int memberCount;
@override final  String bankName;
@override final  String accountNumber;
@override final  String accountHolder;
@override final  DateTime dueAt;
@override final  String status;
@override@JsonKey(fromJson: readOptionalSettlementId) final  int? noticeId;

/// Create a copy of SettlementUpdatedModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettlementUpdatedModelCopyWith<_SettlementUpdatedModel> get copyWith => __$SettlementUpdatedModelCopyWithImpl<_SettlementUpdatedModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SettlementUpdatedModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettlementUpdatedModel&&(identical(other.settlementId, settlementId) || other.settlementId == settlementId)&&(identical(other.title, title) || other.title == title)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.memberCount, memberCount) || other.memberCount == memberCount)&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.accountNumber, accountNumber) || other.accountNumber == accountNumber)&&(identical(other.accountHolder, accountHolder) || other.accountHolder == accountHolder)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.noticeId, noticeId) || other.noticeId == noticeId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,settlementId,title,scheduleId,totalAmount,memberCount,bankName,accountNumber,accountHolder,dueAt,status,noticeId);

@override
String toString() {
  return 'SettlementUpdatedModel(settlementId: $settlementId, title: $title, scheduleId: $scheduleId, totalAmount: $totalAmount, memberCount: $memberCount, bankName: $bankName, accountNumber: $accountNumber, accountHolder: $accountHolder, dueAt: $dueAt, status: $status, noticeId: $noticeId)';
}


}

/// @nodoc
abstract mixin class _$SettlementUpdatedModelCopyWith<$Res> implements $SettlementUpdatedModelCopyWith<$Res> {
  factory _$SettlementUpdatedModelCopyWith(_SettlementUpdatedModel value, $Res Function(_SettlementUpdatedModel) _then) = __$SettlementUpdatedModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: readSettlementId) int settlementId, String title,@JsonKey(fromJson: readOptionalSettlementId) int? scheduleId, int totalAmount, int memberCount, String bankName, String accountNumber, String accountHolder, DateTime dueAt, String status,@JsonKey(fromJson: readOptionalSettlementId) int? noticeId
});




}
/// @nodoc
class __$SettlementUpdatedModelCopyWithImpl<$Res>
    implements _$SettlementUpdatedModelCopyWith<$Res> {
  __$SettlementUpdatedModelCopyWithImpl(this._self, this._then);

  final _SettlementUpdatedModel _self;
  final $Res Function(_SettlementUpdatedModel) _then;

/// Create a copy of SettlementUpdatedModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? settlementId = null,Object? title = null,Object? scheduleId = freezed,Object? totalAmount = null,Object? memberCount = null,Object? bankName = null,Object? accountNumber = null,Object? accountHolder = null,Object? dueAt = null,Object? status = null,Object? noticeId = freezed,}) {
  return _then(_SettlementUpdatedModel(
settlementId: null == settlementId ? _self.settlementId : settlementId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,scheduleId: freezed == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int?,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int,memberCount: null == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int,bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,accountNumber: null == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String,accountHolder: null == accountHolder ? _self.accountHolder : accountHolder // ignore: cast_nullable_to_non_nullable
as String,dueAt: null == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,noticeId: freezed == noticeId ? _self.noticeId : noticeId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
