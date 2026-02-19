import '../../core/utils/result.dart';
import '../entities/supermarket.dart';
import '../entities/nearby_supermarket.dart';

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

  /// Supermercados para o usuário logado (prioriza onde ele compra).
  FutureResult<List<NearbySupermarket>> getSupermarketsForMe({
    String? city,
    double? lat,
    double? lng,
    double? radiusMeters,
    String? sort,
  });

  /// Supermercados próximos por coordenadas (lat/lng).
  FutureResult<List<NearbySupermarket>> getNearbySupermarkets({
    required double lat,
    required double lng,
    double? radiusMeters,
    String? sort,
  });

  /// Atividade recente da loja (produtos/preços registrados).
  FutureResult<Map<String, dynamic>> getSupermarketActivity(
    String supermarketId, {
    int? hours,
  });

  /// Promoções da loja (produtos com preço abaixo da média da cidade -10%).
  FutureResult<List<Map<String, dynamic>>> getStorePromotions(
    String supermarketId,
    String city, {
    int? days,
  });
}
