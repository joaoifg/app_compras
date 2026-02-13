// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'supermarket_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SupermarketModel _$SupermarketModelFromJson(Map<String, dynamic> json) {
  return _SupermarketModel.fromJson(json);
}

/// @nodoc
mixin _$SupermarketModel {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get city => throw _privateConstructorUsedError;
  double? get latitude => throw _privateConstructorUsedError;
  double? get longitude => throw _privateConstructorUsedError;

  /// Serializes this SupermarketModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SupermarketModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SupermarketModelCopyWith<SupermarketModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SupermarketModelCopyWith<$Res> {
  factory $SupermarketModelCopyWith(
          SupermarketModel value, $Res Function(SupermarketModel) then) =
      _$SupermarketModelCopyWithImpl<$Res, SupermarketModel>;
  @useResult
  $Res call(
      {String id,
      String name,
      String city,
      double? latitude,
      double? longitude});
}

/// @nodoc
class _$SupermarketModelCopyWithImpl<$Res, $Val extends SupermarketModel>
    implements $SupermarketModelCopyWith<$Res> {
  _$SupermarketModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SupermarketModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? city = null,
    Object? latitude = freezed,
    Object? longitude = freezed,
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
      latitude: freezed == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double?,
      longitude: freezed == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SupermarketModelImplCopyWith<$Res>
    implements $SupermarketModelCopyWith<$Res> {
  factory _$$SupermarketModelImplCopyWith(_$SupermarketModelImpl value,
          $Res Function(_$SupermarketModelImpl) then) =
      __$$SupermarketModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String city,
      double? latitude,
      double? longitude});
}

/// @nodoc
class __$$SupermarketModelImplCopyWithImpl<$Res>
    extends _$SupermarketModelCopyWithImpl<$Res, _$SupermarketModelImpl>
    implements _$$SupermarketModelImplCopyWith<$Res> {
  __$$SupermarketModelImplCopyWithImpl(_$SupermarketModelImpl _value,
      $Res Function(_$SupermarketModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of SupermarketModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? city = null,
    Object? latitude = freezed,
    Object? longitude = freezed,
  }) {
    return _then(_$SupermarketModelImpl(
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
      latitude: freezed == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double?,
      longitude: freezed == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SupermarketModelImpl implements _SupermarketModel {
  const _$SupermarketModelImpl(
      {required this.id,
      required this.name,
      required this.city,
      this.latitude,
      this.longitude});

  factory _$SupermarketModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$SupermarketModelImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String city;
  @override
  final double? latitude;
  @override
  final double? longitude;

  @override
  String toString() {
    return 'SupermarketModel(id: $id, name: $name, city: $city, latitude: $latitude, longitude: $longitude)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SupermarketModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, name, city, latitude, longitude);

  /// Create a copy of SupermarketModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SupermarketModelImplCopyWith<_$SupermarketModelImpl> get copyWith =>
      __$$SupermarketModelImplCopyWithImpl<_$SupermarketModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SupermarketModelImplToJson(
      this,
    );
  }
}

abstract class _SupermarketModel implements SupermarketModel {
  const factory _SupermarketModel(
      {required final String id,
      required final String name,
      required final String city,
      final double? latitude,
      final double? longitude}) = _$SupermarketModelImpl;

  factory _SupermarketModel.fromJson(Map<String, dynamic> json) =
      _$SupermarketModelImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get city;
  @override
  double? get latitude;
  @override
  double? get longitude;

  /// Create a copy of SupermarketModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SupermarketModelImplCopyWith<_$SupermarketModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
