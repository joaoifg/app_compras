import 'package:freezed_annotation/freezed_annotation.dart';

part 'shopping_list.freezed.dart';

@freezed
class ShoppingList with _$ShoppingList {
  const factory ShoppingList({
    required String id,
    required String userId,
    required String name,
    required List<ShoppingListItem> items,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ShoppingList;
}

@freezed
class ShoppingListItem with _$ShoppingListItem {
  const factory ShoppingListItem({
    required String id,
    required String productId,
    required String productName,
    required double quantity,
    required bool isChecked,
    double? price,
  }) = _ShoppingListItem;
}
