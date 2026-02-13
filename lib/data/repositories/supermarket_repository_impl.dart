import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/supermarket.dart';
import '../../domain/repositories/supermarket_repository.dart';
import '../datasources/remote/api_client.dart';
import '../models/supermarket_model.dart';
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
}
