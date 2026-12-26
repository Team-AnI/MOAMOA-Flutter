// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attendance_member_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AttendanceMemberModel {

 int get memberId; String? get userName;/// LIGHT_BLUE · GRAY · BLUE · DARK
 String? get profileColor;/// PRESENT(출석) · LATE(지각) · ABSENT(결석) · UNCHECKED(관리자가 아직 체크하지 않음)
 String get status;
/// Create a copy of AttendanceMemberModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendanceMemberModelCopyWith<AttendanceMemberModel> get copyWith => _$AttendanceMemberModelCopyWithImpl<AttendanceMemberModel>(this as AttendanceMemberModel, _$identity);

  /// Serializes this AttendanceMemberModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceMemberModel&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.profileColor, profileColor) || other.profileColor == profileColor)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,userName,profileColor,status);

@override
String toString() {
  return 'AttendanceMemberModel(memberId: $memberId, userName: $userName, profileColor: $profileColor, status: $status)';
}


}

/// @nodoc
abstract mixin class $AttendanceMemberModelCopyWith<$Res>  {
  factory $AttendanceMemberModelCopyWith(AttendanceMemberModel value, $Res Function(AttendanceMemberModel) _then) = _$AttendanceMemberModelCopyWithImpl;
@useResult
$Res call({
 int memberId, String? userName, String? profileColor, String status
});




}
/// @nodoc
class _$AttendanceMemberModelCopyWithImpl<$Res>
    implements $AttendanceMemberModelCopyWith<$Res> {
  _$AttendanceMemberModelCopyWithImpl(this._self, this._then);

  final AttendanceMemberModel _self;
  final $Res Function(AttendanceMemberModel) _then;

/// Create a copy of AttendanceMemberModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberId = null,Object? userName = freezed,Object? profileColor = freezed,Object? status = null,}) {
  return _then(AttendanceMemberModel(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as int,userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,profileColor: freezed == profileColor ? _self.profileColor : profileColor // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AttendanceMemberModel].
extension AttendanceMemberModelPatterns on AttendanceMemberModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttendanceMemberModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttendanceMemberModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttendanceMemberModel value)  $default,){
final _that = this;
switch (_that) {
case _AttendanceMemberModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttendanceMemberModel value)?  $default,){
final _that = this;
switch (_that) {
case _AttendanceMemberModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int memberId,  String? userName,  String? profileColor,  String status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttendanceMemberModel() when $default != null:
return $default(_that.memberId,_that.userName,_that.profileColor,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int memberId,  String? userName,  String? profileColor,  String status)  $default,) {final _that = this;
switch (_that) {
case _AttendanceMemberModel():
return $default(_that.memberId,_that.userName,_that.profileColor,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int memberId,  String? userName,  String? profileColor,  String status)?  $default,) {final _that = this;
switch (_that) {
case _AttendanceMemberModel() when $default != null:
return $default(_that.memberId,_that.userName,_that.profileColor,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AttendanceMemberModel implements AttendanceMemberModel {
  const _AttendanceMemberModel({required this.memberId, this.userName, this.profileColor, required this.status});
  factory _AttendanceMemberModel.fromJson(Map<String, dynamic> json) => _$AttendanceMemberModelFromJson(json);

@override final  int memberId;
@override final  String? userName;
/// LIGHT_BLUE · GRAY · BLUE · DARK
@override final  String? profileColor;
/// PRESENT(출석) · LATE(지각) · ABSENT(결석) · UNCHECKED(관리자가 아직 체크하지 않음)
@override final  String status;

/// Create a copy of AttendanceMemberModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendanceMemberModelCopyWith<_AttendanceMemberModel> get copyWith => __$AttendanceMemberModelCopyWithImpl<_AttendanceMemberModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttendanceMemberModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendanceMemberModel&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.profileColor, profileColor) || other.profileColor == profileColor)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,userName,profileColor,status);

@override
String toString() {
  return 'AttendanceMemberModel(memberId: $memberId, userName: $userName, profileColor: $profileColor, status: $status)';
}


}

/// @nodoc
abstract mixin class _$AttendanceMemberModelCopyWith<$Res> implements $AttendanceMemberModelCopyWith<$Res> {
  factory _$AttendanceMemberModelCopyWith(_AttendanceMemberModel value, $Res Function(_AttendanceMemberModel) _then) = __$AttendanceMemberModelCopyWithImpl;
@override @useResult
$Res call({
 int memberId, String? userName, String? profileColor, String status
});




}
/// @nodoc
class __$AttendanceMemberModelCopyWithImpl<$Res>
    implements _$AttendanceMemberModelCopyWith<$Res> {
  __$AttendanceMemberModelCopyWithImpl(this._self, this._then);

  final _AttendanceMemberModel _self;
  final $Res Function(_AttendanceMemberModel) _then;

/// Create a copy of AttendanceMemberModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberId = null,Object? userName = freezed,Object? profileColor = freezed,Object? status = null,}) {
  return _then(_AttendanceMemberModel(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as int,userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,profileColor: freezed == profileColor ? _self.profileColor : profileColor // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
