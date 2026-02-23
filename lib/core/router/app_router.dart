import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/auth/register_page.dart';
import '../../presentation/pages/home/home_page.dart';
import '../../presentation/pages/onboarding/onboarding_page.dart';
import '../../presentation/pages/scanner/scanner_page.dart';
import '../../presentation/pages/profile/profile_page.dart';
import '../../presentation/pages/shopping_list/shopping_lists_page.dart';
import '../../presentation/pages/shopping_list/shopping_list_detail_page.dart';
import '../../presentation/pages/shopping_list/create_shopping_list_page.dart';
import '../../presentation/pages/shopping_list/add_item_page.dart';
import '../../presentation/pages/shopping_list/add_product_unified_page.dart';
import '../../presentation/pages/history/price_history_page.dart';
import '../../presentation/pages/comparison/price_comparison_page.dart';
import '../../presentation/pages/supermarket/supermarket_activity_page.dart';
import '../../presentation/pages/supermarket/add_price_to_store_page.dart';
import '../../presentation/pages/welcome/welcome_page.dart';
import '../../presentation/providers/auth_providers.dart';
import '../../presentation/widgets/main_scaffold.dart';

final _onboardingKey = 'onboarding_done';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(firebaseAuthProvider);

  return GoRouter(
    initialLocation: '/welcome',
    redirect: (context, state) async {
      final isAuthenticated = authState.value != null;
      final location = state.matchedLocation;
      final isPublicRoute = location == '/welcome' ||
          location == '/login' ||
          location == '/register';

      if (!isAuthenticated && !isPublicRoute) {
        return '/welcome';
      }

      if (isAuthenticated && isPublicRoute) {
        final prefs = await SharedPreferences.getInstance();
        final onboardingDone = prefs.getBool(_onboardingKey) ?? false;
        if (!onboardingDone) return '/onboarding';
        return '/home';
      }

      if (isAuthenticated && location == '/onboarding') {
        final prefs = await SharedPreferences.getInstance();
        final onboardingDone = prefs.getBool(_onboardingKey) ?? false;
        if (onboardingDone) return '/home';
      }

      return null;
    },
    routes: [
      // Welcome / Landing
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        builder: (context, state) => const WelcomePage(),
      ),

      // Auth Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),

      // Main app with bottom navigation
      ShellRoute(
        builder: (context, state, child) =>
            MainScaffold(state: state, child: child),
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/scanner',
            name: 'scanner',
            builder: (context, state) => const ScannerPage(),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const ProfilePage(),
          ),
          GoRoute(
            path: '/shopping-lists',
            name: 'shopping-lists',
            builder: (context, state) => const ShoppingListsPage(),
            routes: [
              GoRoute(
                path: 'create',
                name: 'create-shopping-list',
                builder: (context, state) => const CreateShoppingListPage(),
              ),
              GoRoute(
                path: ':id',
                name: 'shopping-list-detail',
                builder: (context, state) => ShoppingListDetailPage(
                  listId: state.pathParameters['id']!,
                ),
                routes: [
                  GoRoute(
                    path: 'add-item',
                    name: 'add-item',
                    builder: (context, state) => AddProductUnifiedPage(
                      listId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // Price History
      GoRoute(
        path: '/history',
        name: 'history',
        builder: (context, state) => const PriceHistoryPage(),
      ),
      GoRoute(
        path: '/products/:id/history',
        name: 'product-history',
        builder: (context, state) => PriceHistoryPage(
          productId: state.pathParameters['id'],
        ),
      ),

      // Price Comparison
      GoRoute(
        path: '/compare',
        name: 'compare',
        builder: (context, state) => const PriceComparisonPage(),
      ),
      GoRoute(
        path: '/products/:id/compare',
        name: 'product-compare',
        builder: (context, state) => PriceComparisonPage(
          productId: state.pathParameters['id'],
        ),
      ),

      // Supermercado – atividade (produtos/preços recentes)
      GoRoute(
        path: '/supermarkets/:id/activity',
        name: 'supermarket-activity',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final name = state.uri.queryParameters['name'] ?? 'Supermercado';
          final city = state.uri.queryParameters['city'] ?? '';
          return SupermarketActivityPage(
            supermarketId: id,
            supermarketName: name,
            city: city,
          );
        },
        routes: [
          GoRoute(
            path: 'add-price',
            name: 'add-price-to-store',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              final name = state.uri.queryParameters['name'] ?? 'Supermercado';
              return AddPriceToStorePage(
                supermarketId: id,
                supermarketName: name,
              );
            },
          ),
        ],
      ),
    ],
  );
});
