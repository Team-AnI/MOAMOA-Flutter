// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'schedule_response_summary_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScheduleResponseSummaryModel {

 int get attendingCount; int get notAttendingCount; int get undecidedCount; int get noResponseCount; int get totalCount;
/// Create a copy of ScheduleResponseSummaryModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleResponseSummaryModelCopyWith<ScheduleResponseSummaryModel> get copyWith => _$ScheduleResponseSummaryModelCopyWithImpl<ScheduleResponseSummaryModel>(this as ScheduleResponseSummaryModel, _$identity);

  /// Serializes this ScheduleResponseSummaryModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleResponseSummaryModel&&(identical(other.attendingCount, attendingCount) || other.attendingCount == attendingCount)&&(identical(other.notAttendingCount, notAttendingCount) || other.notAttendingCount == notAttendingCount)&&(identical(other.undecidedCount, undecidedCount) || other.undecidedCount == undecidedCount)&&(identical(other.noResponseCount, noResponseCount) || other.noResponseCount == noResponseCount)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,attendingCount,notAttendingCount,undecidedCount,noResponseCount,totalCount);

@override
String toString() {
  return 'ScheduleResponseSummaryModel(attendingCount: $attendingCount, notAttendingCount: $notAttendingCount, undecidedCount: $undecidedCount, noResponseCount: $noResponseCount, totalCount: $totalCount)';
}


}

/// @nodoc
abstract mixin class $ScheduleResponseSummaryModelCopyWith<$Res>  {
  factory $ScheduleResponseSummaryModelCopyWith(ScheduleResponseSummaryModel value, $Res Function(ScheduleResponseSummaryModel) _then) = _$ScheduleResponseSummaryModelCopyWithImpl;
@useResult
$Res call({
 int attendingCount, int notAttendingCount, int undecidedCount, int noResponseCount, int totalCount
});




}
/// @nodoc
class _$ScheduleResponseSummaryModelCopyWithImpl<$Res>
    implements $ScheduleResponseSummaryModelCopyWith<$Res> {
  _$ScheduleResponseSummaryModelCopyWithImpl(this._self, this._then);

  final ScheduleResponseSummaryModel _self;
  final $Res Function(ScheduleResponseSummaryModel) _then;

/// Create a copy of ScheduleResponseSummaryModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? attendingCount = null,Object? notAttendingCount = null,Object? undecidedCount = null,Object? noResponseCount = null,Object? totalCount = null,}) {
  return _then(ScheduleResponseSummaryModel(
attendingCount: null == attendingCount ? _self.attendingCount : attendingCount // ignore: cast_nullable_to_non_nullable
as int,notAttendingCount: null == notAttendingCount ? _self.notAttendingCount : notAttendingCount // ignore: cast_nullable_to_non_nullable
as int,undecidedCount: null == undecidedCount ? _self.undecidedCount : undecidedCount // ignore: cast_nullable_to_non_nullable
as int,noResponseCount: null == noResponseCount ? _self.noResponseCount : noResponseCount // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleResponseSummaryModel].
extension ScheduleResponseSummaryModelPatterns on ScheduleResponseSummaryModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleResponseSummaryModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleResponseSummaryModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleResponseSummaryModel value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleResponseSummaryModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleResponseSummaryModel value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleResponseSummaryModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int attendingCount,  int notAttendingCount,  int undecidedCount,  int noResponseCount,  int totalCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleResponseSummaryModel() when $default != null:
return $default(_that.attendingCount,_that.notAttendingCount,_that.undecidedCount,_that.noResponseCount,_that.totalCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int attendingCount,  int notAttendingCount,  int undecidedCount,  int noResponseCount,  int totalCount)  $default,) {final _that = this;
switch (_that) {
case _ScheduleResponseSummaryModel():
return $default(_that.attendingCount,_that.notAttendingCount,_that.undecidedCount,_that.noResponseCount,_that.totalCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int attendingCount,  int notAttendingCount,  int undecidedCount,  int noResponseCount,  int totalCount)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleResponseSummaryModel() when $default != null:
return $default(_that.attendingCount,_that.notAttendingCount,_that.undecidedCount,_that.noResponseCount,_that.totalCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScheduleResponseSummaryModel implements ScheduleResponseSummaryModel {
  const _ScheduleResponseSummaryModel({required this.attendingCount, required this.notAttendingCount, required this.undecidedCount, required this.noResponseCount, required this.totalCount});
  factory _ScheduleResponseSummaryModel.fromJson(Map<String, dynamic> json) => _$ScheduleResponseSummaryModelFromJson(json);

@override final  int attendingCount;
@override final  int notAttendingCount;
@override final  int undecidedCount;
@override final  int noResponseCount;
@override final  int totalCount;

/// Create a copy of ScheduleResponseSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleResponseSummaryModelCopyWith<_ScheduleResponseSummaryModel> get copyWith => __$ScheduleResponseSummaryModelCopyWithImpl<_ScheduleResponseSummaryModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScheduleResponseSummaryModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleResponseSummaryModel&&(identical(other.attendingCount, attendingCount) || other.attendingCount == attendingCount)&&(identical(other.notAttendingCount, notAttendingCount) || other.notAttendingCount == notAttendingCount)&&(identical(other.undecidedCount, undecidedCount) || other.undecidedCount == undecidedCount)&&(identical(other.noResponseCount, noResponseCount) || other.noResponseCount == noResponseCount)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,attendingCount,notAttendingCount,undecidedCount,noResponseCount,totalCount);

@override
String toString() {
  return 'ScheduleResponseSummaryModel(attendingCount: $attendingCount, notAttendingCount: $notAttendingCount, undecidedCount: $undecidedCount, noResponseCount: $noResponseCount, totalCount: $totalCount)';
}


}

/// @nodoc
abstract mixin class _$ScheduleResponseSummaryModelCopyWith<$Res> implements $ScheduleResponseSummaryModelCopyWith<$Res> {
  factory _$ScheduleResponseSummaryModelCopyWith(_ScheduleResponseSummaryModel value, $Res Function(_ScheduleResponseSummaryModel) _then) = __$ScheduleResponseSummaryModelCopyWithImpl;
@override @useResult
$Res call({
 int attendingCount, int notAttendingCount, int undecidedCount, int noResponseCount, int totalCount
});




}
/// @nodoc
class __$ScheduleResponseSummaryModelCopyWithImpl<$Res>
    implements _$ScheduleResponseSummaryModelCopyWith<$Res> {
  __$ScheduleResponseSummaryModelCopyWithImpl(this._self, this._then);

  final _ScheduleResponseSummaryModel _self;
  final $Res Function(_ScheduleResponseSummaryModel) _then;

/// Create a copy of ScheduleResponseSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? attendingCount = null,Object? notAttendingCount = null,Object? undecidedCount = null,Object? noResponseCount = null,Object? totalCount = null,}) {
  return _then(_ScheduleResponseSummaryModel(
attendingCount: null == attendingCount ? _self.attendingCount : attendingCount // ignore: cast_nullable_to_non_nullable
as int,notAttendingCount: null == notAttendingCount ? _self.notAttendingCount : notAttendingCount // ignore: cast_nullable_to_non_nullable
as int,undecidedCount: null == undecidedCount ? _self.undecidedCount : undecidedCount // ignore: cast_nullable_to_non_nullable
as int,noResponseCount: null == noResponseCount ? _self.noResponseCount : noResponseCount // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
