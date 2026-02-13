// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'price_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PriceModelImpl _$$PriceModelImplFromJson(Map<String, dynamic> json) =>
    _$PriceModelImpl(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      supermarketId: json['supermarket_id'] as String,
      userId: json['user_id'] as String,
      price: (json['price'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
    );

Map<String, dynamic> _$$PriceModelImplToJson(_$PriceModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'product_id': instance.productId,
      'supermarket_id': instance.supermarketId,
      'user_id': instance.userId,
      'price': instance.price,
      'date': instance.date.toIso8601String(),
    };
