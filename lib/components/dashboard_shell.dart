import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../styles/style.dart';
import '../routes/app_routes.dart';
import '../pages/products/products_page.dart';
import '../pages/notifications/notifications_page.dart';
import 'app_bar.dart';
import 'navigation_menu.dart';
import '_pages/home_page.dart';

/// A single shared shell for the three bottom-nav tabs (Products, Home,
/// Notifications).
///
/// Keeping the navigation menu, app bar, and scaffold in one place means
/// `CurvedNavigationBar` is only ever mounted once and its `selectedIndex`
/// is updated in place instead of being recreated on every tab switch.
/// This is what makes the bottom nav animation smooth.
class DashboardShell extends StatefulWidget {
  final int initialIndex;

  const DashboardShell({super.key, this.initialIndex = 2});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  late int selectedIndex;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex;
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

  Widget _buildTabContent(int index) {
    switch (index) {
      case 0:
        return const ProductsPage();
      case 3:
        return const NotificationsPage();
      case 1:
      case 2:
      case 4:
      default:
        return HomeContent(
          onViewAll: _switchToProducts,
          onProductTap: _openProductDetail,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(56),
        child: Appbar(logout: true),
      ),
      body: SafeArea(child: _buildTabContent(selectedIndex)),
      bottomNavigationBar: SafeArea(
        child: NavigationMenu(index: selectedIndex, onTap: _onTabTapped),
      ),
    );
  }
}
