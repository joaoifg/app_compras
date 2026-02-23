import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/price.dart';

part 'price_model.freezed.dart';
part 'price_model.g.dart';

@freezed
class PriceModel with _$PriceModel {
  const factory PriceModel({
    required String id,
    @JsonKey(name: 'product_id') required String productId,
    @JsonKey(name: 'supermarket_id') required String supermarketId,
    @JsonKey(name: 'user_id') required String userId,
    required double price,
    required DateTime date,
    @JsonKey(name: 'source') @Default('manual') String source,
    @JsonKey(name: 'confidence_score') @Default(50) int confidenceScore,
    @JsonKey(name: 'source_ref') String? sourceRef,
  }) = _PriceModel;

  factory PriceModel.fromJson(Map<String, dynamic> json) =>
      _$PriceModelFromJson(json);

  factory PriceModel.fromEntity(Price price) => PriceModel(
        id: price.id,
        productId: price.productId,
        supermarketId: price.supermarketId,
        userId: price.userId,
        price: price.price,
        date: price.date,
        source: price.source,
        confidenceScore: price.confidenceScore,
        sourceRef: price.sourceRef,
      );
}

extension PriceModelX on PriceModel {
  Price toEntity() => Price(
        id: id,
        productId: productId,
        supermarketId: supermarketId,
        userId: userId,
        price: price,
        date: date,
        source: source,
        confidenceScore: confidenceScore,
        sourceRef: sourceRef,
      );
}
