import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';

import 'package:suplain_application/api/services/role_service.dart';

import 'package:suplain_application/core/widgets/navigation/app_bar.dart';
import 'package:suplain_application/core/widgets/navigation/navigation_menu.dart';
import 'package:suplain_application/core/routing/app_routes.dart';

import 'package:suplain_application/features/owner/dashboard/owner_home_content.dart';
import 'package:suplain_application/features/supplier/dashboard/supplier_home_dashboard.dart';
import 'package:suplain_application/features/owner/catalog/owner_catalog_page.dart';
import 'package:suplain_application/features/supplier/products/supplier_products_page.dart';
import 'package:suplain_application/shared/notifications/notifications_page.dart';
import 'package:suplain_application/features/owner/profile/owner_profile_page.dart';
import 'package:suplain_application/features/supplier/profile/supplier_profile_page.dart';
import 'package:suplain_application/features/owner/orders/owner_order_page.dart';
import 'package:suplain_application/features/supplier/orders/supplier_order_page.dart';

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

    if (!mounted) return;

    setState(() {
      currentUserRole = role;
      _isRoleLoaded = true;
    });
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

  void _openSupplierInventory() {
    context.push(AppRoutes.inventory);
  }

  bool get isSupplier => RoleService.isSupplier(currentUserRole);

  bool get isOwner => RoleService.isOwner(currentUserRole);

  Widget _buildTabContent(int index) {
    if (isSupplier) {
      return _buildSupplierTabContent(index);
    }

    if (isOwner) {
      return _buildOwnerTabContent(index);
    }

    return const SizedBox.shrink();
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

      case 3:
        return const NotificationsPage();

      case 4:
        return const SupplierProfilePage();

      case 2:
      default:
        return SupplierHomeDashboard(
          onNavigateToProducts: _switchToProducts,
          onNavigateToOrders: () {
            setState(() {
              selectedIndex = 1;
            });
          },
          onNavigateToInventory: _openSupplierInventory,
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

        case 4:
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
        body: const FullPageShimmer(),
      );
    }

    if (!isOwner && !isSupplier) {
      return Scaffold(
        backgroundColor: AppStyle.background,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppStyle.space6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 40,
                    color: AppStyle.textSecondary,
                  ),
                  const SizedBox(height: AppStyle.space3),
                  Text(
                    'Sesi tidak valid',
                    style: AppStyle.headingSm,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppStyle.space2),
                  Text(
                    'Silakan masuk kembali untuk melanjutkan.',
                    style: AppStyle.bodyMd.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppStyle.space4),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.welcome),
                    child: const Text('Kembali ke halaman awal'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final appBarTitle = _getAppBarTitle();

    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Appbar(logout: true, title: appBarTitle, showLogo: true),
      ),
      body: SafeArea(child: _buildTabContent(selectedIndex)),
      bottomNavigationBar: SafeArea(
        child: NavigationMenu(index: selectedIndex, onTap: _onTabTapped),
      ),
    );
  }
}
