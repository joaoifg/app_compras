import '../../core/utils/result.dart';
import '../entities/price.dart';

abstract class PriceRepository {
  FutureResult<Price> createPrice({
    required String productId,
    required String supermarketId,
    required double price,
  });

  FutureResult<List<Price>> getPriceHistory({
    required String productId,
    required String city,
    int? days,
  });

  FutureResult<List<Map<String, dynamic>>> comparePrices({
    required String productId,
    required String city,
  });

  FutureResult<Map<String, dynamic>> getLowestPrice({
    required String productId,
    required String city,
    int? days,
  });

  FutureResult<Map<String, dynamic>> confirmPrice(String priceId);

  FutureResult<Map<String, dynamic>> rejectPrice(String priceId);
}
