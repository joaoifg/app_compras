import 'package:freezed_annotation/freezed_annotation.dart';

part 'price.freezed.dart';

@freezed
class Price with _$Price {
  const factory Price({
    required String id,
    required String productId,
    required String supermarketId,
    required double price,
    required DateTime date,
    required String userId,
    @Default('manual') String source,
    @Default(50) int confidenceScore,
    String? sourceRef,
  }) = _Price;
}
