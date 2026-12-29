// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'schedule_responses.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScheduleResponses {

 DateTime? get responseDeadlineAt; ScheduleResponseStatus? get myStatus; ScheduleResponseSummary get summary; List<ScheduleRespondent> get attendingMembers; List<ScheduleRespondent> get notAttendingMembers; List<ScheduleRespondent> get undecidedMembers; List<ScheduleRespondent> get noResponseMembers;
/// Create a copy of ScheduleResponses
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleResponsesCopyWith<ScheduleResponses> get copyWith => _$ScheduleResponsesCopyWithImpl<ScheduleResponses>(this as ScheduleResponses, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleResponses&&(identical(other.responseDeadlineAt, responseDeadlineAt) || other.responseDeadlineAt == responseDeadlineAt)&&(identical(other.myStatus, myStatus) || other.myStatus == myStatus)&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.attendingMembers, attendingMembers)&&const DeepCollectionEquality().equals(other.notAttendingMembers, notAttendingMembers)&&const DeepCollectionEquality().equals(other.undecidedMembers, undecidedMembers)&&const DeepCollectionEquality().equals(other.noResponseMembers, noResponseMembers));
}


@override
int get hashCode => Object.hash(runtimeType,responseDeadlineAt,myStatus,summary,const DeepCollectionEquality().hash(attendingMembers),const DeepCollectionEquality().hash(notAttendingMembers),const DeepCollectionEquality().hash(undecidedMembers),const DeepCollectionEquality().hash(noResponseMembers));

@override
String toString() {
  return 'ScheduleResponses(responseDeadlineAt: $responseDeadlineAt, myStatus: $myStatus, summary: $summary, attendingMembers: $attendingMembers, notAttendingMembers: $notAttendingMembers, undecidedMembers: $undecidedMembers, noResponseMembers: $noResponseMembers)';
}


}

/// @nodoc
abstract mixin class $ScheduleResponsesCopyWith<$Res>  {
  factory $ScheduleResponsesCopyWith(ScheduleResponses value, $Res Function(ScheduleResponses) _then) = _$ScheduleResponsesCopyWithImpl;
@useResult
$Res call({
 DateTime? responseDeadlineAt, ScheduleResponseStatus? myStatus, ScheduleResponseSummary summary, List<ScheduleRespondent> attendingMembers, List<ScheduleRespondent> notAttendingMembers, List<ScheduleRespondent> undecidedMembers, List<ScheduleRespondent> noResponseMembers
});


$ScheduleResponseSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$ScheduleResponsesCopyWithImpl<$Res>
    implements $ScheduleResponsesCopyWith<$Res> {
  _$ScheduleResponsesCopyWithImpl(this._self, this._then);

  final ScheduleResponses _self;
  final $Res Function(ScheduleResponses) _then;

/// Create a copy of ScheduleResponses
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? responseDeadlineAt = freezed,Object? myStatus = freezed,Object? summary = null,Object? attendingMembers = null,Object? notAttendingMembers = null,Object? undecidedMembers = null,Object? noResponseMembers = null,}) {
  return _then(ScheduleResponses(
responseDeadlineAt: freezed == responseDeadlineAt ? _self.responseDeadlineAt : responseDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,myStatus: freezed == myStatus ? _self.myStatus : myStatus // ignore: cast_nullable_to_non_nullable
as ScheduleResponseStatus?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as ScheduleResponseSummary,attendingMembers: null == attendingMembers ? _self.attendingMembers : attendingMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondent>,notAttendingMembers: null == notAttendingMembers ? _self.notAttendingMembers : notAttendingMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondent>,undecidedMembers: null == undecidedMembers ? _self.undecidedMembers : undecidedMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondent>,noResponseMembers: null == noResponseMembers ? _self.noResponseMembers : noResponseMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondent>,
  ));
}
/// Create a copy of ScheduleResponses
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScheduleResponseSummaryCopyWith<$Res> get summary {
  
  return $ScheduleResponseSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [ScheduleResponses].
extension ScheduleResponsesPatterns on ScheduleResponses {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleResponses value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleResponses() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleResponses value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleResponses():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleResponses value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleResponses() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime? responseDeadlineAt,  ScheduleResponseStatus? myStatus,  ScheduleResponseSummary summary,  List<ScheduleRespondent> attendingMembers,  List<ScheduleRespondent> notAttendingMembers,  List<ScheduleRespondent> undecidedMembers,  List<ScheduleRespondent> noResponseMembers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleResponses() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime? responseDeadlineAt,  ScheduleResponseStatus? myStatus,  ScheduleResponseSummary summary,  List<ScheduleRespondent> attendingMembers,  List<ScheduleRespondent> notAttendingMembers,  List<ScheduleRespondent> undecidedMembers,  List<ScheduleRespondent> noResponseMembers)  $default,) {final _that = this;
switch (_that) {
case _ScheduleResponses():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime? responseDeadlineAt,  ScheduleResponseStatus? myStatus,  ScheduleResponseSummary summary,  List<ScheduleRespondent> attendingMembers,  List<ScheduleRespondent> notAttendingMembers,  List<ScheduleRespondent> undecidedMembers,  List<ScheduleRespondent> noResponseMembers)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleResponses() when $default != null:
return $default(_that.responseDeadlineAt,_that.myStatus,_that.summary,_that.attendingMembers,_that.notAttendingMembers,_that.undecidedMembers,_that.noResponseMembers);case _:
  return null;

}
}

}

/// @nodoc


class _ScheduleResponses implements ScheduleResponses {
  const _ScheduleResponses({this.responseDeadlineAt, this.myStatus, required this.summary, required  List<ScheduleRespondent> attendingMembers, required  List<ScheduleRespondent> notAttendingMembers, required  List<ScheduleRespondent> undecidedMembers, required  List<ScheduleRespondent> noResponseMembers}): _attendingMembers = attendingMembers,_notAttendingMembers = notAttendingMembers,_undecidedMembers = undecidedMembers,_noResponseMembers = noResponseMembers;
  

@override final  DateTime? responseDeadlineAt;
@override final  ScheduleResponseStatus? myStatus;
@override final  ScheduleResponseSummary summary;
 final  List<ScheduleRespondent> _attendingMembers;
@override List<ScheduleRespondent> get attendingMembers {
  if (_attendingMembers is EqualUnmodifiableListView) return _attendingMembers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attendingMembers);
}

 final  List<ScheduleRespondent> _notAttendingMembers;
@override List<ScheduleRespondent> get notAttendingMembers {
  if (_notAttendingMembers is EqualUnmodifiableListView) return _notAttendingMembers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notAttendingMembers);
}

 final  List<ScheduleRespondent> _undecidedMembers;
@override List<ScheduleRespondent> get undecidedMembers {
  if (_undecidedMembers is EqualUnmodifiableListView) return _undecidedMembers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_undecidedMembers);
}

 final  List<ScheduleRespondent> _noResponseMembers;
@override List<ScheduleRespondent> get noResponseMembers {
  if (_noResponseMembers is EqualUnmodifiableListView) return _noResponseMembers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_noResponseMembers);
}


/// Create a copy of ScheduleResponses
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleResponsesCopyWith<_ScheduleResponses> get copyWith => __$ScheduleResponsesCopyWithImpl<_ScheduleResponses>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleResponses&&(identical(other.responseDeadlineAt, responseDeadlineAt) || other.responseDeadlineAt == responseDeadlineAt)&&(identical(other.myStatus, myStatus) || other.myStatus == myStatus)&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other._attendingMembers, _attendingMembers)&&const DeepCollectionEquality().equals(other._notAttendingMembers, _notAttendingMembers)&&const DeepCollectionEquality().equals(other._undecidedMembers, _undecidedMembers)&&const DeepCollectionEquality().equals(other._noResponseMembers, _noResponseMembers));
}


@override
int get hashCode => Object.hash(runtimeType,responseDeadlineAt,myStatus,summary,const DeepCollectionEquality().hash(_attendingMembers),const DeepCollectionEquality().hash(_notAttendingMembers),const DeepCollectionEquality().hash(_undecidedMembers),const DeepCollectionEquality().hash(_noResponseMembers));

@override
String toString() {
  return 'ScheduleResponses(responseDeadlineAt: $responseDeadlineAt, myStatus: $myStatus, summary: $summary, attendingMembers: $attendingMembers, notAttendingMembers: $notAttendingMembers, undecidedMembers: $undecidedMembers, noResponseMembers: $noResponseMembers)';
}


}

/// @nodoc
abstract mixin class _$ScheduleResponsesCopyWith<$Res> implements $ScheduleResponsesCopyWith<$Res> {
  factory _$ScheduleResponsesCopyWith(_ScheduleResponses value, $Res Function(_ScheduleResponses) _then) = __$ScheduleResponsesCopyWithImpl;
@override @useResult
$Res call({
 DateTime? responseDeadlineAt, ScheduleResponseStatus? myStatus, ScheduleResponseSummary summary, List<ScheduleRespondent> attendingMembers, List<ScheduleRespondent> notAttendingMembers, List<ScheduleRespondent> undecidedMembers, List<ScheduleRespondent> noResponseMembers
});


@override $ScheduleResponseSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class __$ScheduleResponsesCopyWithImpl<$Res>
    implements _$ScheduleResponsesCopyWith<$Res> {
  __$ScheduleResponsesCopyWithImpl(this._self, this._then);

  final _ScheduleResponses _self;
  final $Res Function(_ScheduleResponses) _then;

/// Create a copy of ScheduleResponses
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? responseDeadlineAt = freezed,Object? myStatus = freezed,Object? summary = null,Object? attendingMembers = null,Object? notAttendingMembers = null,Object? undecidedMembers = null,Object? noResponseMembers = null,}) {
  return _then(_ScheduleResponses(
responseDeadlineAt: freezed == responseDeadlineAt ? _self.responseDeadlineAt : responseDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,myStatus: freezed == myStatus ? _self.myStatus : myStatus // ignore: cast_nullable_to_non_nullable
as ScheduleResponseStatus?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as ScheduleResponseSummary,attendingMembers: null == attendingMembers ? _self._attendingMembers : attendingMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondent>,notAttendingMembers: null == notAttendingMembers ? _self._notAttendingMembers : notAttendingMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondent>,undecidedMembers: null == undecidedMembers ? _self._undecidedMembers : undecidedMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondent>,noResponseMembers: null == noResponseMembers ? _self._noResponseMembers : noResponseMembers // ignore: cast_nullable_to_non_nullable
as List<ScheduleRespondent>,
  ));
}

/// Create a copy of ScheduleResponses
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScheduleResponseSummaryCopyWith<$Res> get summary {
  
  return $ScheduleResponseSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

// dart format on
