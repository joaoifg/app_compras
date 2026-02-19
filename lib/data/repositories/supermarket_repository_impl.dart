import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/supermarket.dart';
import '../../domain/entities/nearby_supermarket.dart';
import '../../domain/repositories/supermarket_repository.dart';
import '../datasources/remote/api_client.dart';
import '../models/supermarket_model.dart';
import '../models/nearby_supermarket_model.dart';
import '../../core/utils/logger.dart';

class SupermarketRepositoryImpl implements SupermarketRepository {
  final ApiClient _apiClient;

  SupermarketRepositoryImpl(this._apiClient);

  @override
  FutureResult<Supermarket> createSupermarket({
    required String name,
    required String city,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final supermarketModel = await _apiClient.createSupermarket({
        'name': name,
        'city': city,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      });

      return Right(supermarketModel.toEntity());
    } catch (e) {
      appLogger.e('Create supermarket error: $e');
      return Left(ServerFailure('Falha ao criar supermercado: $e'));
    }
  }

  @override
  FutureResult<List<Supermarket>> listSupermarkets({
    required String city,
    int? limit,
  }) async {
    try {
      final supermarketModels =
          await _apiClient.listSupermarkets(city, limit ?? 50);
      return Right(supermarketModels.map((m) => m.toEntity()).toList());
    } catch (e) {
      appLogger.e('List supermarkets error: $e');
      return Left(ServerFailure('Falha ao listar supermercados: $e'));
    }
  }

  @override
  FutureResult<Supermarket> getSupermarket(String id) async {
    try {
      final supermarketModel = await _apiClient.getSupermarket(id);
      return Right(supermarketModel.toEntity());
    } catch (e) {
      appLogger.e('Get supermarket error: $e');
      return Left(NotFoundFailure('Supermercado não encontrado'));
    }
  }

  @override
  FutureResult<List<NearbySupermarket>> getSupermarketsForMe({
    String? city,
    double? lat,
    double? lng,
    double? radiusMeters,
    String? sort,
  }) async {
    try {
      final list = await _apiClient.getSupermarketsForMe(
        city: city,
        lat: lat,
        lng: lng,
        radius: radiusMeters ?? 20000,
        sort: sort ?? 'score',
      );
      return Right(list.map((m) => m.toEntity()).toList());
    } catch (e) {
      appLogger.e('Get supermarkets for me error: $e');
      return Left(ServerFailure('Falha ao buscar supermercados: $e'));
    }
  }

  @override
  FutureResult<List<NearbySupermarket>> getNearbySupermarkets({
    required double lat,
    required double lng,
    double? radiusMeters,
    String? sort,
  }) async {
    try {
      final list = await _apiClient.getNearbySupermarkets(lat, lng,
          radius: radiusMeters ?? 5000, sort: sort ?? 'score');
      return Right(list.map((m) => m.toEntity()).toList());
    } catch (e) {
      appLogger.e('Get nearby supermarkets error: $e');
      return Left(ServerFailure('Falha ao buscar supermercados próximos: $e'));
    }
  }

  @override
  FutureResult<Map<String, dynamic>> getSupermarketActivity(
    String supermarketId, {
    int? hours,
  }) async {
    try {
      final response = await _apiClient.getSupermarketActivity(supermarketId,
          hours: hours ?? 24);
      final data = response.data as Map<String, dynamic>?;
      return Right(data ?? {});
    } catch (e) {
      appLogger.e('Get supermarket activity error: $e');
      return Left(ServerFailure('Falha ao carregar atividade da loja: $e'));
    }
  }

  @override
  FutureResult<List<Map<String, dynamic>>> getStorePromotions(
    String supermarketId,
    String city, {
    int? days,
  }) async {
    try {
      final list = await _apiClient.getStorePromotions(
        supermarketId,
        city,
        days: days ?? 7,
      );
      return Right(list);
    } catch (e) {
      appLogger.e('Get store promotions error: $e');
      return Left(ServerFailure('Falha ao carregar promoções: $e'));
    }
  }
}
