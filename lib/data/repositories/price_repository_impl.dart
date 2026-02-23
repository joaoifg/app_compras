import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/price.dart';
import '../../domain/repositories/price_repository.dart';
import '../datasources/remote/api_client.dart';
import '../models/price_model.dart';
import '../../core/utils/logger.dart';

class PriceRepositoryImpl implements PriceRepository {
  final ApiClient _apiClient;

  PriceRepositoryImpl(this._apiClient);

  @override
  FutureResult<Price> createPrice({
    required String productId,
    required String supermarketId,
    required double price,
  }) async {
    try {
      final priceModel = await _apiClient.createPrice({
        'product_id': productId,
        'supermarket_id': supermarketId,
        'price': price,
      });

      return Right(priceModel.toEntity());
    } catch (e) {
      appLogger.e('Create price error: $e');
      return Left(ServerFailure('Falha ao registrar preço: $e'));
    }
  }

  @override
  FutureResult<List<Price>> getPriceHistory({
    required String productId,
    required String city,
    int? days,
  }) async {
    try {
      final priceModels = await _apiClient.getPriceHistory(
        productId,
        city,
        days ?? 30,
      );

      return Right(priceModels.map((m) => m.toEntity()).toList());
    } catch (e) {
      appLogger.e('Get price history error: $e');
      return Left(ServerFailure('Falha ao obter histórico: $e'));
    }
  }

  @override
  FutureResult<List<Map<String, dynamic>>> comparePrices({
    required String productId,
    required String city,
  }) async {
    try {
      final comparison = await _apiClient.comparePrices(productId, city);
      return Right(comparison);
    } catch (e) {
      appLogger.e('Compare prices error: $e');
      return Left(ServerFailure('Falha ao comparar preços: $e'));
    }
  }

  @override
  FutureResult<Map<String, dynamic>> getLowestPrice({
    required String productId,
    required String city,
    int? days,
  }) async {
    try {
      final lowestPrice = await _apiClient.getLowestPrice(
        productId,
        city,
        days ?? 7,
      );

      return Right(lowestPrice);
    } catch (e) {
      appLogger.e('Get lowest price error: $e');
      return Left(NotFoundFailure('Nenhum preço encontrado'));
    }
  }

  @override
  FutureResult<Map<String, dynamic>> confirmPrice(String priceId) async {
    try {
      final result = await _apiClient.confirmPrice(priceId);
      return Right(result);
    } catch (e) {
      appLogger.e('Confirm price error: $e');
      return Left(ServerFailure('Falha ao confirmar preço: $e'));
    }
  }

  @override
  FutureResult<Map<String, dynamic>> rejectPrice(String priceId) async {
    try {
      final result = await _apiClient.rejectPrice(priceId);
      return Right(result);
    } catch (e) {
      appLogger.e('Reject price error: $e');
      return Left(ServerFailure('Falha ao rejeitar preço: $e'));
    }
  }
}
