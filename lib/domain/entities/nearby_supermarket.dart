import 'package:freezed_annotation/freezed_annotation.dart';

part 'nearby_supermarket.freezed.dart';

@freezed
class NearbySupermarket with _$NearbySupermarket {
  const factory NearbySupermarket({
    required String id,
    required String name,
    required String city,
    String? address,
    double? latitude,
    double? longitude,
    double? rating,
    double? distanceKm,
    int? distanceM,
    @Default(0.0) double averageSavings,
    @Default('low') String activityStatus,
    @Default(0) int pricesToday,
    int? lastActivityMinutesAgo,
    double? score,
    int? rank,
    /// Quantos preços o usuário registrou nesta loja (>0 = onde você compra)
    int? userPriceCount,
    /// Produtos abaixo da média da cidade (promoções inferidas)
    @Default(0) int promoCount,
    /// very_recent | today | recent | old
    @Default('old') String updateStatus,
    double? lastUpdatedHoursAgo,
  }) = _NearbySupermarket;
}
