import 'package:hive/hive.dart';
import '../../models/shopping_list_model.dart';
import '../../../core/utils/logger.dart';

abstract class ShoppingListLocalDataSource {
  Future<void> cacheShoppingLists(List<ShoppingListModel> lists);
  Future<List<ShoppingListModel>> getCachedShoppingLists();
  Future<void> cacheShoppingList(ShoppingListModel list);
  Future<void> deleteShoppingList(String id);
  Future<ShoppingListModel?> getShoppingListById(String id);
}

class ShoppingListLocalDataSourceImpl
    implements ShoppingListLocalDataSource {
  static const String _boxName = 'shopping_lists';

  @override
  Future<void> cacheShoppingLists(List<ShoppingListModel> lists) async {
    try {
      final box = await Hive.openBox<Map>(_boxName);
      await box.clear();
      for (var list in lists) {
        await box.put(list.id, list.toJson());
      }
      appLogger.i('${lists.length} shopping lists cached');
    } catch (e) {
      appLogger.e('Error caching shopping lists: $e');
      rethrow;
    }
  }

  @override
  Future<List<ShoppingListModel>> getCachedShoppingLists() async {
    try {
      final box = await Hive.openBox<Map>(_boxName);
      return box.values
          .map((data) => ShoppingListModel.fromJson(
              Map<String, dynamic>.from(data)))
          .toList();
    } catch (e) {
      appLogger.e('Error getting cached shopping lists: $e');
      return [];
    }
  }

  @override
  Future<void> cacheShoppingList(ShoppingListModel list) async {
    try {
      final box = await Hive.openBox<Map>(_boxName);
      await box.put(list.id, list.toJson());
      appLogger.i('Shopping list ${list.id} cached');
    } catch (e) {
      appLogger.e('Error caching shopping list: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteShoppingList(String id) async {
    try {
      final box = await Hive.openBox<Map>(_boxName);
      await box.delete(id);
      appLogger.i('Shopping list $id deleted from cache');
    } catch (e) {
      appLogger.e('Error deleting shopping list: $e');
      rethrow;
    }
  }

  @override
  Future<ShoppingListModel?> getShoppingListById(String id) async {
    try {
      final box = await Hive.openBox<Map>(_boxName);
      final data = box.get(id);
      if (data == null) return null;
      return ShoppingListModel.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      appLogger.e('Error getting shopping list by id: $e');
      return null;
    }
  }
}
