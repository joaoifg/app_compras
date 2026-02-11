import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/shopping_list.dart';

part 'shopping_list_model.freezed.dart';
part 'shopping_list_model.g.dart';

@freezed
class ShoppingListModel with _$ShoppingListModel {
  const factory ShoppingListModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required String name,
    required List<ShoppingListItemModel> items,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _ShoppingListModel;

  factory ShoppingListModel.fromJson(Map<String, dynamic> json) =>
      _$ShoppingListModelFromJson(json);

  factory ShoppingListModel.fromEntity(ShoppingList shoppingList) =>
      ShoppingListModel(
        id: shoppingList.id,
        userId: shoppingList.userId,
        name: shoppingList.name,
        items: shoppingList.items
            .map((item) => ShoppingListItemModel.fromEntity(item))
            .toList(),
        createdAt: shoppingList.createdAt,
        updatedAt: shoppingList.updatedAt,
      );
}

extension ShoppingListModelX on ShoppingListModel {
  ShoppingList toEntity() => ShoppingList(
        id: id,
        userId: userId,
        name: name,
        items: items.map((item) => item.toEntity()).toList(),
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}

@freezed
class ShoppingListItemModel with _$ShoppingListItemModel {
  const factory ShoppingListItemModel({
    required String id,
    @JsonKey(name: 'product_id') required String productId,
    @JsonKey(name: 'product_name') required String productName,
    required double quantity,
    @JsonKey(name: 'is_checked') required bool isChecked,
    double? price,
  }) = _ShoppingListItemModel;

  factory ShoppingListItemModel.fromJson(Map<String, dynamic> json) =>
      _$ShoppingListItemModelFromJson(json);

  factory ShoppingListItemModel.fromEntity(ShoppingListItem item) =>
      ShoppingListItemModel(
        id: item.id,
        productId: item.productId,
        productName: item.productName,
        quantity: item.quantity,
        isChecked: item.isChecked,
        price: item.price,
      );
}

extension ShoppingListItemModelX on ShoppingListItemModel {
  ShoppingListItem toEntity() => ShoppingListItem(
        id: id,
        productId: productId,
        productName: productName,
        quantity: quantity,
        isChecked: isChecked,
        price: price,
      );
}
