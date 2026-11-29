import 'package:flutter/material.dart';

import '../../styles/style.dart';
import '../../utils/token_storage.dart';

import '../../components/app_bar.dart';
import '../../components/navigation_menu.dart';
import '../../components/dashboard_skeleton.dart';

import '../../components/home_page/services/category_section.dart';
import '../../components/home_page/services/product_section.dart';

import '../../routes/app_routes.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  String? token;
  String? selectedCategoryId;

  // Navigation
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    checkToken();
  }

  // Check token
  Future<void> checkToken() async {
    final savedToken = await TokenStorage.getToken();

    if (!mounted) return;

    if (savedToken == null || savedToken.isEmpty) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.welcome,
        (route) => false,
      );
      return;
    }

    setState(() {
      token = savedToken;
    });
  }

  // Navigation
  void onNavigationTap(int index) {
    switch (index) {
      case 0:
        // Already on Products
        setState(() {
          selectedIndex = 0;
        });
        break;

      case 1:
        // Orders (belum dibuat)
        setState(() {
          selectedIndex = 0;
        });
        break;

      case 2:
        // Home
        Navigator.pushReplacementNamed(context, AppRoutes.home);
        break;

      case 3:
        // Notifications (belum dibuat)
        setState(() {
          selectedIndex = 0;
        });
        break;

      case 4:
        // Profile (belum dibuat)
        setState(() {
          selectedIndex = 0;
        });
        break;
    }
  }

  // Category selection
  void onCategorySelected(String? categoryId) {
    setState(() {
      selectedCategoryId = categoryId;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (token == null) {
      return const Scaffold(body: DashboardHomeSkeleton());
    }

    return Scaffold(
      backgroundColor: AppStyle.background,

      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(56),
        child: Appbar(),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text('Products', style: AppStyle.heading),

              const SizedBox(height: 8),

              Text(
                'Find the raw materials your business needs.',
                style: AppStyle.caption,
              ),

              const SizedBox(height: 24),

              // Categories
              CategorySection(onCategorySelected: onCategorySelected),

              const SizedBox(height: 20),

              // Product List
              ProductSection(categoryId: selectedCategoryId),
            ],
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: NavigationMenu(index: selectedIndex, onTap: onNavigationTap),
      ),
    );
  }
}
