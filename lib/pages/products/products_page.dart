import 'package:flutter/material.dart';

import '../../styles/style.dart';
import '../../utils/token_storage.dart';

import '../../components/app_bar.dart';
import '../../components/navigation_menu.dart';
import '../../components/dashboard_skeleton.dart';
import '../../components/skeleton_loading.dart';
import '../../components/products/product_card.dart';

import '../../api/services/product_service.dart';
import '../../api/services/category_service.dart';
import '../../api/services/product_units_service.dart';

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

  // Product data
  List<dynamic> products = [];
  List<dynamic> categories = [];
  List<dynamic> productUnits = [];
  String? selectedCategoryId;
  bool isLoading = true;
  String? errorMessage;

  // Search
  final _searchController = TextEditingController();
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    checkToken();
    loadCategories();
    loadProductUnits();
    loadProducts();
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
      // Ignore; the catalog still works without category names.
    }
  }

  // Load product units from API
  Future<void> loadProductUnits() async {
    try {
      final response = await ProductunitsService.getAllProductUnits();
      if (!mounted) return;
      setState(() {
        productUnits = _asList(response);
      });
    } catch (error) {
      // Ignore; unit labels simply stay empty.
    }
  }

  // Load products from API
  Future<void> loadProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = selectedCategoryId == null
          ? await ProductService.getAllProducts()
          : await ProductService.getProductsByCategory(selectedCategoryId!);

      if (!mounted) return;

      setState(() {
        products = _asList(response);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        products = [];
        errorMessage = 'Failed to load products. Please check your connection.';
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // Refresh the catalog
  Future<void> _onRefresh() async {
    await loadProducts();
  }

  // Apply the selected category
  void _onCategorySelected(String? categoryId) {
    if (selectedCategoryId == categoryId) return;

    setState(() {
      selectedCategoryId = categoryId;
    });

    loadProducts();
  }

  // Handle search input
  void _onSearchChanged(String value) {
    setState(() {
      searchQuery = value;
    });
  }

  // Handle search submit
  void _onSearchSubmitted() {
    // Filtering is done locally against the already-loaded list.
  }

  // Filter products by the search query
  List<dynamic> _filterProducts() {
    if (searchQuery.isEmpty) return products;

    final query = searchQuery.toLowerCase();

    return products.where((product) {
      final name = (product['name'] ?? '').toString().toLowerCase();
      return name.contains(query);
    }).toList();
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

  // Search bar
  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: _onSearchChanged,
      onSubmitted: (value) => _onSearchSubmitted(),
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

  // Product grid
  Widget _buildProductGrid(List<dynamic> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (context, index) {
        final product = items[index];

        return ProductCard(
          product: product,
          productUnits: productUnits,
          categories: categories,
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRoutes.productDetail,
              arguments: product,
            );
          },
        );
      },
    );
  }

  // Loading state
  Widget _buildLoading() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemBuilder: (context, index) {
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonLoading(
              height: 140,
              width: double.infinity,
              borderRadius: 16,
            ),
            SizedBox(height: 10),
            SkeletonLoading(height: 12, width: 120),
            SizedBox(height: 8),
            SkeletonLoading(height: 12, width: 80),
          ],
        );
      },
    );
  }

  // Empty state
  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 56,
              color: AppStyle.textSecondary.withAlpha(120),
            ),
            const SizedBox(height: 16),
            Text(
              searchQuery.isNotEmpty
                  ? 'No products match your search.'
                  : 'No products available.',
              style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Error state
  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 56,
              color: AppStyle.error.withAlpha(120),
            ),
            const SizedBox(height: 16),
            Text(
              errorMessage ?? 'Failed to load products.',
              style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: loadProducts,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppStyle.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (token == null) {
      return const Scaffold(body: DashboardHomeSkeleton());
    }

    final filtered = _filterProducts();

    return Scaffold(
      backgroundColor: AppStyle.background,

      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(56),
        child: Appbar(),
      ),

      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: AppStyle.primary,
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
              const SizedBox(height: 20),

              // Search bar
              _buildSearchBar(),
              const SizedBox(height: 16),

              // Category filter
              if (isLoading && categories.isEmpty)
                const SkeletonLoading(height: 44, borderRadius: 12)
              else
                _buildCategoryChips(),
              const SizedBox(height: 20),

              // Product list
              if (isLoading)
                _buildLoading()
              else if (errorMessage != null)
                _buildError()
              else if (filtered.isEmpty)
                _buildEmpty()
              else
                _buildProductGrid(filtered),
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
