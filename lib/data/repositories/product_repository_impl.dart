import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/remote/api_client.dart';
import '../models/product_model.dart';
import '../../core/utils/logger.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ApiClient _apiClient;

  ProductRepositoryImpl(this._apiClient);

  @override
  FutureResult<Product> createProduct({
    required String name,
    required String barcode,
    String? brand,
    String? category,
  }) async {
    try {
      final productModel = await _apiClient.createProduct({
        'name': name,
        'barcode': barcode,
        if (brand != null) 'brand': brand,
        if (category != null) 'category': category,
      });

      return Right(productModel.toEntity());
    } catch (e) {
      appLogger.e('Create product error: $e');
      return Left(ServerFailure('Falha ao criar produto: $e'));
    }
  }

  @override
  FutureResult<Product> getProductByBarcode(String barcode) async {
    try {
      final productModel = await _apiClient.getProductByBarcode(barcode);
      return Right(productModel.toEntity());
    } catch (e) {
      appLogger.e('Get product by barcode error: $e');
      return Left(NotFoundFailure('Produto não encontrado'));
    }
  }

  @override
  FutureResult<List<Product>> searchProducts(String query,
      {int? limit}) async {
    try {
      final productModels =
          await _apiClient.searchProducts(query, limit ?? 20);
      return Right(productModels.map((m) => m.toEntity()).toList());
    } catch (e) {
      appLogger.e('Search products error: $e');
      return Left(ServerFailure('Falha ao buscar produtos: $e'));
    }
  }

  @override
  FutureResult<Product> getProduct(String id) async {
    try {
      final productModel = await _apiClient.getProduct(id);
      return Right(productModel.toEntity());
    } catch (e) {
      appLogger.e('Get product error: $e');
      return Left(NotFoundFailure('Produto não encontrado'));
    }
  }
}
