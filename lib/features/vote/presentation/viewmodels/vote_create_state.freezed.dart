// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vote_create_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VoteCreateState {

 VoteCreateForm get form; VoteCreateStatus get status;/// [status] 가 success 일 때만 값이 있습니다. 투표로 만든 일정의 id 입니다.
 int? get createdScheduleId;/// [status] 가 failure 일 때 보여줄 문구입니다.
 String? get errorMessage;
/// Create a copy of VoteCreateState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoteCreateStateCopyWith<VoteCreateState> get copyWith => _$VoteCreateStateCopyWithImpl<VoteCreateState>(this as VoteCreateState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoteCreateState&&(identical(other.form, form) || other.form == form)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdScheduleId, createdScheduleId) || other.createdScheduleId == createdScheduleId)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,form,status,createdScheduleId,errorMessage);

@override
String toString() {
  return 'VoteCreateState(form: $form, status: $status, createdScheduleId: $createdScheduleId, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $VoteCreateStateCopyWith<$Res>  {
  factory $VoteCreateStateCopyWith(VoteCreateState value, $Res Function(VoteCreateState) _then) = _$VoteCreateStateCopyWithImpl;
@useResult
$Res call({
 VoteCreateForm form, VoteCreateStatus status, int? createdScheduleId, String? errorMessage
});


$VoteCreateFormCopyWith<$Res> get form;

}
/// @nodoc
class _$VoteCreateStateCopyWithImpl<$Res>
    implements $VoteCreateStateCopyWith<$Res> {
  _$VoteCreateStateCopyWithImpl(this._self, this._then);

  final VoteCreateState _self;
  final $Res Function(VoteCreateState) _then;

/// Create a copy of VoteCreateState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? form = null,Object? status = null,Object? createdScheduleId = freezed,Object? errorMessage = freezed,}) {
  return _then(VoteCreateState(
form: null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as VoteCreateForm,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as VoteCreateStatus,createdScheduleId: freezed == createdScheduleId ? _self.createdScheduleId : createdScheduleId // ignore: cast_nullable_to_non_nullable
as int?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of VoteCreateState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VoteCreateFormCopyWith<$Res> get form {
  
  return $VoteCreateFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}


/// Adds pattern-matching-related methods to [VoteCreateState].
extension VoteCreateStatePatterns on VoteCreateState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VoteCreateState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoteCreateState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VoteCreateState value)  $default,){
final _that = this;
switch (_that) {
case _VoteCreateState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VoteCreateState value)?  $default,){
final _that = this;
switch (_that) {
case _VoteCreateState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( VoteCreateForm form,  VoteCreateStatus status,  int? createdScheduleId,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoteCreateState() when $default != null:
return $default(_that.form,_that.status,_that.createdScheduleId,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( VoteCreateForm form,  VoteCreateStatus status,  int? createdScheduleId,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _VoteCreateState():
return $default(_that.form,_that.status,_that.createdScheduleId,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( VoteCreateForm form,  VoteCreateStatus status,  int? createdScheduleId,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _VoteCreateState() when $default != null:
return $default(_that.form,_that.status,_that.createdScheduleId,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _VoteCreateState implements VoteCreateState {
  const _VoteCreateState({this.form = const VoteCreateForm(), this.status = VoteCreateStatus.initial, this.createdScheduleId, this.errorMessage});
  

@override@JsonKey() final  VoteCreateForm form;
@override@JsonKey() final  VoteCreateStatus status;
/// [status] 가 success 일 때만 값이 있습니다. 투표로 만든 일정의 id 입니다.
@override final  int? createdScheduleId;
/// [status] 가 failure 일 때 보여줄 문구입니다.
@override final  String? errorMessage;

/// Create a copy of VoteCreateState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoteCreateStateCopyWith<_VoteCreateState> get copyWith => __$VoteCreateStateCopyWithImpl<_VoteCreateState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoteCreateState&&(identical(other.form, form) || other.form == form)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdScheduleId, createdScheduleId) || other.createdScheduleId == createdScheduleId)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,form,status,createdScheduleId,errorMessage);

@override
String toString() {
  return 'VoteCreateState(form: $form, status: $status, createdScheduleId: $createdScheduleId, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$VoteCreateStateCopyWith<$Res> implements $VoteCreateStateCopyWith<$Res> {
  factory _$VoteCreateStateCopyWith(_VoteCreateState value, $Res Function(_VoteCreateState) _then) = __$VoteCreateStateCopyWithImpl;
@override @useResult
$Res call({
 VoteCreateForm form, VoteCreateStatus status, int? createdScheduleId, String? errorMessage
});


@override $VoteCreateFormCopyWith<$Res> get form;

}
/// @nodoc
class __$VoteCreateStateCopyWithImpl<$Res>
    implements _$VoteCreateStateCopyWith<$Res> {
  __$VoteCreateStateCopyWithImpl(this._self, this._then);

  final _VoteCreateState _self;
  final $Res Function(_VoteCreateState) _then;

/// Create a copy of VoteCreateState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? form = null,Object? status = null,Object? createdScheduleId = freezed,Object? errorMessage = freezed,}) {
  return _then(_VoteCreateState(
form: null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as VoteCreateForm,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as VoteCreateStatus,createdScheduleId: freezed == createdScheduleId ? _self.createdScheduleId : createdScheduleId // ignore: cast_nullable_to_non_nullable
as int?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of VoteCreateState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VoteCreateFormCopyWith<$Res> get form {
  
  return $VoteCreateFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

// dart format on
