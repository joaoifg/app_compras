import '../../core/utils/result.dart';
import '../entities/product.dart';

abstract class ProductRepository {
  FutureResult<Product> createProduct({
    required String name,
    required String barcode,
    String? brand,
    String? category,
  });

  FutureResult<Product> getProductByBarcode(String barcode);

  FutureResult<List<Product>> searchProducts(String query, {int? limit});

  FutureResult<Product> getProduct(String id);
}
