// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nearby_supermarket.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$NearbySupermarket {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get city => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  double? get latitude => throw _privateConstructorUsedError;
  double? get longitude => throw _privateConstructorUsedError;
  double? get rating => throw _privateConstructorUsedError;
  double? get distanceKm => throw _privateConstructorUsedError;
  int? get distanceM => throw _privateConstructorUsedError;
  double get averageSavings => throw _privateConstructorUsedError;
  String get activityStatus => throw _privateConstructorUsedError;
  int get pricesToday => throw _privateConstructorUsedError;
  int? get lastActivityMinutesAgo => throw _privateConstructorUsedError;
  double? get score => throw _privateConstructorUsedError;
  int? get rank => throw _privateConstructorUsedError;

  /// Quantos preços o usuário registrou nesta loja (>0 = onde você compra)
  int? get userPriceCount => throw _privateConstructorUsedError;

  /// Produtos abaixo da média da cidade (promoções inferidas)
  int get promoCount => throw _privateConstructorUsedError;

  /// very_recent | today | recent | old
  String get updateStatus => throw _privateConstructorUsedError;
  double? get lastUpdatedHoursAgo => throw _privateConstructorUsedError;

  /// Create a copy of NearbySupermarket
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NearbySupermarketCopyWith<NearbySupermarket> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NearbySupermarketCopyWith<$Res> {
  factory $NearbySupermarketCopyWith(
          NearbySupermarket value, $Res Function(NearbySupermarket) then) =
      _$NearbySupermarketCopyWithImpl<$Res, NearbySupermarket>;
  @useResult
  $Res call(
      {String id,
      String name,
      String city,
      String? address,
      double? latitude,
      double? longitude,
      double? rating,
      double? distanceKm,
      int? distanceM,
      double averageSavings,
      String activityStatus,
      int pricesToday,
      int? lastActivityMinutesAgo,
      double? score,
      int? rank,
      int? userPriceCount,
      int promoCount,
      String updateStatus,
      double? lastUpdatedHoursAgo});
}

/// @nodoc
class _$NearbySupermarketCopyWithImpl<$Res, $Val extends NearbySupermarket>
    implements $NearbySupermarketCopyWith<$Res> {
  _$NearbySupermarketCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NearbySupermarket
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? city = null,
    Object? address = freezed,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? rating = freezed,
    Object? distanceKm = freezed,
    Object? distanceM = freezed,
    Object? averageSavings = null,
    Object? activityStatus = null,
    Object? pricesToday = null,
    Object? lastActivityMinutesAgo = freezed,
    Object? score = freezed,
    Object? rank = freezed,
    Object? userPriceCount = freezed,
    Object? promoCount = null,
    Object? updateStatus = null,
    Object? lastUpdatedHoursAgo = freezed,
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
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      address: freezed == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      latitude: freezed == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double?,
      longitude: freezed == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double?,
      rating: freezed == rating
          ? _value.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double?,
      distanceKm: freezed == distanceKm
          ? _value.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double?,
      distanceM: freezed == distanceM
          ? _value.distanceM
          : distanceM // ignore: cast_nullable_to_non_nullable
              as int?,
      averageSavings: null == averageSavings
          ? _value.averageSavings
          : averageSavings // ignore: cast_nullable_to_non_nullable
              as double,
      activityStatus: null == activityStatus
          ? _value.activityStatus
          : activityStatus // ignore: cast_nullable_to_non_nullable
              as String,
      pricesToday: null == pricesToday
          ? _value.pricesToday
          : pricesToday // ignore: cast_nullable_to_non_nullable
              as int,
      lastActivityMinutesAgo: freezed == lastActivityMinutesAgo
          ? _value.lastActivityMinutesAgo
          : lastActivityMinutesAgo // ignore: cast_nullable_to_non_nullable
              as int?,
      score: freezed == score
          ? _value.score
          : score // ignore: cast_nullable_to_non_nullable
              as double?,
      rank: freezed == rank
          ? _value.rank
          : rank // ignore: cast_nullable_to_non_nullable
              as int?,
      userPriceCount: freezed == userPriceCount
          ? _value.userPriceCount
          : userPriceCount // ignore: cast_nullable_to_non_nullable
              as int?,
      promoCount: null == promoCount
          ? _value.promoCount
          : promoCount // ignore: cast_nullable_to_non_nullable
              as int,
      updateStatus: null == updateStatus
          ? _value.updateStatus
          : updateStatus // ignore: cast_nullable_to_non_nullable
              as String,
      lastUpdatedHoursAgo: freezed == lastUpdatedHoursAgo
          ? _value.lastUpdatedHoursAgo
          : lastUpdatedHoursAgo // ignore: cast_nullable_to_non_nullable
              as double?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NearbySupermarketImplCopyWith<$Res>
    implements $NearbySupermarketCopyWith<$Res> {
  factory _$$NearbySupermarketImplCopyWith(_$NearbySupermarketImpl value,
          $Res Function(_$NearbySupermarketImpl) then) =
      __$$NearbySupermarketImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String city,
      String? address,
      double? latitude,
      double? longitude,
      double? rating,
      double? distanceKm,
      int? distanceM,
      double averageSavings,
      String activityStatus,
      int pricesToday,
      int? lastActivityMinutesAgo,
      double? score,
      int? rank,
      int? userPriceCount,
      int promoCount,
      String updateStatus,
      double? lastUpdatedHoursAgo});
}

/// @nodoc
class __$$NearbySupermarketImplCopyWithImpl<$Res>
    extends _$NearbySupermarketCopyWithImpl<$Res, _$NearbySupermarketImpl>
    implements _$$NearbySupermarketImplCopyWith<$Res> {
  __$$NearbySupermarketImplCopyWithImpl(_$NearbySupermarketImpl _value,
      $Res Function(_$NearbySupermarketImpl) _then)
      : super(_value, _then);

  /// Create a copy of NearbySupermarket
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? city = null,
    Object? address = freezed,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? rating = freezed,
    Object? distanceKm = freezed,
    Object? distanceM = freezed,
    Object? averageSavings = null,
    Object? activityStatus = null,
    Object? pricesToday = null,
    Object? lastActivityMinutesAgo = freezed,
    Object? score = freezed,
    Object? rank = freezed,
    Object? userPriceCount = freezed,
    Object? promoCount = null,
    Object? updateStatus = null,
    Object? lastUpdatedHoursAgo = freezed,
  }) {
    return _then(_$NearbySupermarketImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      address: freezed == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      latitude: freezed == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double?,
      longitude: freezed == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double?,
      rating: freezed == rating
          ? _value.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double?,
      distanceKm: freezed == distanceKm
          ? _value.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double?,
      distanceM: freezed == distanceM
          ? _value.distanceM
          : distanceM // ignore: cast_nullable_to_non_nullable
              as int?,
      averageSavings: null == averageSavings
          ? _value.averageSavings
          : averageSavings // ignore: cast_nullable_to_non_nullable
              as double,
      activityStatus: null == activityStatus
          ? _value.activityStatus
          : activityStatus // ignore: cast_nullable_to_non_nullable
              as String,
      pricesToday: null == pricesToday
          ? _value.pricesToday
          : pricesToday // ignore: cast_nullable_to_non_nullable
              as int,
      lastActivityMinutesAgo: freezed == lastActivityMinutesAgo
          ? _value.lastActivityMinutesAgo
          : lastActivityMinutesAgo // ignore: cast_nullable_to_non_nullable
              as int?,
      score: freezed == score
          ? _value.score
          : score // ignore: cast_nullable_to_non_nullable
              as double?,
      rank: freezed == rank
          ? _value.rank
          : rank // ignore: cast_nullable_to_non_nullable
              as int?,
      userPriceCount: freezed == userPriceCount
          ? _value.userPriceCount
          : userPriceCount // ignore: cast_nullable_to_non_nullable
              as int?,
      promoCount: null == promoCount
          ? _value.promoCount
          : promoCount // ignore: cast_nullable_to_non_nullable
              as int,
      updateStatus: null == updateStatus
          ? _value.updateStatus
          : updateStatus // ignore: cast_nullable_to_non_nullable
              as String,
      lastUpdatedHoursAgo: freezed == lastUpdatedHoursAgo
          ? _value.lastUpdatedHoursAgo
          : lastUpdatedHoursAgo // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc

class _$NearbySupermarketImpl implements _NearbySupermarket {
  const _$NearbySupermarketImpl(
      {required this.id,
      required this.name,
      required this.city,
      this.address,
      this.latitude,
      this.longitude,
      this.rating,
      this.distanceKm,
      this.distanceM,
      this.averageSavings = 0.0,
      this.activityStatus = 'low',
      this.pricesToday = 0,
      this.lastActivityMinutesAgo,
      this.score,
      this.rank,
      this.userPriceCount,
      this.promoCount = 0,
      this.updateStatus = 'old',
      this.lastUpdatedHoursAgo});

  @override
  final String id;
  @override
  final String name;
  @override
  final String city;
  @override
  final String? address;
  @override
  final double? latitude;
  @override
  final double? longitude;
  @override
  final double? rating;
  @override
  final double? distanceKm;
  @override
  final int? distanceM;
  @override
  @JsonKey()
  final double averageSavings;
  @override
  @JsonKey()
  final String activityStatus;
  @override
  @JsonKey()
  final int pricesToday;
  @override
  final int? lastActivityMinutesAgo;
  @override
  final double? score;
  @override
  final int? rank;

  /// Quantos preços o usuário registrou nesta loja (>0 = onde você compra)
  @override
  final int? userPriceCount;

  /// Produtos abaixo da média da cidade (promoções inferidas)
  @override
  @JsonKey()
  final int promoCount;

  /// very_recent | today | recent | old
  @override
  @JsonKey()
  final String updateStatus;
  @override
  final double? lastUpdatedHoursAgo;

  @override
  String toString() {
    return 'NearbySupermarket(id: $id, name: $name, city: $city, address: $address, latitude: $latitude, longitude: $longitude, rating: $rating, distanceKm: $distanceKm, distanceM: $distanceM, averageSavings: $averageSavings, activityStatus: $activityStatus, pricesToday: $pricesToday, lastActivityMinutesAgo: $lastActivityMinutesAgo, score: $score, rank: $rank, userPriceCount: $userPriceCount, promoCount: $promoCount, updateStatus: $updateStatus, lastUpdatedHoursAgo: $lastUpdatedHoursAgo)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NearbySupermarketImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.distanceM, distanceM) ||
                other.distanceM == distanceM) &&
            (identical(other.averageSavings, averageSavings) ||
                other.averageSavings == averageSavings) &&
            (identical(other.activityStatus, activityStatus) ||
                other.activityStatus == activityStatus) &&
            (identical(other.pricesToday, pricesToday) ||
                other.pricesToday == pricesToday) &&
            (identical(other.lastActivityMinutesAgo, lastActivityMinutesAgo) ||
                other.lastActivityMinutesAgo == lastActivityMinutesAgo) &&
            (identical(other.score, score) || other.score == score) &&
            (identical(other.rank, rank) || other.rank == rank) &&
            (identical(other.userPriceCount, userPriceCount) ||
                other.userPriceCount == userPriceCount) &&
            (identical(other.promoCount, promoCount) ||
                other.promoCount == promoCount) &&
            (identical(other.updateStatus, updateStatus) ||
                other.updateStatus == updateStatus) &&
            (identical(other.lastUpdatedHoursAgo, lastUpdatedHoursAgo) ||
                other.lastUpdatedHoursAgo == lastUpdatedHoursAgo));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        name,
        city,
        address,
        latitude,
        longitude,
        rating,
        distanceKm,
        distanceM,
        averageSavings,
        activityStatus,
        pricesToday,
        lastActivityMinutesAgo,
        score,
        rank,
        userPriceCount,
        promoCount,
        updateStatus,
        lastUpdatedHoursAgo
      ]);

  /// Create a copy of NearbySupermarket
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NearbySupermarketImplCopyWith<_$NearbySupermarketImpl> get copyWith =>
      __$$NearbySupermarketImplCopyWithImpl<_$NearbySupermarketImpl>(
          this, _$identity);
}

abstract class _NearbySupermarket implements NearbySupermarket {
  const factory _NearbySupermarket(
      {required final String id,
      required final String name,
      required final String city,
      final String? address,
      final double? latitude,
      final double? longitude,
      final double? rating,
      final double? distanceKm,
      final int? distanceM,
      final double averageSavings,
      final String activityStatus,
      final int pricesToday,
      final int? lastActivityMinutesAgo,
      final double? score,
      final int? rank,
      final int? userPriceCount,
      final int promoCount,
      final String updateStatus,
      final double? lastUpdatedHoursAgo}) = _$NearbySupermarketImpl;

  @override
  String get id;
  @override
  String get name;
  @override
  String get city;
  @override
  String? get address;
  @override
  double? get latitude;
  @override
  double? get longitude;
  @override
  double? get rating;
  @override
  double? get distanceKm;
  @override
  int? get distanceM;
  @override
  double get averageSavings;
  @override
  String get activityStatus;
  @override
  int get pricesToday;
  @override
  int? get lastActivityMinutesAgo;
  @override
  double? get score;
  @override
  int? get rank;

  /// Quantos preços o usuário registrou nesta loja (>0 = onde você compra)
  @override
  int? get userPriceCount;

  /// Produtos abaixo da média da cidade (promoções inferidas)
  @override
  int get promoCount;

  /// very_recent | today | recent | old
  @override
  String get updateStatus;
  @override
  double? get lastUpdatedHoursAgo;

  /// Create a copy of NearbySupermarket
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NearbySupermarketImplCopyWith<_$NearbySupermarketImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
