// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supermarket_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SupermarketModelImpl _$$SupermarketModelImplFromJson(
        Map<String, dynamic> json) =>
    _$SupermarketModelImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      city: json['city'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$$SupermarketModelImplToJson(
        _$SupermarketModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'city': instance.city,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
    };
