// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'schedule_responses_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScheduleResponsesModel {

/// 실제로 적용되는 응답 마감. 시작 일시가 없는 투표 중 일정은 null 입니다.
 DateTime? get responseDeadlineAt;/// 내 응답 ATTENDING · NOT_ATTENDING · UNDECIDED. 응답하지 않았으면 null 입니다.
 String? get myStatus; ScheduleResponseSummaryModel get summary; List<ScheduleRespondentModel> get attendingMembers; List<ScheduleRespondentModel> get notAttendingMembers; List<ScheduleRespondentModel> get undecidedMembers; List<ScheduleRespondentModel> get noResponseMembers;
/// Create a copy of ScheduleResponsesModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleResponsesModelCopyWith<ScheduleResponsesModel> get copyWith => _$ScheduleResponsesModelCopyWithImpl<ScheduleResponsesModel>(this as ScheduleResponsesModel, _$identity);

  /// Serializes this ScheduleResponsesModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleResponsesModel&&(identical(other.responseDeadlineAt, responseDeadlineAt) || other.responseDeadlineAt == responseDeadlineAt)&&(identical(other.myStatus, myStatus) || other.myStatus == myStatus)&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.attendingMembers, attendingMembers)&&const DeepCollectionEquality().equals(other.notAttendingMembers, notAttendingMembers)&&const DeepCollectionEquality().equals(other.undecidedMembers, undecidedMembers)&&const DeepCollectionEquality().equals(other.noResponseMembers, noResponseMembers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,responseDeadlineAt,myStatus,summary,const DeepCollectionEquality().hash(attendingMembers),const DeepCollectionEquality().hash(notAttendingMembers),const DeepCollectionEquality().hash(undecidedMembers),const DeepCollectionEquality().hash(noResponseMembers));

@override
String toString() {
  return 'ScheduleResponsesModel(responseDeadlineAt: $responseDeadlineAt, myStatus: $myStatus, summary: $summary, attendingMembers: $attendingMembers, notAttendingMembers: $notAttendingMembers, undecidedMembers: $undecidedMembers, noResponseMembers: $noResponseMembers)';
}


}

/// @nodoc
abstract mixin class $ScheduleResponsesModelCopyWith<$Res>  {
  factory $ScheduleResponsesModelCopyWith(ScheduleResponsesModel value, $Res Function(ScheduleResponsesModel) _then) = _$ScheduleResponsesModelCopyWithImpl;
@useResult
$Res call({
 DateTime? responseDeadlineAt, String? myStatus, ScheduleResponseSummaryModel summary, List<ScheduleRespondentModel> attendingMembers, List<ScheduleRespondentModel> notAttendingMembers, List<ScheduleRespondentModel> undecidedMembers, List<ScheduleRespondentModel> noResponseMembers
});


$ScheduleResponseSummaryModelCopyWith<$Res> get summary;

}
/// @nodoc
class _$ScheduleResponsesModelCopyWithImpl<$Res>
    implements $ScheduleResponsesModelCopyWith<$Res> {
  _$ScheduleResponsesModelCopyWithImpl(this._self, this._then);

  final ScheduleResponsesModel _self;
  final $Res Function(ScheduleResponsesModel) _then;

/// Create a copy of ScheduleResponsesModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? responseDeadlineAt = freezed,Object? myStatus = freezed,Object? summary = null,Object? attendingMembers = null,Object? notAttendingMembers = null,Object? undecidedMembers = null,Object? noResponseMembers = null,}) {
  return _then(ScheduleResponsesModel(
responseDeadlineAt: freezed == responseDeadlineAt ? _self.responseDeadlineAt : responseDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,myStatus: freezed == myStatus ? _self.myStatus : myStatus // ignore: cast_nullable_to_non_nullable
as String?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as ScheduleResponseSummaryModel,attendingMembers: null == attendingMembers ? _self.attendingMembers : attendingMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondentModel>,notAttendingMembers: null == notAttendingMembers ? _self.notAttendingMembers : notAttendingMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondentModel>,undecidedMembers: null == undecidedMembers ? _self.undecidedMembers : undecidedMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondentModel>,noResponseMembers: null == noResponseMembers ? _self.noResponseMembers : noResponseMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondentModel>,
  ));
}
/// Create a copy of ScheduleResponsesModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScheduleResponseSummaryModelCopyWith<$Res> get summary {
  
  return $ScheduleResponseSummaryModelCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [ScheduleResponsesModel].
extension ScheduleResponsesModelPatterns on ScheduleResponsesModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleResponsesModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleResponsesModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleResponsesModel value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleResponsesModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleResponsesModel value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleResponsesModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime? responseDeadlineAt,  String? myStatus,  ScheduleResponseSummaryModel summary,  List<ScheduleRespondentModel> attendingMembers,  List<ScheduleRespondentModel> notAttendingMembers,  List<ScheduleRespondentModel> undecidedMembers,  List<ScheduleRespondentModel> noResponseMembers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleResponsesModel() when $default != null:
return $default(_that.responseDeadlineAt,_that.myStatus,_that.summary,_that.attendingMembers,_that.notAttendingMembers,_that.undecidedMembers,_that.noResponseMembers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime? responseDeadlineAt,  String? myStatus,  ScheduleResponseSummaryModel summary,  List<ScheduleRespondentModel> attendingMembers,  List<ScheduleRespondentModel> notAttendingMembers,  List<ScheduleRespondentModel> undecidedMembers,  List<ScheduleRespondentModel> noResponseMembers)  $default,) {final _that = this;
switch (_that) {
case _ScheduleResponsesModel():
return $default(_that.responseDeadlineAt,_that.myStatus,_that.summary,_that.attendingMembers,_that.notAttendingMembers,_that.undecidedMembers,_that.noResponseMembers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime? responseDeadlineAt,  String? myStatus,  ScheduleResponseSummaryModel summary,  List<ScheduleRespondentModel> attendingMembers,  List<ScheduleRespondentModel> notAttendingMembers,  List<ScheduleRespondentModel> undecidedMembers,  List<ScheduleRespondentModel> noResponseMembers)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleResponsesModel() when $default != null:
return $default(_that.responseDeadlineAt,_that.myStatus,_that.summary,_that.attendingMembers,_that.notAttendingMembers,_that.undecidedMembers,_that.noResponseMembers);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScheduleResponsesModel implements ScheduleResponsesModel {
  const _ScheduleResponsesModel({this.responseDeadlineAt, this.myStatus, required this.summary, required  List<ScheduleRespondentModel> attendingMembers, required  List<ScheduleRespondentModel> notAttendingMembers, required  List<ScheduleRespondentModel> undecidedMembers, required  List<ScheduleRespondentModel> noResponseMembers}): _attendingMembers = attendingMembers,_notAttendingMembers = notAttendingMembers,_undecidedMembers = undecidedMembers,_noResponseMembers = noResponseMembers;
  factory _ScheduleResponsesModel.fromJson(Map<String, dynamic> json) => _$ScheduleResponsesModelFromJson(json);

/// 실제로 적용되는 응답 마감. 시작 일시가 없는 투표 중 일정은 null 입니다.
@override final  DateTime? responseDeadlineAt;
/// 내 응답 ATTENDING · NOT_ATTENDING · UNDECIDED. 응답하지 않았으면 null 입니다.
@override final  String? myStatus;
@override final  ScheduleResponseSummaryModel summary;
 final  List<ScheduleRespondentModel> _attendingMembers;
@override List<ScheduleRespondentModel> get attendingMembers {
  if (_attendingMembers is EqualUnmodifiableListView) return _attendingMembers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attendingMembers);
}

 final  List<ScheduleRespondentModel> _notAttendingMembers;
@override List<ScheduleRespondentModel> get notAttendingMembers {
  if (_notAttendingMembers is EqualUnmodifiableListView) return _notAttendingMembers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notAttendingMembers);
}

 final  List<ScheduleRespondentModel> _undecidedMembers;
@override List<ScheduleRespondentModel> get undecidedMembers {
  if (_undecidedMembers is EqualUnmodifiableListView) return _undecidedMembers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_undecidedMembers);
}

 final  List<ScheduleRespondentModel> _noResponseMembers;
@override List<ScheduleRespondentModel> get noResponseMembers {
  if (_noResponseMembers is EqualUnmodifiableListView) return _noResponseMembers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_noResponseMembers);
}


/// Create a copy of ScheduleResponsesModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleResponsesModelCopyWith<_ScheduleResponsesModel> get copyWith => __$ScheduleResponsesModelCopyWithImpl<_ScheduleResponsesModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScheduleResponsesModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleResponsesModel&&(identical(other.responseDeadlineAt, responseDeadlineAt) || other.responseDeadlineAt == responseDeadlineAt)&&(identical(other.myStatus, myStatus) || other.myStatus == myStatus)&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other._attendingMembers, _attendingMembers)&&const DeepCollectionEquality().equals(other._notAttendingMembers, _notAttendingMembers)&&const DeepCollectionEquality().equals(other._undecidedMembers, _undecidedMembers)&&const DeepCollectionEquality().equals(other._noResponseMembers, _noResponseMembers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,responseDeadlineAt,myStatus,summary,const DeepCollectionEquality().hash(_attendingMembers),const DeepCollectionEquality().hash(_notAttendingMembers),const DeepCollectionEquality().hash(_undecidedMembers),const DeepCollectionEquality().hash(_noResponseMembers));

@override
String toString() {
  return 'ScheduleResponsesModel(responseDeadlineAt: $responseDeadlineAt, myStatus: $myStatus, summary: $summary, attendingMembers: $attendingMembers, notAttendingMembers: $notAttendingMembers, undecidedMembers: $undecidedMembers, noResponseMembers: $noResponseMembers)';
}


}

/// @nodoc
abstract mixin class _$ScheduleResponsesModelCopyWith<$Res> implements $ScheduleResponsesModelCopyWith<$Res> {
  factory _$ScheduleResponsesModelCopyWith(_ScheduleResponsesModel value, $Res Function(_ScheduleResponsesModel) _then) = __$ScheduleResponsesModelCopyWithImpl;
@override @useResult
$Res call({
 DateTime? responseDeadlineAt, String? myStatus, ScheduleResponseSummaryModel summary, List<ScheduleRespondentModel> attendingMembers, List<ScheduleRespondentModel> notAttendingMembers, List<ScheduleRespondentModel> undecidedMembers, List<ScheduleRespondentModel> noResponseMembers
});


@override $ScheduleResponseSummaryModelCopyWith<$Res> get summary;

}
/// @nodoc
class __$ScheduleResponsesModelCopyWithImpl<$Res>
    implements _$ScheduleResponsesModelCopyWith<$Res> {
  __$ScheduleResponsesModelCopyWithImpl(this._self, this._then);

  final _ScheduleResponsesModel _self;
  final $Res Function(_ScheduleResponsesModel) _then;

/// Create a copy of ScheduleResponsesModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? responseDeadlineAt = freezed,Object? myStatus = freezed,Object? summary = null,Object? attendingMembers = null,Object? notAttendingMembers = null,Object? undecidedMembers = null,Object? noResponseMembers = null,}) {
  return _then(_ScheduleResponsesModel(
responseDeadlineAt: freezed == responseDeadlineAt ? _self.responseDeadlineAt : responseDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,myStatus: freezed == myStatus ? _self.myStatus : myStatus // ignore: cast_nullable_to_non_nullable
as String?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as ScheduleResponseSummaryModel,attendingMembers: null == attendingMembers ? _self._attendingMembers : attendingMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondentModel>,notAttendingMembers: null == notAttendingMembers ? _self._notAttendingMembers : notAttendingMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondentModel>,undecidedMembers: null == undecidedMembers ? _self._undecidedMembers : undecidedMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondentModel>,noResponseMembers: null == noResponseMembers ? _self._noResponseMembers : noResponseMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondentModel>,
  ));
}

/// Create a copy of ScheduleResponsesModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScheduleResponseSummaryModelCopyWith<$Res> get summary {
  
  return $ScheduleResponseSummaryModelCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

// dart format on
