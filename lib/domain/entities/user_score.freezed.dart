// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_score.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$UserScore {
  String get userId => throw _privateConstructorUsedError;
  String get userName => throw _privateConstructorUsedError;
  int get totalPoints => throw _privateConstructorUsedError;
  int get level => throw _privateConstructorUsedError;
  int get pricesSubmitted => throw _privateConstructorUsedError;
  int get productsAdded => throw _privateConstructorUsedError;
  int get listsCreated => throw _privateConstructorUsedError;
  List<UserBadge> get badges => throw _privateConstructorUsedError;

  /// Create a copy of UserScore
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserScoreCopyWith<UserScore> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserScoreCopyWith<$Res> {
  factory $UserScoreCopyWith(UserScore value, $Res Function(UserScore) then) =
      _$UserScoreCopyWithImpl<$Res, UserScore>;
  @useResult
  $Res call(
      {String userId,
      String userName,
      int totalPoints,
      int level,
      int pricesSubmitted,
      int productsAdded,
      int listsCreated,
      List<UserBadge> badges});
}

/// @nodoc
class _$UserScoreCopyWithImpl<$Res, $Val extends UserScore>
    implements $UserScoreCopyWith<$Res> {
  _$UserScoreCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserScore
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? userName = null,
    Object? totalPoints = null,
    Object? level = null,
    Object? pricesSubmitted = null,
    Object? productsAdded = null,
    Object? listsCreated = null,
    Object? badges = null,
  }) {
    return _then(_value.copyWith(
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      userName: null == userName
          ? _value.userName
          : userName // ignore: cast_nullable_to_non_nullable
              as String,
      totalPoints: null == totalPoints
          ? _value.totalPoints
          : totalPoints // ignore: cast_nullable_to_non_nullable
              as int,
      level: null == level
          ? _value.level
          : level // ignore: cast_nullable_to_non_nullable
              as int,
      pricesSubmitted: null == pricesSubmitted
          ? _value.pricesSubmitted
          : pricesSubmitted // ignore: cast_nullable_to_non_nullable
              as int,
      productsAdded: null == productsAdded
          ? _value.productsAdded
          : productsAdded // ignore: cast_nullable_to_non_nullable
              as int,
      listsCreated: null == listsCreated
          ? _value.listsCreated
          : listsCreated // ignore: cast_nullable_to_non_nullable
              as int,
      badges: null == badges
          ? _value.badges
          : badges // ignore: cast_nullable_to_non_nullable
              as List<UserBadge>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserScoreImplCopyWith<$Res>
    implements $UserScoreCopyWith<$Res> {
  factory _$$UserScoreImplCopyWith(
          _$UserScoreImpl value, $Res Function(_$UserScoreImpl) then) =
      __$$UserScoreImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String userId,
      String userName,
      int totalPoints,
      int level,
      int pricesSubmitted,
      int productsAdded,
      int listsCreated,
      List<UserBadge> badges});
}

/// @nodoc
class __$$UserScoreImplCopyWithImpl<$Res>
    extends _$UserScoreCopyWithImpl<$Res, _$UserScoreImpl>
    implements _$$UserScoreImplCopyWith<$Res> {
  __$$UserScoreImplCopyWithImpl(
      _$UserScoreImpl _value, $Res Function(_$UserScoreImpl) _then)
      : super(_value, _then);

  /// Create a copy of UserScore
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? userName = null,
    Object? totalPoints = null,
    Object? level = null,
    Object? pricesSubmitted = null,
    Object? productsAdded = null,
    Object? listsCreated = null,
    Object? badges = null,
  }) {
    return _then(_$UserScoreImpl(
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      userName: null == userName
          ? _value.userName
          : userName // ignore: cast_nullable_to_non_nullable
              as String,
      totalPoints: null == totalPoints
          ? _value.totalPoints
          : totalPoints // ignore: cast_nullable_to_non_nullable
              as int,
      level: null == level
          ? _value.level
          : level // ignore: cast_nullable_to_non_nullable
              as int,
      pricesSubmitted: null == pricesSubmitted
          ? _value.pricesSubmitted
          : pricesSubmitted // ignore: cast_nullable_to_non_nullable
              as int,
      productsAdded: null == productsAdded
          ? _value.productsAdded
          : productsAdded // ignore: cast_nullable_to_non_nullable
              as int,
      listsCreated: null == listsCreated
          ? _value.listsCreated
          : listsCreated // ignore: cast_nullable_to_non_nullable
              as int,
      badges: null == badges
          ? _value._badges
          : badges // ignore: cast_nullable_to_non_nullable
              as List<UserBadge>,
    ));
  }
}

/// @nodoc

class _$UserScoreImpl implements _UserScore {
  const _$UserScoreImpl(
      {required this.userId,
      required this.userName,
      required this.totalPoints,
      required this.level,
      required this.pricesSubmitted,
      required this.productsAdded,
      required this.listsCreated,
      required final List<UserBadge> badges})
      : _badges = badges;

  @override
  final String userId;
  @override
  final String userName;
  @override
  final int totalPoints;
  @override
  final int level;
  @override
  final int pricesSubmitted;
  @override
  final int productsAdded;
  @override
  final int listsCreated;
  final List<UserBadge> _badges;
  @override
  List<UserBadge> get badges {
    if (_badges is EqualUnmodifiableListView) return _badges;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_badges);
  }

  @override
  String toString() {
    return 'UserScore(userId: $userId, userName: $userName, totalPoints: $totalPoints, level: $level, pricesSubmitted: $pricesSubmitted, productsAdded: $productsAdded, listsCreated: $listsCreated, badges: $badges)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserScoreImpl &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.userName, userName) ||
                other.userName == userName) &&
            (identical(other.totalPoints, totalPoints) ||
                other.totalPoints == totalPoints) &&
            (identical(other.level, level) || other.level == level) &&
            (identical(other.pricesSubmitted, pricesSubmitted) ||
                other.pricesSubmitted == pricesSubmitted) &&
            (identical(other.productsAdded, productsAdded) ||
                other.productsAdded == productsAdded) &&
            (identical(other.listsCreated, listsCreated) ||
                other.listsCreated == listsCreated) &&
            const DeepCollectionEquality().equals(other._badges, _badges));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      userId,
      userName,
      totalPoints,
      level,
      pricesSubmitted,
      productsAdded,
      listsCreated,
      const DeepCollectionEquality().hash(_badges));

  /// Create a copy of UserScore
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserScoreImplCopyWith<_$UserScoreImpl> get copyWith =>
      __$$UserScoreImplCopyWithImpl<_$UserScoreImpl>(this, _$identity);
}

abstract class _UserScore implements UserScore {
  const factory _UserScore(
      {required final String userId,
      required final String userName,
      required final int totalPoints,
      required final int level,
      required final int pricesSubmitted,
      required final int productsAdded,
      required final int listsCreated,
      required final List<UserBadge> badges}) = _$UserScoreImpl;

  @override
  String get userId;
  @override
  String get userName;
  @override
  int get totalPoints;
  @override
  int get level;
  @override
  int get pricesSubmitted;
  @override
  int get productsAdded;
  @override
  int get listsCreated;
  @override
  List<UserBadge> get badges;

  /// Create a copy of UserScore
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserScoreImplCopyWith<_$UserScoreImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$UserBadge {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get icon => throw _privateConstructorUsedError;
  int get requiredPoints => throw _privateConstructorUsedError;
  DateTime get earnedAt => throw _privateConstructorUsedError;

  /// Create a copy of UserBadge
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserBadgeCopyWith<UserBadge> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserBadgeCopyWith<$Res> {
  factory $UserBadgeCopyWith(UserBadge value, $Res Function(UserBadge) then) =
      _$UserBadgeCopyWithImpl<$Res, UserBadge>;
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      String icon,
      int requiredPoints,
      DateTime earnedAt});
}

/// @nodoc
class _$UserBadgeCopyWithImpl<$Res, $Val extends UserBadge>
    implements $UserBadgeCopyWith<$Res> {
  _$UserBadgeCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserBadge
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? icon = null,
    Object? requiredPoints = null,
    Object? earnedAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      icon: null == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String,
      requiredPoints: null == requiredPoints
          ? _value.requiredPoints
          : requiredPoints // ignore: cast_nullable_to_non_nullable
              as int,
      earnedAt: null == earnedAt
          ? _value.earnedAt
          : earnedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserBadgeImplCopyWith<$Res>
    implements $UserBadgeCopyWith<$Res> {
  factory _$$UserBadgeImplCopyWith(
          _$UserBadgeImpl value, $Res Function(_$UserBadgeImpl) then) =
      __$$UserBadgeImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      String icon,
      int requiredPoints,
      DateTime earnedAt});
}

/// @nodoc
class __$$UserBadgeImplCopyWithImpl<$Res>
    extends _$UserBadgeCopyWithImpl<$Res, _$UserBadgeImpl>
    implements _$$UserBadgeImplCopyWith<$Res> {
  __$$UserBadgeImplCopyWithImpl(
      _$UserBadgeImpl _value, $Res Function(_$UserBadgeImpl) _then)
      : super(_value, _then);

  /// Create a copy of UserBadge
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? icon = null,
    Object? requiredPoints = null,
    Object? earnedAt = null,
  }) {
    return _then(_$UserBadgeImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      icon: null == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String,
      requiredPoints: null == requiredPoints
          ? _value.requiredPoints
          : requiredPoints // ignore: cast_nullable_to_non_nullable
              as int,
      earnedAt: null == earnedAt
          ? _value.earnedAt
          : earnedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$UserBadgeImpl implements _UserBadge {
  const _$UserBadgeImpl(
      {required this.id,
      required this.name,
      required this.description,
      required this.icon,
      required this.requiredPoints,
      required this.earnedAt});

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final String icon;
  @override
  final int requiredPoints;
  @override
  final DateTime earnedAt;

  @override
  String toString() {
    return 'UserBadge(id: $id, name: $name, description: $description, icon: $icon, requiredPoints: $requiredPoints, earnedAt: $earnedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserBadgeImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.icon, icon) || other.icon == icon) &&
            (identical(other.requiredPoints, requiredPoints) ||
                other.requiredPoints == requiredPoints) &&
            (identical(other.earnedAt, earnedAt) ||
                other.earnedAt == earnedAt));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, id, name, description, icon, requiredPoints, earnedAt);

  /// Create a copy of UserBadge
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserBadgeImplCopyWith<_$UserBadgeImpl> get copyWith =>
      __$$UserBadgeImplCopyWithImpl<_$UserBadgeImpl>(this, _$identity);
}

abstract class _UserBadge implements UserBadge {
  const factory _UserBadge(
      {required final String id,
      required final String name,
      required final String description,
      required final String icon,
      required final int requiredPoints,
      required final DateTime earnedAt}) = _$UserBadgeImpl;

  @override
  String get id;
  @override
  String get name;
  @override
  String get description;
  @override
  String get icon;
  @override
  int get requiredPoints;
  @override
  DateTime get earnedAt;

  /// Create a copy of UserBadge
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserBadgeImplCopyWith<_$UserBadgeImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
