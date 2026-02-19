import '../../core/utils/result.dart';
import '../entities/shopping_list.dart';

abstract class ShoppingListRepository {
  FutureResult<List<ShoppingList>> getShoppingLists();
  FutureResult<ShoppingList> getShoppingList(String id);
  FutureResult<ShoppingList> createShoppingList(String name);
  FutureResult<ShoppingList> updateShoppingList(String id, {String? name});
  FutureResult<void> deleteShoppingList(String id);
  FutureResult<ShoppingListItem> addItem(
    String listId, {
    required String productId,
    double quantity = 1,
    double? price,
  });
  FutureResult<ShoppingListItem> toggleItem(String listId, String itemId);
  FutureResult<ShoppingListItem> updateItem(
    String listId,
    String itemId, {
    double? quantity,
    double? price,
  });
  FutureResult<void> deleteItem(String listId, String itemId);
}
