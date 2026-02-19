import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/remote/api_client.dart';
import '../../data/datasources/remote/auth_remote_datasource.dart';
import '../../data/datasources/local/user_local_datasource.dart';
import '../../data/datasources/local/shopping_list_local_datasource.dart';
import '../../data/datasources/local/recent_products_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../data/repositories/price_repository_impl.dart';
import '../../data/repositories/supermarket_repository_impl.dart';
import '../../data/repositories/shopping_list_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/repositories/price_repository.dart';
import '../../domain/repositories/supermarket_repository.dart';
import '../../domain/repositories/shopping_list_repository.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/location_service.dart';
import 'package:geolocator/geolocator.dart';

// Dio Provider with auth interceptor
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: AppConstants.apiBaseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  ));

  // Add interceptor for Firebase auth token
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final token = await user.getIdToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      }
      return handler.next(options);
    },
    onError: (error, handler) async {
      // Handle 401 errors (token expired)
      if (error.response?.statusCode == 401) {
        // Refresh token and retry
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await user.getIdToken(true); // Force refresh
          return handler.reject(error);
        }
      }
      return handler.next(error);
    },
  ));

  return dio;
});

// API Client Provider
final apiClientProvider = Provider<ApiClient>((ref) {
  final dio = ref.watch(dioProvider);
  return ApiClient(dio, baseUrl: AppConstants.apiBaseUrl);
});

// Data Sources
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(FirebaseAuth.instance);
});

final userLocalDataSourceProvider = Provider<UserLocalDataSource>((ref) {
  return UserLocalDataSourceImpl();
});

final shoppingListLocalDataSourceProvider =
    Provider<ShoppingListLocalDataSource>((ref) {
  return ShoppingListLocalDataSourceImpl();
});

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) {
  return SharedPreferences.getInstance();
});

final recentProductsDataSourceProvider =
    FutureProvider<RecentProductsDataSource>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return RecentProductsDataSource(prefs);
});

final recentProductNamesProvider = FutureProvider<List<String>>((ref) async {
  final ds = await ref.watch(recentProductsDataSourceProvider.future);
  return ds.getRecentNames();
});

// Repositories
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.read(authRemoteDataSourceProvider),
    ref.read(apiClientProvider),
    ref.read(userLocalDataSourceProvider),
  );
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(ref.read(apiClientProvider));
});

final priceRepositoryProvider = Provider<PriceRepository>((ref) {
  return PriceRepositoryImpl(ref.read(apiClientProvider));
});

final supermarketRepositoryProvider = Provider<SupermarketRepository>((ref) {
  return SupermarketRepositoryImpl(ref.read(apiClientProvider));
});

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

/// Posição atual do usuário (null se sem permissão ou indisponível).
final currentPositionProvider = FutureProvider<Position?>((ref) async {
  final service = ref.read(locationServiceProvider);
  return service.getCurrentPosition();
});

final shoppingListRepositoryProvider = Provider<ShoppingListRepository>((ref) {
  return ShoppingListRepositoryImpl(
    ref.read(apiClientProvider),
    ref.read(shoppingListLocalDataSourceProvider),
  );
});
