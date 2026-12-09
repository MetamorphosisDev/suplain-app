import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/widgets/status/no_connection_page.dart';
import 'package:suplain_application/core/routing/dashboard_shell.dart';

import 'package:suplain_application/features/auth/supplier_data/supplier_business_information_page.dart';
import 'package:suplain_application/features/auth/supplier_data/supplier_business_profile_page.dart';
import 'package:suplain_application/features/auth/welcome_page.dart';
import 'package:suplain_application/features/auth/login_page.dart';
import 'package:suplain_application/features/auth/register_page.dart';

import 'package:suplain_application/features/supplier/products/supplier_create_product_page.dart';
import 'package:suplain_application/features/supplier/products/supplier_edit_product_page.dart';
import 'package:suplain_application/features/supplier/products/supplier_product_detail_page.dart';
import 'package:suplain_application/features/supplier/inventory/supplier_inventory_page.dart';
import 'package:suplain_application/features/supplier/orders/supplier_order_detail_page.dart';

import 'package:suplain_application/features/owner/catalog/owner_product_detail_page.dart';
import 'package:suplain_application/features/owner/orders/owner_order_detail_page.dart';
import 'package:suplain_application/features/owner/store/pages/supplier_store_page.dart';
import 'package:suplain_application/features/owner/payments/payment_method_page.dart';
import 'package:suplain_application/features/owner/payments/payment_processing_page.dart';
import 'package:suplain_application/features/owner/payments/payment_status_page.dart';
import 'package:suplain_application/features/owner/payments/payment_history_page.dart';
import 'package:suplain_application/features/owner/payments/refund_request_page.dart';
import 'package:suplain_application/features/owner/payments/refund_history_page.dart';

import 'package:suplain_application/api/services/role_service.dart';
import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';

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

  static const String supplierBusinessProfile = '/supplier/business-profile';

  static const String supplierBusinessInformation =
      '/supplier/business-information';

  // Payment routes
  static const String paymentMethod = '/payments/:orderId';
  static const String paymentProcessing = '/payments/:orderId/processing';
  static const String paymentStatus = '/payments/:orderId/status';
  static const String paymentHistory = '/payments/history';

  // Refund routes
  static const String refundRequest = '/refund/request';
  static const String refundHistory = '/refund/history';

  // Supplier store page (owner)
  static const String supplierStore = '/owner/store/:supplierId';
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
        path: AppRoutes.supplierBusinessProfile,
        name: 'supplierBusinessProfile',
        builder: (context, state) => const SupplierBusinessProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.supplierBusinessInformation,
        name: 'supplierBusinessInformation',
        builder: (context, state) => SupplierBusinessInformationPage(
          establishedYear: state.extra as int,
        ),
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

      // Role-aware product detail
      GoRoute(
        path: AppRoutes.productDetail,
        name: 'productDetail',
        builder: (context, state) {
          return _RoleAwareProductDetailPage(product: state.extra);
        },
      ),

      GoRoute(
        path: AppRoutes.createProduct,
        name: 'createProduct',
        builder: (context, state) => const SupplierCreateProductPage(),
      ),
      GoRoute(
        path: AppRoutes.editProduct,
        name: 'editProduct',
        builder: (context, state) =>
            SupplierEditProductPage(product: state.extra),
      ),
      GoRoute(
        path: AppRoutes.inventory,
        name: 'inventory',
        builder: (context, state) => const SupplierInventoryPage(),
      ),
      GoRoute(
        path: AppRoutes.orders,
        name: 'orders',
        builder: (context, state) => const DashboardShell(initialIndex: 1),
      ),

      // Role-aware order detail
      GoRoute(
        path: AppRoutes.orderDetail,
        name: 'orderDetail',
        builder: (context, state) {
          return _RoleAwareOrderDetailPage(
            orderId: state.pathParameters['id']!,
          );
        },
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

      // Payment routes
      GoRoute(
        path: AppRoutes.paymentMethod,
        name: 'paymentMethod',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final orderId = state.pathParameters['orderId']!;
          final orderAmount = (extra?['orderAmount'] as num?)?.toInt() ?? 0;

          return PaymentMethodPage(orderId: orderId, orderAmount: orderAmount);
        },
      ),
      GoRoute(
        path: AppRoutes.paymentProcessing,
        name: 'paymentProcessing',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final orderId = state.pathParameters['orderId']!;
          final orderAmount = (extra?['orderAmount'] as num?)?.toInt() ?? 0;
          final redirectUrl = extra?['redirectUrl'] as String? ?? '';

          return PaymentProcessingPage(
            orderId: orderId,
            orderAmount: orderAmount,
            redirectUrl: redirectUrl,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.paymentStatus,
        name: 'paymentStatus',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final orderId = state.pathParameters['orderId']!;
          final orderAmount = (extra?['orderAmount'] as num?)?.toInt() ?? 0;
          final paymentStatus = extra?['paymentStatus'] as String? ?? 'pending';
          final paymentData =
              extra?['paymentData'] as Map<String, dynamic>? ?? {};

          return PaymentStatusPage(
            orderId: orderId,
            orderAmount: orderAmount,
            initialPaymentStatus: paymentStatus,
            initialPaymentData: paymentData,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.paymentHistory,
        name: 'paymentHistory',
        builder: (context, state) => const PaymentHistoryPage(),
      ),

      // Refund routes
      GoRoute(
        path: AppRoutes.refundRequest,
        name: 'refundRequest',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;

          return RefundRequestPage(
            paymentId: extra?['paymentId'] as String? ?? '',
            maxAmount: (extra?['maxAmount'] as num?)?.toInt() ?? 0,
            orderId: extra?['orderId'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.refundHistory,
        name: 'refundHistory',
        builder: (context, state) => const RefundHistoryPage(),
      ),

      // Supplier store page (owner)
      GoRoute(
        path: AppRoutes.supplierStore,
        name: 'supplierStore',
        builder: (context, state) {
          return SupplierStorePage(
            supplierId: state.pathParameters['supplierId'] ?? '',
          );
        },
      ),
    ],
  );
}

class _RoleAwareProductDetailPage extends StatefulWidget {
  final dynamic product;

  const _RoleAwareProductDetailPage({required this.product});

  @override
  State<_RoleAwareProductDetailPage> createState() =>
      _RoleAwareProductDetailPageState();
}

class _RoleAwareProductDetailPageState
    extends State<_RoleAwareProductDetailPage> {
  late final Future<String?> _roleFuture;

  @override
  void initState() {
    super.initState();
    _roleFuture = RoleService.getCurrentUserRole();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _roleFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: AppStyle.background,
            body: FullPageShimmer(),
          );
        }

        switch (snapshot.data) {
          case 'owner':
            return OwnerProductDetailPage(product: widget.product);

          case 'supplier':
            return SupplierProductDetailPage(product: widget.product);

          default:
            return _InvalidSessionPage();
        }
      },
    );
  }
}

class _RoleAwareOrderDetailPage extends StatefulWidget {
  final String orderId;

  const _RoleAwareOrderDetailPage({required this.orderId});

  @override
  State<_RoleAwareOrderDetailPage> createState() =>
      _RoleAwareOrderDetailPageState();
}

class _RoleAwareOrderDetailPageState extends State<_RoleAwareOrderDetailPage> {
  late final Future<String?> _roleFuture;

  @override
  void initState() {
    super.initState();
    _roleFuture = RoleService.getCurrentUserRole();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _roleFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: AppStyle.background,
            body: FullPageShimmer(),
          );
        }

        switch (snapshot.data) {
          case 'owner':
            return OwnerOrderDetailPage(orderId: widget.orderId);

          case 'supplier':
            return SupplierOrderDetailPage(orderId: widget.orderId);

          default:
            return _InvalidSessionPage();
        }
      },
    );
  }
}

class _InvalidSessionPage extends StatelessWidget {
  const _InvalidSessionPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(AppStyle.space6),
            child: Text(
              'Invalid session. Please sign in again.',
              textAlign: TextAlign.center,
              style: AppStyle.bodyMd,
            ),
          ),
        ),
      ),
    );
  }
}
