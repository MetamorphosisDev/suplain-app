import 'package:flutter/material.dart';

import '../../styles/style.dart';
import '../../utils/token_storage.dart';

import '../../components/app_bar.dart';
import '../../components/navigation_menu.dart';
import '../../components/dashboard_skeleton.dart';
import '../../components/skeleton_loading.dart';
import '../../components/home_page/services/product_section.dart';

import '../../api/services/category_service.dart';

import '../../routes/app_routes.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  String? token;

  // Navigation
  int selectedIndex = 0;

  // Category filter state
  List<dynamic> categories = [];
  String? selectedCategoryId;

  // Search
  final _searchController = TextEditingController();
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    checkToken();
    loadCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  // Load categories from API
  Future<void> loadCategories() async {
    try {
      final response = await CategoriesService.getAllCategories();
      if (!mounted) return;
      setState(() {
        categories = _asList(response);
      });
    } catch (error) {
      // Ignore; chips will simply show only "All".
    }
  }

  // Apply the selected category
  void _onCategorySelected(String? categoryId) {
    if (selectedCategoryId == categoryId) return;

    setState(() {
      selectedCategoryId = categoryId;
    });
  }

  // Handle search input
  void _onSearchChanged(String value) {
    setState(() {
      searchQuery = value;
    });
  }

  // Helper: unwrap the API response into a list.
  List<dynamic> _asList(dynamic response) {
    if (response is List) return response;
    if (response is Map) return (response['data'] ?? []) as List<dynamic>;
    return <dynamic>[];
  }

  // Navigation
  void onNavigationTap(int index) {
    switch (index) {
      case 0:
        // Already on Products
        break;

      case 2:
        // Home
        Navigator.pushReplacementNamed(context, AppRoutes.home);
        break;

      case 3:
        // Notifications
        Navigator.pushReplacementNamed(context, AppRoutes.notifications);
        break;

      case 1:
      case 4:
      default:
        // Orders / Profile (future phases) — stay on Products
        break;
    }

    setState(() => selectedIndex = index);
  }

  // Open the product detail page for the tapped product.
  void _openProductDetail(dynamic product) {
    Navigator.pushNamed(context, AppRoutes.productDetail, arguments: product);
  }

  // Search bar
  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: _onSearchChanged,
      style: AppStyle.body.copyWith(color: AppStyle.textPrimary),
      decoration: InputDecoration(
        hintText: 'Search products...',
        hintStyle: AppStyle.caption,
        prefixIcon: const Icon(Icons.search, color: AppStyle.textSecondary),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  _onSearchChanged('');
                },
                icon: const Icon(Icons.clear, color: AppStyle.textSecondary),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppStyle.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppStyle.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppStyle.secondary),
        ),
      ),
    );
  }

  // Category chips row
  Widget _buildCategoryChips() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          String? id;
          String name;

          if (index == 0) {
            id = null;
            name = 'All';
          } else {
            id = categories[index - 1]['id'].toString();
            name = categories[index - 1]['name'].toString();
          }

          final isSelected = selectedCategoryId == id;

          return GestureDetector(
            onTap: () => _onCategorySelected(id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppStyle.primary : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppStyle.primary : AppStyle.border,
                ),
              ),
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : Colors.black87,
                ),
              ),
            ),
          );
        },
      ),
    );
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

      body: RefreshIndicator(
        color: AppStyle.primary,
        onRefresh: () async {
          await loadCategories();
          setState(() {});
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          physics: const AlwaysScrollableScrollPhysics(),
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
              const SizedBox(height: 20),

              // Search bar
              _buildSearchBar(),
              const SizedBox(height: 16),

              // Category filter
              if (categories.isEmpty)
                const SkeletonLoading(height: 44, borderRadius: 12)
              else
                _buildCategoryChips(),
              const SizedBox(height: 20),

              // Product catalog (reused component)
              ProductSection(
                categoryId: selectedCategoryId,
                categories: categories,
                searchQuery: searchQuery,
                onProductTap: _openProductDetail,
              ),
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
