// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_score_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

UserScoreModel _$UserScoreModelFromJson(Map<String, dynamic> json) {
  return _UserScoreModel.fromJson(json);
}

/// @nodoc
mixin _$UserScoreModel {
  @JsonKey(name: 'user_id')
  String get userId => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_name')
  String get userName => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_points')
  int get totalPoints => throw _privateConstructorUsedError;
  int get level => throw _privateConstructorUsedError;
  @JsonKey(name: 'prices_submitted')
  int get pricesSubmitted => throw _privateConstructorUsedError;
  @JsonKey(name: 'products_added')
  int get productsAdded => throw _privateConstructorUsedError;
  @JsonKey(name: 'lists_created')
  int get listsCreated => throw _privateConstructorUsedError;
  List<UserBadgeModel> get badges => throw _privateConstructorUsedError;

  /// Serializes this UserScoreModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserScoreModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserScoreModelCopyWith<UserScoreModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserScoreModelCopyWith<$Res> {
  factory $UserScoreModelCopyWith(
          UserScoreModel value, $Res Function(UserScoreModel) then) =
      _$UserScoreModelCopyWithImpl<$Res, UserScoreModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'user_id') String userId,
      @JsonKey(name: 'user_name') String userName,
      @JsonKey(name: 'total_points') int totalPoints,
      int level,
      @JsonKey(name: 'prices_submitted') int pricesSubmitted,
      @JsonKey(name: 'products_added') int productsAdded,
      @JsonKey(name: 'lists_created') int listsCreated,
      List<UserBadgeModel> badges});
}

/// @nodoc
class _$UserScoreModelCopyWithImpl<$Res, $Val extends UserScoreModel>
    implements $UserScoreModelCopyWith<$Res> {
  _$UserScoreModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserScoreModel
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
              as List<UserBadgeModel>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserScoreModelImplCopyWith<$Res>
    implements $UserScoreModelCopyWith<$Res> {
  factory _$$UserScoreModelImplCopyWith(_$UserScoreModelImpl value,
          $Res Function(_$UserScoreModelImpl) then) =
      __$$UserScoreModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'user_id') String userId,
      @JsonKey(name: 'user_name') String userName,
      @JsonKey(name: 'total_points') int totalPoints,
      int level,
      @JsonKey(name: 'prices_submitted') int pricesSubmitted,
      @JsonKey(name: 'products_added') int productsAdded,
      @JsonKey(name: 'lists_created') int listsCreated,
      List<UserBadgeModel> badges});
}

/// @nodoc
class __$$UserScoreModelImplCopyWithImpl<$Res>
    extends _$UserScoreModelCopyWithImpl<$Res, _$UserScoreModelImpl>
    implements _$$UserScoreModelImplCopyWith<$Res> {
  __$$UserScoreModelImplCopyWithImpl(
      _$UserScoreModelImpl _value, $Res Function(_$UserScoreModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of UserScoreModel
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
    return _then(_$UserScoreModelImpl(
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
              as List<UserBadgeModel>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UserScoreModelImpl implements _UserScoreModel {
  const _$UserScoreModelImpl(
      {@JsonKey(name: 'user_id') required this.userId,
      @JsonKey(name: 'user_name') required this.userName,
      @JsonKey(name: 'total_points') required this.totalPoints,
      required this.level,
      @JsonKey(name: 'prices_submitted') required this.pricesSubmitted,
      @JsonKey(name: 'products_added') required this.productsAdded,
      @JsonKey(name: 'lists_created') required this.listsCreated,
      final List<UserBadgeModel> badges = const []})
      : _badges = badges;

  factory _$UserScoreModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserScoreModelImplFromJson(json);

  @override
  @JsonKey(name: 'user_id')
  final String userId;
  @override
  @JsonKey(name: 'user_name')
  final String userName;
  @override
  @JsonKey(name: 'total_points')
  final int totalPoints;
  @override
  final int level;
  @override
  @JsonKey(name: 'prices_submitted')
  final int pricesSubmitted;
  @override
  @JsonKey(name: 'products_added')
  final int productsAdded;
  @override
  @JsonKey(name: 'lists_created')
  final int listsCreated;
  final List<UserBadgeModel> _badges;
  @override
  @JsonKey()
  List<UserBadgeModel> get badges {
    if (_badges is EqualUnmodifiableListView) return _badges;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_badges);
  }

  @override
  String toString() {
    return 'UserScoreModel(userId: $userId, userName: $userName, totalPoints: $totalPoints, level: $level, pricesSubmitted: $pricesSubmitted, productsAdded: $productsAdded, listsCreated: $listsCreated, badges: $badges)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserScoreModelImpl &&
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

  @JsonKey(includeFromJson: false, includeToJson: false)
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

  /// Create a copy of UserScoreModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserScoreModelImplCopyWith<_$UserScoreModelImpl> get copyWith =>
      __$$UserScoreModelImplCopyWithImpl<_$UserScoreModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserScoreModelImplToJson(
      this,
    );
  }
}

abstract class _UserScoreModel implements UserScoreModel {
  const factory _UserScoreModel(
      {@JsonKey(name: 'user_id') required final String userId,
      @JsonKey(name: 'user_name') required final String userName,
      @JsonKey(name: 'total_points') required final int totalPoints,
      required final int level,
      @JsonKey(name: 'prices_submitted') required final int pricesSubmitted,
      @JsonKey(name: 'products_added') required final int productsAdded,
      @JsonKey(name: 'lists_created') required final int listsCreated,
      final List<UserBadgeModel> badges}) = _$UserScoreModelImpl;

  factory _UserScoreModel.fromJson(Map<String, dynamic> json) =
      _$UserScoreModelImpl.fromJson;

  @override
  @JsonKey(name: 'user_id')
  String get userId;
  @override
  @JsonKey(name: 'user_name')
  String get userName;
  @override
  @JsonKey(name: 'total_points')
  int get totalPoints;
  @override
  int get level;
  @override
  @JsonKey(name: 'prices_submitted')
  int get pricesSubmitted;
  @override
  @JsonKey(name: 'products_added')
  int get productsAdded;
  @override
  @JsonKey(name: 'lists_created')
  int get listsCreated;
  @override
  List<UserBadgeModel> get badges;

  /// Create a copy of UserScoreModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserScoreModelImplCopyWith<_$UserScoreModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

UserBadgeModel _$UserBadgeModelFromJson(Map<String, dynamic> json) {
  return _UserBadgeModel.fromJson(json);
}

/// @nodoc
mixin _$UserBadgeModel {
  UserBadgeInfoModel get badge => throw _privateConstructorUsedError;
  @JsonKey(name: 'earned_at')
  DateTime get earnedAt => throw _privateConstructorUsedError;

  /// Serializes this UserBadgeModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserBadgeModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserBadgeModelCopyWith<UserBadgeModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserBadgeModelCopyWith<$Res> {
  factory $UserBadgeModelCopyWith(
          UserBadgeModel value, $Res Function(UserBadgeModel) then) =
      _$UserBadgeModelCopyWithImpl<$Res, UserBadgeModel>;
  @useResult
  $Res call(
      {UserBadgeInfoModel badge,
      @JsonKey(name: 'earned_at') DateTime earnedAt});

  $UserBadgeInfoModelCopyWith<$Res> get badge;
}

/// @nodoc
class _$UserBadgeModelCopyWithImpl<$Res, $Val extends UserBadgeModel>
    implements $UserBadgeModelCopyWith<$Res> {
  _$UserBadgeModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserBadgeModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? badge = null,
    Object? earnedAt = null,
  }) {
    return _then(_value.copyWith(
      badge: null == badge
          ? _value.badge
          : badge // ignore: cast_nullable_to_non_nullable
              as UserBadgeInfoModel,
      earnedAt: null == earnedAt
          ? _value.earnedAt
          : earnedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }

  /// Create a copy of UserBadgeModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserBadgeInfoModelCopyWith<$Res> get badge {
    return $UserBadgeInfoModelCopyWith<$Res>(_value.badge, (value) {
      return _then(_value.copyWith(badge: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$UserBadgeModelImplCopyWith<$Res>
    implements $UserBadgeModelCopyWith<$Res> {
  factory _$$UserBadgeModelImplCopyWith(_$UserBadgeModelImpl value,
          $Res Function(_$UserBadgeModelImpl) then) =
      __$$UserBadgeModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {UserBadgeInfoModel badge,
      @JsonKey(name: 'earned_at') DateTime earnedAt});

  @override
  $UserBadgeInfoModelCopyWith<$Res> get badge;
}

/// @nodoc
class __$$UserBadgeModelImplCopyWithImpl<$Res>
    extends _$UserBadgeModelCopyWithImpl<$Res, _$UserBadgeModelImpl>
    implements _$$UserBadgeModelImplCopyWith<$Res> {
  __$$UserBadgeModelImplCopyWithImpl(
      _$UserBadgeModelImpl _value, $Res Function(_$UserBadgeModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of UserBadgeModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? badge = null,
    Object? earnedAt = null,
  }) {
    return _then(_$UserBadgeModelImpl(
      badge: null == badge
          ? _value.badge
          : badge // ignore: cast_nullable_to_non_nullable
              as UserBadgeInfoModel,
      earnedAt: null == earnedAt
          ? _value.earnedAt
          : earnedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UserBadgeModelImpl implements _UserBadgeModel {
  const _$UserBadgeModelImpl(
      {required this.badge,
      @JsonKey(name: 'earned_at') required this.earnedAt});

  factory _$UserBadgeModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserBadgeModelImplFromJson(json);

  @override
  final UserBadgeInfoModel badge;
  @override
  @JsonKey(name: 'earned_at')
  final DateTime earnedAt;

  @override
  String toString() {
    return 'UserBadgeModel(badge: $badge, earnedAt: $earnedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserBadgeModelImpl &&
            (identical(other.badge, badge) || other.badge == badge) &&
            (identical(other.earnedAt, earnedAt) ||
                other.earnedAt == earnedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, badge, earnedAt);

  /// Create a copy of UserBadgeModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserBadgeModelImplCopyWith<_$UserBadgeModelImpl> get copyWith =>
      __$$UserBadgeModelImplCopyWithImpl<_$UserBadgeModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserBadgeModelImplToJson(
      this,
    );
  }
}

abstract class _UserBadgeModel implements UserBadgeModel {
  const factory _UserBadgeModel(
          {required final UserBadgeInfoModel badge,
          @JsonKey(name: 'earned_at') required final DateTime earnedAt}) =
      _$UserBadgeModelImpl;

  factory _UserBadgeModel.fromJson(Map<String, dynamic> json) =
      _$UserBadgeModelImpl.fromJson;

  @override
  UserBadgeInfoModel get badge;
  @override
  @JsonKey(name: 'earned_at')
  DateTime get earnedAt;

  /// Create a copy of UserBadgeModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserBadgeModelImplCopyWith<_$UserBadgeModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

UserBadgeInfoModel _$UserBadgeInfoModelFromJson(Map<String, dynamic> json) {
  return _UserBadgeInfoModel.fromJson(json);
}

/// @nodoc
mixin _$UserBadgeInfoModel {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get icon => throw _privateConstructorUsedError;
  @JsonKey(name: 'required_points')
  int get requiredPoints => throw _privateConstructorUsedError;

  /// Serializes this UserBadgeInfoModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserBadgeInfoModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserBadgeInfoModelCopyWith<UserBadgeInfoModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserBadgeInfoModelCopyWith<$Res> {
  factory $UserBadgeInfoModelCopyWith(
          UserBadgeInfoModel value, $Res Function(UserBadgeInfoModel) then) =
      _$UserBadgeInfoModelCopyWithImpl<$Res, UserBadgeInfoModel>;
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      String icon,
      @JsonKey(name: 'required_points') int requiredPoints});
}

/// @nodoc
class _$UserBadgeInfoModelCopyWithImpl<$Res, $Val extends UserBadgeInfoModel>
    implements $UserBadgeInfoModelCopyWith<$Res> {
  _$UserBadgeInfoModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserBadgeInfoModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? icon = null,
    Object? requiredPoints = null,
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
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserBadgeInfoModelImplCopyWith<$Res>
    implements $UserBadgeInfoModelCopyWith<$Res> {
  factory _$$UserBadgeInfoModelImplCopyWith(_$UserBadgeInfoModelImpl value,
          $Res Function(_$UserBadgeInfoModelImpl) then) =
      __$$UserBadgeInfoModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      String icon,
      @JsonKey(name: 'required_points') int requiredPoints});
}

/// @nodoc
class __$$UserBadgeInfoModelImplCopyWithImpl<$Res>
    extends _$UserBadgeInfoModelCopyWithImpl<$Res, _$UserBadgeInfoModelImpl>
    implements _$$UserBadgeInfoModelImplCopyWith<$Res> {
  __$$UserBadgeInfoModelImplCopyWithImpl(_$UserBadgeInfoModelImpl _value,
      $Res Function(_$UserBadgeInfoModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of UserBadgeInfoModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? icon = null,
    Object? requiredPoints = null,
  }) {
    return _then(_$UserBadgeInfoModelImpl(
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
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UserBadgeInfoModelImpl implements _UserBadgeInfoModel {
  const _$UserBadgeInfoModelImpl(
      {required this.id,
      required this.name,
      required this.description,
      required this.icon,
      @JsonKey(name: 'required_points') required this.requiredPoints});

  factory _$UserBadgeInfoModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserBadgeInfoModelImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final String icon;
  @override
  @JsonKey(name: 'required_points')
  final int requiredPoints;

  @override
  String toString() {
    return 'UserBadgeInfoModel(id: $id, name: $name, description: $description, icon: $icon, requiredPoints: $requiredPoints)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserBadgeInfoModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.icon, icon) || other.icon == icon) &&
            (identical(other.requiredPoints, requiredPoints) ||
                other.requiredPoints == requiredPoints));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, name, description, icon, requiredPoints);

  /// Create a copy of UserBadgeInfoModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserBadgeInfoModelImplCopyWith<_$UserBadgeInfoModelImpl> get copyWith =>
      __$$UserBadgeInfoModelImplCopyWithImpl<_$UserBadgeInfoModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserBadgeInfoModelImplToJson(
      this,
    );
  }
}

abstract class _UserBadgeInfoModel implements UserBadgeInfoModel {
  const factory _UserBadgeInfoModel(
      {required final String id,
      required final String name,
      required final String description,
      required final String icon,
      @JsonKey(name: 'required_points')
      required final int requiredPoints}) = _$UserBadgeInfoModelImpl;

  factory _UserBadgeInfoModel.fromJson(Map<String, dynamic> json) =
      _$UserBadgeInfoModelImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get description;
  @override
  String get icon;
  @override
  @JsonKey(name: 'required_points')
  int get requiredPoints;

  /// Create a copy of UserBadgeInfoModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserBadgeInfoModelImplCopyWith<_$UserBadgeInfoModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
