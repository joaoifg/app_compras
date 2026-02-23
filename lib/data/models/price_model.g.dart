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
      source: json['source'] as String? ?? 'manual',
      confidenceScore: (json['confidence_score'] as num?)?.toInt() ?? 50,
      sourceRef: json['source_ref'] as String?,
    );

Map<String, dynamic> _$$PriceModelImplToJson(_$PriceModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'product_id': instance.productId,
      'supermarket_id': instance.supermarketId,
      'user_id': instance.userId,
      'price': instance.price,
      'date': instance.date.toIso8601String(),
      'source': instance.source,
      'confidence_score': instance.confidenceScore,
      'source_ref': instance.sourceRef,
    };
