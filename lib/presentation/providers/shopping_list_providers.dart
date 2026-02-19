import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/repositories/shopping_list_repository.dart';
import 'repository_providers.dart';

// Shopping Lists Notifier - manages the list of all shopping lists
class ShoppingListsNotifier extends StateNotifier<AsyncValue<List<ShoppingList>>> {
  final ShoppingListRepository _repository;

  ShoppingListsNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadLists();
  }

  Future<void> loadLists() async {
    state = const AsyncValue.loading();
    final result = await _repository.getShoppingLists();
    state = result.fold(
      (failure) => AsyncValue.error(failure.message, StackTrace.current),
      (lists) => AsyncValue.data(lists),
    );
  }

  Future<bool> createList(String name) async {
    final result = await _repository.createShoppingList(name);
    return result.fold(
      (failure) => false,
      (newList) {
        state.whenData((lists) {
          state = AsyncValue.data([newList, ...lists]);
        });
        return true;
      },
    );
  }

  Future<bool> deleteList(String id) async {
    final result = await _repository.deleteShoppingList(id);
    return result.fold(
      (failure) => false,
      (_) {
        state.whenData((lists) {
          state = AsyncValue.data(lists.where((l) => l.id != id).toList());
        });
        return true;
      },
    );
  }
}

final shoppingListsProvider =
    StateNotifierProvider<ShoppingListsNotifier, AsyncValue<List<ShoppingList>>>(
  (ref) => ShoppingListsNotifier(ref.read(shoppingListRepositoryProvider)),
);

// Shopping List Detail Notifier - manages a single shopping list with items
class ShoppingListDetailNotifier extends StateNotifier<AsyncValue<ShoppingList>> {
  final ShoppingListRepository _repository;
  final String listId;

  ShoppingListDetailNotifier(this._repository, this.listId)
      : super(const AsyncValue.loading()) {
    loadList();
  }

  Future<void> loadList() async {
    state = const AsyncValue.loading();
    final result = await _repository.getShoppingList(listId);
    state = result.fold(
      (failure) => AsyncValue.error(failure.message, StackTrace.current),
      (list) => AsyncValue.data(list),
    );
  }

  Future<bool> toggleItem(String itemId) async {
    final result = await _repository.toggleItem(listId, itemId);
    return result.fold(
      (failure) => false,
      (updatedItem) {
        state.whenData((list) {
          final updatedItems = list.items.map((item) {
            if (item.id == itemId) return updatedItem;
            return item;
          }).toList();
          state = AsyncValue.data(list.copyWith(items: updatedItems));
        });
        return true;
      },
    );
  }

  Future<bool> addItem({
    required String productId,
    double quantity = 1,
    double? price,
  }) async {
    final result = await _repository.addItem(
      listId,
      productId: productId,
      quantity: quantity,
      price: price,
    );
    return result.fold(
      (failure) => false,
      (newItem) {
        state.whenData((list) {
          state = AsyncValue.data(
            list.copyWith(items: [...list.items, newItem]),
          );
        });
        return true;
      },
    );
  }

  Future<bool> updateItem(String itemId, {double? quantity, double? price}) async {
    final result = await _repository.updateItem(listId, itemId,
        quantity: quantity, price: price);
    return result.fold(
      (failure) => false,
      (updatedItem) {
        state.whenData((list) {
          final updatedItems = list.items.map((item) {
            if (item.id == itemId) return updatedItem;
            return item;
          }).toList();
          state = AsyncValue.data(list.copyWith(items: updatedItems));
        });
        return true;
      },
    );
  }

  Future<bool> deleteItem(String itemId) async {
    final result = await _repository.deleteItem(listId, itemId);
    return result.fold(
      (failure) => false,
      (_) {
        state.whenData((list) {
          state = AsyncValue.data(
            list.copyWith(
              items: list.items.where((i) => i.id != itemId).toList(),
            ),
          );
        });
        return true;
      },
    );
  }
}

final shoppingListDetailProvider = StateNotifierProvider.family<
    ShoppingListDetailNotifier, AsyncValue<ShoppingList>, String>(
  (ref, listId) =>
      ShoppingListDetailNotifier(ref.read(shoppingListRepositoryProvider), listId),
);
