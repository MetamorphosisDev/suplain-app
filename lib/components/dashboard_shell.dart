import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../styles/style.dart';
import '../routes/app_routes.dart';
import '../pages/orders/order_page.dart';
import '../pages/products/products_page.dart';
import '../pages/products/supplier_products_page.dart';
import '../pages/products/inventory_page.dart';
import '../pages/notifications/notifications_page.dart';
import '../pages/profile/profile_page.dart';
import '../api/services/role_service.dart';
import 'app_bar.dart';
import 'navigation_menu.dart';
import 'home/home_content.dart';
import 'home/supplier_home_dashboard.dart';

class DashboardShell extends StatefulWidget {
  final int initialIndex;

  const DashboardShell({super.key, this.initialIndex = 2});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  late int selectedIndex;
  String? currentUserRole;
  bool _isRoleLoaded = false;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex;
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final role = await RoleService.getCurrentUserRole();
    if (mounted) {
      setState(() {
        currentUserRole = role;
        _isRoleLoaded = true;
      });
    }
  }

  void _onTabTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  void _switchToProducts() {
    setState(() {
      selectedIndex = 0;
    });
  }

  void _openProductDetail(dynamic product) {
    context.push(AppRoutes.productDetail, extra: product);
  }

  bool get isSupplier => RoleService.isSupplier(currentUserRole);
  bool get isOwner => RoleService.isOwner(currentUserRole);

  Widget _buildTabContent(int index) {
    if (isSupplier) {
      return _buildSupplierTabContent(index);
    }
    return _buildOwnerTabContent(index);
  }

  Widget _buildOwnerTabContent(int index) {
    switch (index) {
      case 0:
        return const ProductsPage();
      case 1:
        return const OrderPage();
      case 3:
        return const NotificationsPage();
      case 4:
        return const ProfilePage();
      case 2:
      default:
        return HomeContent(
          onViewAll: _switchToProducts,
          onProductTap: _openProductDetail,
        );
    }
  }

  Widget _buildSupplierTabContent(int index) {
    switch (index) {
      case 0:
        return const SupplierProductsPage();
      case 1:
        return const OrderPage();
      case 2:
        return SupplierHomeDashboard(
          onNavigateToProducts: _switchToProducts,
          onNavigateToOrders: () => setState(() => selectedIndex = 1),
          onNavigateToInventory: () => setState(() => selectedIndex = 3),
          onProductTap: _openProductDetail,
        );
      case 3:
        return const InventoryPage();
      case 4:
        return const NotificationsPage();
      case 5:
        return const ProfilePage();
      default:
        return SupplierHomeDashboard(
          onNavigateToProducts: _switchToProducts,
          onNavigateToOrders: () => setState(() => selectedIndex = 1),
          onNavigateToInventory: () => setState(() => selectedIndex = 3),
          onProductTap: _openProductDetail,
        );
    }
  }

  String? _getAppBarTitle() {
    if (isSupplier) {
      switch (selectedIndex) {
        case 0:
          return 'Produk Saya';
        case 1:
          return 'Pesanan Masuk';
        case 3:
          return 'Inventaris';
        case 5:
          return 'Profil';
        default:
          return null;
      }
    }
    switch (selectedIndex) {
      case 1:
        return 'Pesanan';
      case 4:
        return 'Profile';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isRoleLoaded) {
      return Scaffold(
        backgroundColor: AppStyle.background,
        body: const Center(child: CircularProgressIndicator(color: AppStyle.primary)),
      );
    }

    final appBarTitle = _getAppBarTitle();

    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Appbar(logout: true, title: appBarTitle),
      ),
      body: SafeArea(child: _buildTabContent(selectedIndex)),
      bottomNavigationBar: SafeArea(
        child: NavigationMenu(
          index: selectedIndex,
          onTap: _onTabTapped,
          userRole: currentUserRole,
        ),
      ),
    );
  }
}
