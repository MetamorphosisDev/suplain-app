import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_style.dart';
import '../../../../api/services/role_service.dart';
import '../widgets/navigation/app_bar.dart';
import '../widgets/navigation/navigation_menu.dart';
import 'app_routes.dart';

import '../../features/owner/dashboard/components/owner_home_content.dart';
import '../../features/supplier/dashboard/components/supplier_home_dashboard.dart';
import '../../features/owner/catalog/pages/owner_catalog_page.dart';
import '../../features/supplier/products/pages/supplier_products_page.dart';
import '../../features/supplier/inventory/pages/supplier_inventory_page.dart';
import '../../shared/notifications/pages/notifications_page.dart';
import '../../features/owner/profile/pages/owner_profile_page.dart';
import '../../features/supplier/profile/pages/supplier_profile_page.dart';
import '../../features/owner/orders/pages/owner_order_page.dart';
import '../../features/supplier/orders/pages/supplier_order_page.dart';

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
        return const OwnerCatalogPage();
      case 1:
        return const OwnerOrderPage();
      case 3:
        return const NotificationsPage();
      case 4:
        return const OwnerProfilePage();
      case 2:
      default:
        return OwnerHomeContent(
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
        return const SupplierOrderPage();
      case 2:
        return SupplierHomeDashboard(
          onNavigateToProducts: _switchToProducts,
          onNavigateToOrders: () => setState(() => selectedIndex = 1),
          onNavigateToInventory: () => setState(() => selectedIndex = 3),
          onProductTap: _openProductDetail,
        );
      case 3:
        return const SupplierInventoryPage();
      case 4:
        return const NotificationsPage();
      case 5:
        return const SupplierProfilePage();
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
        return 'Profil';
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