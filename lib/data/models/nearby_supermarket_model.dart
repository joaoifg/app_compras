import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/nearby_supermarket.dart';

part 'nearby_supermarket_model.g.dart';

@JsonSerializable()
class NearbySupermarketModel {
  const NearbySupermarketModel({
    required this.id,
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
    this.lastUpdatedHoursAgo,
  });

  final String id;
  final String name;
  final String city;
  final String? address;
  final double? latitude;
  final double? longitude;
  final double? rating;
  @JsonKey(name: 'distance_km')
  final double? distanceKm;
  @JsonKey(name: 'distance_m')
  final int? distanceM;
  @JsonKey(name: 'average_savings')
  final double averageSavings;
  @JsonKey(name: 'activity_status')
  final String activityStatus;
  @JsonKey(name: 'prices_today')
  final int pricesToday;
  @JsonKey(name: 'last_activity_minutes_ago')
  final int? lastActivityMinutesAgo;
  final double? score;
  final int? rank;
  @JsonKey(name: 'user_price_count')
  final int? userPriceCount;
  @JsonKey(name: 'promo_count')
  final int promoCount;
  @JsonKey(name: 'update_status')
  final String updateStatus;
  @JsonKey(name: 'last_updated_hours_ago')
  final double? lastUpdatedHoursAgo;

  factory NearbySupermarketModel.fromJson(Map<String, dynamic> json) =>
      _$NearbySupermarketModelFromJson(json);

  NearbySupermarket toEntity() => NearbySupermarket(
        id: id,
        name: name,
        city: city,
        address: address,
        latitude: latitude,
        longitude: longitude,
        rating: rating,
        distanceKm: distanceKm,
        distanceM: distanceM,
        averageSavings: averageSavings,
        activityStatus: activityStatus,
        pricesToday: pricesToday,
        lastActivityMinutesAgo: lastActivityMinutesAgo,
        score: score,
        rank: rank,
        userPriceCount: userPriceCount,
        promoCount: promoCount,
        updateStatus: updateStatus,
        lastUpdatedHoursAgo: lastUpdatedHoursAgo,
      );
}
