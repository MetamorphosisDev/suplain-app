import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../styles/style.dart';
import '../routes/app_routes.dart';
import '../pages/orders/order_page.dart';
import '../pages/products/products_page.dart';
import '../pages/notifications/notifications_page.dart';
import '../pages/profile/profile_page.dart';
import 'app_bar.dart';
import 'navigation_menu.dart';
import 'home/home_content.dart';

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

  @override
  Widget build(BuildContext context) {
    String? appBarTitle;
    switch (selectedIndex) {
      case 1:
        appBarTitle = 'Pesanan';
        break;
      case 4:
        appBarTitle = 'Profile';
        break;
    }

    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Appbar(logout: true, title: appBarTitle),
      ),
      body: SafeArea(child: _buildTabContent(selectedIndex)),
      bottomNavigationBar: SafeArea(
        child: NavigationMenu(index: selectedIndex, onTap: _onTabTapped),
      ),
    );
  }
}
