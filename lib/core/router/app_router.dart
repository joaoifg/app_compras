import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/auth/register_page.dart';
import '../../presentation/pages/home/home_page.dart';
import '../../presentation/pages/scanner/scanner_page.dart';
import '../../presentation/pages/profile/profile_page.dart';
import '../../presentation/pages/shopping_list/shopping_lists_page.dart';
import '../../presentation/pages/shopping_list/shopping_list_detail_page.dart';
import '../../presentation/pages/shopping_list/create_shopping_list_page.dart';
import '../../presentation/pages/shopping_list/add_item_page.dart';
import '../../presentation/pages/history/price_history_page.dart';
import '../../presentation/pages/comparison/price_comparison_page.dart';
import '../../presentation/providers/auth_providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(firebaseAuthProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isAuthenticated = authState.value != null;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      // Not authenticated and trying to access protected route
      if (!isAuthenticated && !isAuthRoute) {
        return '/login';
      }

      // Authenticated and trying to access auth route
      if (isAuthenticated && isAuthRoute) {
        return '/home';
      }

      return null; // No redirect needed
    },
    routes: [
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

      // Main Routes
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

      // Shopping Lists
      GoRoute(
        path: '/shopping-lists',
        name: 'shopping-lists',
        builder: (context, state) => const ShoppingListsPage(),
      ),
      GoRoute(
        path: '/shopping-lists/create',
        name: 'create-shopping-list',
        builder: (context, state) => const CreateShoppingListPage(),
      ),
      GoRoute(
        path: '/shopping-lists/:id',
        name: 'shopping-list-detail',
        builder: (context, state) => ShoppingListDetailPage(
          listId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/shopping-lists/:id/add-item',
        name: 'add-item',
        builder: (context, state) => AddItemPage(
          listId: state.pathParameters['id']!,
        ),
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
    ],
  );
});
