import 'package:go_router/go_router.dart';

import '../components/dashboard_shell.dart';
import '../pages/auth/welcome_page.dart';
import '../pages/auth/login_page.dart';
import '../pages/auth/register_page.dart';
import '../pages/orders/order_detail_page.dart';
import '../pages/products/product_detail_page.dart';
import '../pages/products/create_product_page.dart';
import '../pages/products/edit_product_page.dart';
import '../pages/products/inventory_page.dart';
import '../pages/no_connection_page.dart';

class AppRoutes {
  AppRoutes._();

  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String products = '/products';
  static const String productDetail = '/product-detail';
  static const String createProduct = '/products/create';
  static const String editProduct = '/products/edit';
  static const String inventory = '/inventory';
  static const String orders = '/orders';
  static const String orderDetail = '/orders/:id';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String noConnection = '/no-connection';
}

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
        builder: (context, state) => ProductDetailPage(product: state.extra),
      ),
      GoRoute(
        path: AppRoutes.createProduct,
        name: 'createProduct',
        builder: (context, state) => const CreateProductPage(),
      ),
      GoRoute(
        path: AppRoutes.editProduct,
        name: 'editProduct',
        builder: (context, state) => EditProductPage(product: state.extra),
      ),
      GoRoute(
        path: AppRoutes.inventory,
        name: 'inventory',
        builder: (context, state) => const InventoryPage(),
      ),
      GoRoute(
        path: AppRoutes.orders,
        name: 'orders',
        builder: (context, state) => const DashboardShell(initialIndex: 1),
      ),
      GoRoute(
        path: AppRoutes.orderDetail,
        name: 'orderDetail',
        builder: (context, state) =>
            OrderDetailPage(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        name: 'notifications',
        builder: (context, state) => const DashboardShell(initialIndex: 3),
      ),
      GoRoute(
        path: AppRoutes.noConnection,
        name: 'noConnection',
        builder: (context, state) => const NoConnectionPage(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: 'profile',
        builder: (context, state) => const DashboardShell(initialIndex: 4),
      ),
    ],
  );
}
