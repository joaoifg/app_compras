import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../core/constants/app_constants.dart';
import '../../models/user_model.dart';
import '../../models/product_model.dart';
import '../../models/price_model.dart';
import '../../models/supermarket_model.dart';

part 'api_client.g.dart';

@RestApi(baseUrl: AppConstants.baseUrl)
abstract class ApiClient {
  factory ApiClient(Dio dio, {String? baseUrl}) = _ApiClient;

  // Auth endpoints
  @POST('/auth/register')
  Future<UserModel> register(@Body() Map<String, dynamic> data);

  @GET('/auth/me')
  Future<UserModel> getCurrentUser();

  @PUT('/auth/me')
  Future<UserModel> updateCurrentUser(@Body() Map<String, dynamic> data);

  // Product endpoints
  @POST('/products')
  Future<ProductModel> createProduct(@Body() Map<String, dynamic> data);

  @GET('/products/barcode/{barcode}')
  Future<ProductModel> getProductByBarcode(@Path('barcode') String barcode);

  @GET('/products/search')
  Future<List<ProductModel>> searchProducts(
    @Query('query') String query,
    @Query('limit') int? limit,
  );

  @GET('/products/{id}')
  Future<ProductModel> getProduct(@Path('id') String id);

  // Price endpoints
  @POST('/prices')
  Future<PriceModel> createPrice(@Body() Map<String, dynamic> data);

  @GET('/prices/product/{productId}/history')
  Future<List<PriceModel>> getPriceHistory(
    @Path('productId') String productId,
    @Query('city') String city,
    @Query('days') int? days,
  );

  @GET('/prices/product/{productId}/compare')
  Future<List<Map<String, dynamic>>> comparePrices(
    @Path('productId') String productId,
    @Query('city') String city,
  );

  @GET('/prices/product/{productId}/lowest')
  Future<Map<String, dynamic>> getLowestPrice(
    @Path('productId') String productId,
    @Query('city') String city,
    @Query('days') int? days,
  );

  // Supermarket endpoints
  @POST('/supermarkets')
  Future<SupermarketModel> createSupermarket(@Body() Map<String, dynamic> data);

  @GET('/supermarkets')
  Future<List<SupermarketModel>> listSupermarkets(
    @Query('city') String city,
    @Query('limit') int? limit,
  );

  @GET('/supermarkets/{id}')
  Future<SupermarketModel> getSupermarket(@Path('id') String id);
}
