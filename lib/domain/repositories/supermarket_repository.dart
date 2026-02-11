import '../../core/utils/result.dart';
import '../entities/supermarket.dart';

abstract class SupermarketRepository {
  FutureResult<Supermarket> createSupermarket({
    required String name,
    required String city,
    double? latitude,
    double? longitude,
  });

  FutureResult<List<Supermarket>> listSupermarkets({
    required String city,
    int? limit,
  });

  FutureResult<Supermarket> getSupermarket(String id);
}
