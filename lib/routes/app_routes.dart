import 'package:flutter/material.dart';

import '../pages/auth/welcome_page.dart';
import '../pages/auth/login_page.dart';
import '../pages/auth/register_page.dart';
import '../pages/dashboard/home_page.dart';
import '../pages/products/products_page.dart';
import '../pages/products/product_detail_page.dart';
import '../pages/notifications/notifications_page.dart';

class AppRoutes {
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const products = '/products';
  static const productDetail = '/product-detail';
  static const notifications = '/notifications';

  static final Map<String, WidgetBuilder> routes = {
    welcome: (context) => const WelcomeScreenPage(),
    login: (context) => const LoginPage(),
    register: (context) => const RegisterPage(),
    home: (context) => const HomePage(),
    products: (context) => const ProductsPage(),
    // Product detail receives its product via route arguments (the tapped
    // product map) and passes it through the page constructor.
    productDetail: (context) {
      final args = ModalRoute.of(context)?.settings.arguments;
      final product = (args is Map && args.isNotEmpty) ? args : {};
      return ProductDetailPage(product: product);
    },
    notifications: (context) => const NotificationsPage(),
  };
}
