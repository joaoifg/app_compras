// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nearby_supermarket_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NearbySupermarketModel _$NearbySupermarketModelFromJson(
        Map<String, dynamic> json) =>
    NearbySupermarketModel(
      id: json['id'] as String,
      name: json['name'] as String,
      city: json['city'] as String,
      address: json['address'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      rating: (json['rating'] as num?)?.toDouble(),
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      distanceM: (json['distance_m'] as num?)?.toInt(),
      averageSavings: (json['average_savings'] as num?)?.toDouble() ?? 0.0,
      activityStatus: json['activity_status'] as String? ?? 'low',
      pricesToday: (json['prices_today'] as num?)?.toInt() ?? 0,
      lastActivityMinutesAgo:
          (json['last_activity_minutes_ago'] as num?)?.toInt(),
      score: (json['score'] as num?)?.toDouble(),
      rank: (json['rank'] as num?)?.toInt(),
      userPriceCount: (json['user_price_count'] as num?)?.toInt(),
      promoCount: (json['promo_count'] as num?)?.toInt() ?? 0,
      updateStatus: json['update_status'] as String? ?? 'old',
      lastUpdatedHoursAgo: (json['last_updated_hours_ago'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$NearbySupermarketModelToJson(
        NearbySupermarketModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'city': instance.city,
      'address': instance.address,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'rating': instance.rating,
      'distance_km': instance.distanceKm,
      'distance_m': instance.distanceM,
      'average_savings': instance.averageSavings,
      'activity_status': instance.activityStatus,
      'prices_today': instance.pricesToday,
      'last_activity_minutes_ago': instance.lastActivityMinutesAgo,
      'score': instance.score,
      'rank': instance.rank,
      'user_price_count': instance.userPriceCount,
      'promo_count': instance.promoCount,
      'update_status': instance.updateStatus,
      'last_updated_hours_ago': instance.lastUpdatedHoursAgo,
    };
