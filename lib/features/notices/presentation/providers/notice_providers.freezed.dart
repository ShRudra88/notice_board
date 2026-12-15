// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_providers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$RollbackEvent {
  String get noticeId => throw _privateConstructorUsedError;
  RollbackAction get action => throw _privateConstructorUsedError;
  int get timestamp => throw _privateConstructorUsedError;

  /// Create a copy of RollbackEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RollbackEventCopyWith<RollbackEvent> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RollbackEventCopyWith<$Res> {
  factory $RollbackEventCopyWith(
          RollbackEvent value, $Res Function(RollbackEvent) then) =
      _$RollbackEventCopyWithImpl<$Res, RollbackEvent>;
  @useResult
  $Res call({String noticeId, RollbackAction action, int timestamp});
}

/// @nodoc
class _$RollbackEventCopyWithImpl<$Res, $Val extends RollbackEvent>
    implements $RollbackEventCopyWith<$Res> {
  _$RollbackEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RollbackEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? noticeId = null,
    Object? action = null,
    Object? timestamp = null,
  }) {
    return _then(_value.copyWith(
      noticeId: null == noticeId
          ? _value.noticeId
          : noticeId // ignore: cast_nullable_to_non_nullable
              as String,
      action: null == action
          ? _value.action
          : action // ignore: cast_nullable_to_non_nullable
              as RollbackAction,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RollbackEventImplCopyWith<$Res>
    implements $RollbackEventCopyWith<$Res> {
  factory _$$RollbackEventImplCopyWith(
          _$RollbackEventImpl value, $Res Function(_$RollbackEventImpl) then) =
      __$$RollbackEventImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String noticeId, RollbackAction action, int timestamp});
}

/// @nodoc
class __$$RollbackEventImplCopyWithImpl<$Res>
    extends _$RollbackEventCopyWithImpl<$Res, _$RollbackEventImpl>
    implements _$$RollbackEventImplCopyWith<$Res> {
  __$$RollbackEventImplCopyWithImpl(
      _$RollbackEventImpl _value, $Res Function(_$RollbackEventImpl) _then)
      : super(_value, _then);

  /// Create a copy of RollbackEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? noticeId = null,
    Object? action = null,
    Object? timestamp = null,
  }) {
    return _then(_$RollbackEventImpl(
      noticeId: null == noticeId
          ? _value.noticeId
          : noticeId // ignore: cast_nullable_to_non_nullable
              as String,
      action: null == action
          ? _value.action
          : action // ignore: cast_nullable_to_non_nullable
              as RollbackAction,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$RollbackEventImpl implements _RollbackEvent {
  const _$RollbackEventImpl(
      {required this.noticeId, required this.action, required this.timestamp});

  @override
  final String noticeId;
  @override
  final RollbackAction action;
  @override
  final int timestamp;

  @override
  String toString() {
    return 'RollbackEvent(noticeId: $noticeId, action: $action, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RollbackEventImpl &&
            (identical(other.noticeId, noticeId) ||
                other.noticeId == noticeId) &&
            (identical(other.action, action) || other.action == action) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp));
  }

  @override
  int get hashCode => Object.hash(runtimeType, noticeId, action, timestamp);

  /// Create a copy of RollbackEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RollbackEventImplCopyWith<_$RollbackEventImpl> get copyWith =>
      __$$RollbackEventImplCopyWithImpl<_$RollbackEventImpl>(this, _$identity);
}

abstract class _RollbackEvent implements RollbackEvent {
  const factory _RollbackEvent(
      {required final String noticeId,
      required final RollbackAction action,
      required final int timestamp}) = _$RollbackEventImpl;

  @override
  String get noticeId;
  @override
  RollbackAction get action;
  @override
  int get timestamp;

  /// Create a copy of RollbackEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RollbackEventImplCopyWith<_$RollbackEventImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
