import 'package:go_router/go_router.dart';

import '../components/dashboard_shell.dart';
import '../pages/auth/welcome_page.dart';
import '../pages/auth/login_page.dart';
import '../pages/auth/register_page.dart';
import '../pages/products/product_detail_page.dart';

/// Centralized route path constants.
class AppRoutes {
  AppRoutes._();

  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String products = '/products';
  static const String productDetail = '/product-detail';
  static const String notifications = '/notifications';
}

/// Builds a GoRouter instance.
///
/// [initialLocation] is passed in so that the caller (main.dart) can
/// decide whether to start at /welcome or /home based on the stored
/// token. This mirrors the original app.dart FutureBuilder behaviour.
///
/// Dashboard routes (`/home`, `/products`, `/notifications`) all render
/// [DashboardShell] with a different [DashboardShell.initialIndex], so
/// the bottom navigation bar is mounted once and tab switches happen
/// in place without remounting the shell.
GoRouter buildAppRouter({required String initialLocation}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        name: 'welcome',
        builder: (context, state) => const WelcomeScreenPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const DashboardShell(initialIndex: 2),
      ),
      GoRoute(
        path: AppRoutes.products,
        name: 'products',
        builder: (context, state) => const DashboardShell(initialIndex: 0),
      ),
      GoRoute(
        path: AppRoutes.productDetail,
        name: 'productDetail',
        builder: (context, state) {
          // The full product map is passed via state.extra.
          final product = state.extra;
          return ProductDetailPage(product: product);
        },
      ),
      GoRoute(
        path: AppRoutes.notifications,
        name: 'notifications',
        builder: (context, state) => const DashboardShell(initialIndex: 3),
      ),
    ],
  );
}
