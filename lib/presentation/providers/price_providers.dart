import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/price.dart';
import 'repository_providers.dart';

// Price history provider - takes productId and city as parameters
final priceHistoryProvider = FutureProvider.family<List<Price>, PriceHistoryParams>(
  (ref, params) async {
    final repository = ref.read(priceRepositoryProvider);
    final result = await repository.getPriceHistory(
      productId: params.productId,
      city: params.city,
      days: params.days,
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (prices) => prices,
    );
  },
);

class PriceHistoryParams {
  final String productId;
  final String city;
  final int? days;

  const PriceHistoryParams({
    required this.productId,
    required this.city,
    this.days,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PriceHistoryParams &&
          other.productId == productId &&
          other.city == city &&
          other.days == days;

  @override
  int get hashCode => Object.hash(productId, city, days);
}

// Price comparison provider
final priceComparisonProvider =
    FutureProvider.family<List<Map<String, dynamic>>, PriceComparisonParams>(
  (ref, params) async {
    final repository = ref.read(priceRepositoryProvider);
    final result = await repository.comparePrices(
      productId: params.productId,
      city: params.city,
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (comparison) => comparison,
    );
  },
);

class PriceComparisonParams {
  final String productId;
  final String city;

  const PriceComparisonParams({
    required this.productId,
    required this.city,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PriceComparisonParams &&
          other.productId == productId &&
          other.city == city;

  @override
  int get hashCode => Object.hash(productId, city);
}
