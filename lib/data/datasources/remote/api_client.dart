import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../core/constants/app_constants.dart';
import '../../models/user_model.dart';
import '../../models/product_model.dart';
import '../../models/price_model.dart';
import '../../models/supermarket_model.dart';
import '../../models/nearby_supermarket_model.dart';
import '../../models/shopping_list_model.dart';
import '../../models/user_score_model.dart';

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

  @POST('/prices/{priceId}/confirm')
  Future<Map<String, dynamic>> confirmPrice(@Path('priceId') String priceId);

  @POST('/prices/{priceId}/reject')
  Future<Map<String, dynamic>> rejectPrice(@Path('priceId') String priceId);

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

  @GET('/supermarkets/nearby')
  Future<List<NearbySupermarketModel>> getNearbySupermarkets(
    @Query('lat') double lat,
    @Query('lng') double lng, {
    @Query('radius') double? radius,
    @Query('sort') String? sort,
  });

  @GET('/supermarkets/for-me')
  Future<List<NearbySupermarketModel>> getSupermarketsForMe({
    @Query('city') String? city,
    @Query('lat') double? lat,
    @Query('lng') double? lng,
    @Query('radius') double? radius,
    @Query('sort') String? sort,
  });

  @GET('/supermarkets/{id}/promotions')
  Future<List<Map<String, dynamic>>> getStorePromotions(
    @Path('id') String id,
    @Query('city') String city, {
    @Query('days') int? days,
  });

  @GET('/supermarkets/{id}/activity')
  Future<Response<dynamic>> getSupermarketActivity(
    @Path('id') String id, {
    @Query('hours') int? hours,
  });

  // Shopping List endpoints
  @GET('/shopping-lists')
  Future<List<ShoppingListModel>> getShoppingLists();

  @POST('/shopping-lists')
  Future<ShoppingListModel> createShoppingList(
      @Body() Map<String, dynamic> data);

  @GET('/shopping-lists/{id}')
  Future<ShoppingListModel> getShoppingListById(@Path('id') String id);

  @PUT('/shopping-lists/{id}')
  Future<ShoppingListModel> updateShoppingList(
    @Path('id') String id,
    @Body() Map<String, dynamic> data,
  );

  @DELETE('/shopping-lists/{id}')
  Future<void> deleteShoppingList(@Path('id') String id);

  @POST('/shopping-lists/{listId}/items')
  Future<Map<String, dynamic>> addItemToShoppingList(
    @Path('listId') String listId,
    @Body() Map<String, dynamic> data,
  );

  @PUT('/shopping-lists/{listId}/items/{itemId}')
  Future<Map<String, dynamic>> updateShoppingListItem(
    @Path('listId') String listId,
    @Path('itemId') String itemId,
    @Body() Map<String, dynamic> data,
  );

  @PUT('/shopping-lists/{listId}/items/{itemId}/toggle')
  Future<Map<String, dynamic>> toggleShoppingListItem(
    @Path('listId') String listId,
    @Path('itemId') String itemId,
  );

  @DELETE('/shopping-lists/{listId}/items/{itemId}')
  Future<void> deleteShoppingListItem(
    @Path('listId') String listId,
    @Path('itemId') String itemId,
  );

  @GET('/shopping-lists/{listId}/best-market')
  Future<Map<String, dynamic>> getBestMarketForList(
    @Path('listId') String listId,
    @Query('city') String city,
  );

  // Score / Gamification endpoints
  @GET('/scores/me')
  Future<UserScoreModel> getMyScore();

  @GET('/scores/leaderboard')
  Future<List<Map<String, dynamic>>> getLeaderboard(
    @Query('limit') int? limit,
  );

  @POST('/scores/add-points')
  Future<UserScoreModel> addPoints(@Body() Map<String, dynamic> data);

  // Notification endpoints
  @POST('/notifications/register-token')
  Future<Map<String, dynamic>> registerNotificationToken(
      @Body() Map<String, dynamic> data);

  @POST('/notifications/send')
  Future<Map<String, dynamic>> sendNotification(
      @Body() Map<String, dynamic> data);
}
