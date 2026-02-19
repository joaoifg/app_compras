import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/repositories/shopping_list_repository.dart';
import '../datasources/remote/api_client.dart';
import '../datasources/local/shopping_list_local_datasource.dart';
import '../models/shopping_list_model.dart';
import '../../core/utils/logger.dart';

class ShoppingListRepositoryImpl implements ShoppingListRepository {
  final ApiClient _apiClient;
  final ShoppingListLocalDataSource _localDataSource;

  ShoppingListRepositoryImpl(this._apiClient, this._localDataSource);

  @override
  FutureResult<List<ShoppingList>> getShoppingLists() async {
    try {
      final models = await _apiClient.getShoppingLists();
      await _localDataSource.cacheShoppingLists(models);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      appLogger.e('Get shopping lists error: $e');
      // Try cache on failure
      try {
        final cached = await _localDataSource.getCachedShoppingLists();
        if (cached.isNotEmpty) {
          return Right(cached.map((m) => m.toEntity()).toList());
        }
      } catch (_) {}
      return Left(ServerFailure('Falha ao obter listas: $e'));
    }
  }

  @override
  FutureResult<ShoppingList> getShoppingList(String id) async {
    try {
      final model = await _apiClient.getShoppingListById(id);
      await _localDataSource.cacheShoppingList(model);
      return Right(model.toEntity());
    } catch (e) {
      appLogger.e('Get shopping list error: $e');
      try {
        final cached = await _localDataSource.getShoppingListById(id);
        if (cached != null) return Right(cached.toEntity());
      } catch (_) {}
      return Left(NotFoundFailure('Lista não encontrada'));
    }
  }

  @override
  FutureResult<ShoppingList> createShoppingList(String name) async {
    try {
      final model = await _apiClient.createShoppingList({'name': name});
      await _localDataSource.cacheShoppingList(model);
      return Right(model.toEntity());
    } catch (e) {
      appLogger.e('Create shopping list error: $e');
      return Left(ServerFailure('Falha ao criar lista: $e'));
    }
  }

  @override
  FutureResult<ShoppingList> updateShoppingList(String id,
      {String? name}) async {
    try {
      final model = await _apiClient.updateShoppingList(
        id,
        {if (name != null) 'name': name},
      );
      await _localDataSource.cacheShoppingList(model);
      return Right(model.toEntity());
    } catch (e) {
      appLogger.e('Update shopping list error: $e');
      return Left(ServerFailure('Falha ao atualizar lista: $e'));
    }
  }

  @override
  FutureResult<void> deleteShoppingList(String id) async {
    try {
      await _apiClient.deleteShoppingList(id);
      await _localDataSource.deleteShoppingList(id);
      return const Right(null);
    } catch (e) {
      appLogger.e('Delete shopping list error: $e');
      return Left(ServerFailure('Falha ao excluir lista: $e'));
    }
  }

  @override
  FutureResult<ShoppingListItem> addItem(
    String listId, {
    required String productId,
    double quantity = 1,
    double? price,
  }) async {
    try {
      final model = await _apiClient.addItemToShoppingList(listId, {
        'product_id': productId,
        'quantity': quantity,
        if (price != null) 'price': price,
      });
      return Right(ShoppingListItem(
        id: model['id'] as String,
        productId: model['product_id'] as String,
        productName: model['product_name'] as String,
        quantity: (model['quantity'] as num).toDouble(),
        isChecked: model['is_checked'] as bool,
        price: model['price'] != null
            ? (model['price'] as num).toDouble()
            : null,
      ));
    } catch (e) {
      appLogger.e('Add item error: $e');
      return Left(ServerFailure('Falha ao adicionar item: $e'));
    }
  }

  @override
  FutureResult<ShoppingListItem> toggleItem(
      String listId, String itemId) async {
    try {
      final model = await _apiClient.toggleShoppingListItem(listId, itemId);
      return Right(ShoppingListItem(
        id: model['id'] as String,
        productId: model['product_id'] as String,
        productName: model['product_name'] as String,
        quantity: (model['quantity'] as num).toDouble(),
        isChecked: model['is_checked'] as bool,
        price: model['price'] != null
            ? (model['price'] as num).toDouble()
            : null,
      ));
    } catch (e) {
      appLogger.e('Toggle item error: $e');
      return Left(ServerFailure('Falha ao atualizar item: $e'));
    }
  }

  @override
  FutureResult<ShoppingListItem> updateItem(
    String listId,
    String itemId, {
    double? quantity,
    double? price,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (quantity != null) body['quantity'] = quantity;
      if (price != null) body['price'] = price;
      if (body.isEmpty) {
        return Left(ServerFailure('Informe quantidade ou preço para atualizar'));
      }
      final model = await _apiClient.updateShoppingListItem(listId, itemId, body);
      return Right(ShoppingListItem(
        id: model['id'] as String,
        productId: model['product_id'] as String,
        productName: model['product_name'] as String,
        quantity: (model['quantity'] as num).toDouble(),
        isChecked: model['is_checked'] as bool,
        price: model['price'] != null
            ? (model['price'] as num).toDouble()
            : null,
      ));
    } catch (e) {
      appLogger.e('Update item error: $e');
      return Left(ServerFailure('Falha ao atualizar item: $e'));
    }
  }

  @override
  FutureResult<void> deleteItem(String listId, String itemId) async {
    try {
      await _apiClient.deleteShoppingListItem(listId, itemId);
      return const Right(null);
    } catch (e) {
      appLogger.e('Delete item error: $e');
      return Left(ServerFailure('Falha ao excluir item: $e'));
    }
  }
}
