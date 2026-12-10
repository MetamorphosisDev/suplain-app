import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/widgets/loading/page_skeletons.dart';
import 'package:suplain_application/core/widgets/status/state_views.dart';
import 'package:suplain_application/core/widgets/inputs/app_text_field.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart';
import 'package:suplain_application/core/widgets/cards/app_card.dart';
import 'package:suplain_application/core/widgets/navigation/app_action_menu.dart';
import 'package:suplain_application/api/services/product_service.dart';
import 'package:suplain_application/api/services/category_service.dart';
import 'package:suplain_application/api/services/product_units_service.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';
import 'package:suplain_application/shared/products/product_card.dart';

class SupplierProductsPage extends StatefulWidget {
  const SupplierProductsPage({super.key});

  @override
  State<SupplierProductsPage> createState() => _SupplierProductsPageState();
}

class _SupplierProductsPageState extends State<SupplierProductsPage> {
  List<dynamic> myProducts = [];
  List<dynamic> categories = [];
  List<dynamic> productUnits = [];
  List<dynamic> displayedProducts = [];

  String searchQuery = '';
  String selectedCategory = 'all';

  bool isLoading = true;
  String? errorMessage;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await Future.wait([
        _loadMyProducts(),
        _loadCategories(),
        _loadProductUnits(),
      ]);
      _filterProducts();
    } catch (e) {
      setState(() {
        errorMessage = friendlyErrorMessage(e);
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _loadMyProducts() async {
    final response = await ProductService.getMyProducts();

    if (!mounted) return;

    myProducts = parseListResponse(response);

    debugPrint('MY PRODUCTS RESPONSE: $response');
    debugPrint('PARSED PRODUCTS: ${myProducts.length}');
  }

  Future<void> _loadCategories() async {
    try {
      final response = await CategoriesService.getAllCategories();
      categories = parseListResponse(response);
    } catch (_) {
      categories = [];
    }
  }

  Future<void> _loadProductUnits() async {
    try {
      final response = await ProductunitsService.getAllProductUnits();
      productUnits = parseListResponse(response);
    } catch (_) {
      productUnits = [];
    }
  }

  void _onSearchChanged() {
    setState(() {
      searchQuery = _searchController.text.toLowerCase().trim();
      _filterProducts();
    });
  }

  void _filterProducts() {
    final query = searchQuery.toLowerCase();

    displayedProducts = myProducts.where((product) {
      final name = (product['name'] ?? '').toString().toLowerCase();
      final categoryId = product['category_id']?.toString();

      final matchesSearch = query.isEmpty || name.contains(query);

      final matchesCategory =
          selectedCategory == 'all' ||
          (categoryId != null && categoryId == selectedCategory);

      return matchesSearch && matchesCategory;
    }).toList();
  }

  void _onCategoryChanged(String? categoryId) {
    setState(() {
      selectedCategory = categoryId ?? 'all';
      _filterProducts();
    });
  }

  int _parseStock(dynamic stock) {
    if (stock == null) return 0;
    if (stock is int) return stock;
    if (stock is double) return stock.toInt();
    return int.tryParse(stock.toString()) ?? 0;
  }

  void _navigateToAddProduct() {
    context.pushNamed('createProduct');
  }

  void _navigateToEditProduct(dynamic product) {
    context.pushNamed('editProduct', extra: product);
  }

  void _openProductDetail(dynamic product) {
    context.pushNamed('productDetail', extra: product);
  }

  Future<void> _toggleAvailability(dynamic product) async {
    final productId = product['id'] ?? product['code'];
    final newStatus = product['is_available'] != true;

    try {
      await ProductService.updateProduct(productId, {
        'is_available': newStatus,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus ? 'Product enabled' : 'Product disabled',
          ),
          backgroundColor: AppStyle.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _loadMyProducts();
      _filterProducts();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(friendlyErrorMessage(e)),
          backgroundColor: AppStyle.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _deleteProduct(dynamic product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "${product['name']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppStyle.error),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final productId = product['id'] ?? product['code'];
      await ProductService.deleteProduct(productId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Product deleted successfully'),
          backgroundColor: AppStyle.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _loadMyProducts();
      _filterProducts();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(friendlyErrorMessage(e)),
          backgroundColor: AppStyle.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildPageHeader() {
    final totalProducts = myProducts.length;

    final totalStock = myProducts.fold<num>(
      0,
      (total, product) => total + _parseStock(product['stock']),
    );

    final activeProducts = myProducts
        .where((product) => product['is_available'] == true)
        .length;

    return Container(
      padding: const EdgeInsets.all(AppStyle.space5),
      decoration: BoxDecoration(
        color: AppStyle.surface,
        borderRadius: BorderRadius.circular(AppStyle.radiusCard),
        border: Border.all(color: AppStyle.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "My Products",
                      style: AppStyle.headingSm.copyWith(fontSize: 20),
                    ),
                    const SizedBox(height: AppStyle.space1),
                    Text(
                      'Manage and monitor your business products',
                      style: AppStyle.captionMd.copyWith(
                        color: AppStyle.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              AppButtonBuilder(
                button: AppButtonBuilder.primary(
                  label: "Add Product",
                  icon: Icons.add_rounded,
                  onPressed: _navigateToAddProduct,
                  size: AppButtonSize.sm,
                  width: 140,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppStyle.space5),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Total Products',
                  totalProducts.toString(),
                  Icons.inventory_2_outlined,
                ),
              ),
              Container(width: 1, height: 48, color: AppStyle.divider),
              Expanded(
                child: _buildStatItem(
                  "Active Products",
                  activeProducts.toString(),
                  Icons.check_circle_outline,
                ),
              ),
              Container(width: 1, height: 48, color: AppStyle.divider),
              Expanded(
                child: _buildStatItem(
                  "Total Stock",
                  totalStock.toString(),
                  Icons.production_quantity_limits_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppStyle.primary, size: AppStyle.iconMd),
        const SizedBox(height: AppStyle.space2),
        Text(
          value,
          style: AppStyle.headingSm.copyWith(
            fontWeight: FontWeight.w700,
            color: AppStyle.textPrimary,
          ),
        ),
        const SizedBox(height: AppStyle.space1),
        Text(
          label,
          style: AppStyle.captionSm.copyWith(color: AppStyle.textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return AppTextField(
      controller: _searchController,
      hintText: 'Search products...',
      prefixIcon: Icon(Icons.search_rounded),
      fillColor: AppStyle.surface,
    );
  }

  Widget _buildCategoryChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildCategoryChip('all', "All"),
          const SizedBox(width: AppStyle.space2),
          ...categories.map(
            (cat) => Padding(
              padding: const EdgeInsets.only(right: AppStyle.space2),
              child: _buildCategoryChip(
                cat['id'].toString(),
                cat['name'].toString(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String value, String label) {
    final isSelected = selectedCategory == value;
    return FilterChip(
      label: Text(
        label,
        style: AppStyle.captionMd.copyWith(
          color: isSelected ? AppStyle.white : AppStyle.textSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => _onCategoryChanged(value),
      backgroundColor: AppStyle.surface,
      selectedColor: AppStyle.primary,
      checkmarkColor: AppStyle.white,
      side: BorderSide(
        color: isSelected ? AppStyle.primary : AppStyle.border,
        width: 1,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyle.radiusFull),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.space3,
        vertical: AppStyle.space1,
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      avatar: isSelected ? null : null,
    );
  }

  Widget _buildProductGrid() {
    if (displayedProducts.isEmpty) {
      return _buildEmptyState();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: displayedProducts.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppStyle.itemGap,
            mainAxisSpacing: AppStyle.itemGap,
            childAspectRatio: AppStyle.productImageAspectRatio,
          ),
          itemBuilder: (context, index) {
            final product = displayedProducts[index];
            return ProductCard(
              product: product,
              productUnits: productUnits,
              categories: categories,
              onTap: () => _openProductDetail(product),
              showAvailability: true,
              actionWidget: _buildProductActionMenu(product),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return AppCardOutlined(
      padding: const EdgeInsets.symmetric(vertical: AppStyle.space8),
      child: Column(
        children: [
          Container(
            width: AppStyle.avatarXl,
            height: AppStyle.avatarXl,
            decoration: BoxDecoration(
              color: AppStyle.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(AppStyle.radiusLg),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              size: AppStyle.iconXl,
              color: AppStyle.primary,
            ),
          ),
          const SizedBox(height: AppStyle.space4),
          Text(
            searchQuery.isNotEmpty || selectedCategory != 'all'
                ? 'Product Not Found'
                : "No Products Yet",
            style: AppStyle.bodyLg.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppStyle.space2),
          Text(
            searchQuery.isNotEmpty || selectedCategory != 'all'
                ? 'Try changing your search term or category filter.'
                : 'Start by adding your first product',
            style: AppStyle.captionMd.copyWith(color: AppStyle.textSecondary),
            textAlign: TextAlign.center,
          ),
          if (searchQuery.isEmpty && selectedCategory == 'all') ...[
            const SizedBox(height: AppStyle.space4),
            AppButtonBuilder(
              button: AppButtonBuilder.primary(
                label: 'Add Your First Product',
                icon: Icons.add_rounded,
                onPressed: _navigateToAddProduct,
                size: AppButtonSize.sm,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProductActionMenu(dynamic product) {
    return AppActionMenu(
      items: [
        AppActionMenuItem(
          value: 'edit',
          label: 'Edit',
          icon: Icons.edit_outlined,
          iconColor: AppStyle.primary,
        ),
        AppActionMenuItem(
          value: 'toggle',
          label: product['is_available'] == true ? "Deactivate" : "Activate",
          icon: product['is_available'] == true
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          iconColor: product['is_available'] == true
              ? AppStyle.accent
              : AppStyle.success,
        ),
        AppActionMenuItem(
          value: 'delete',
          label: "Delete",
          icon: Icons.delete_outline,
          iconColor: AppStyle.error,
          isDestructive: true,
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'edit':
            _navigateToEditProduct(product);
            break;
          case 'toggle':
            _toggleAvailability(product);
            break;
          case 'delete':
            _deleteProduct(product);
            break;
        }
      },
    );
  }

  Widget _buildLoadingState() {
    return const ProductListSkeleton(
      hasHeader: true,
      hasSearch: true,
      hasCategoryChips: true,
      gridCount: 4,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      body: RefreshIndicator(
        color: AppStyle.primary,
        onRefresh: _loadInitialData,
        child: isLoading
            ? _buildLoadingState()
            : errorMessage != null
            ? ErrorState(message: errorMessage!, onAction: _loadInitialData)
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppStyle.pagePadding),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPageHeader(),
                    const SizedBox(height: AppStyle.sectionGap),
                    _buildSearchBar(),
                    const SizedBox(height: AppStyle.itemGap),
                    if (categories.isEmpty)
                      SkeletonLoading(
                        height: 44,
                        width: double.infinity,
                        borderRadius: AppStyle.radiusMd,
                      )
                    else
                      _buildCategoryChips(),
                    const SizedBox(height: AppStyle.sectionGap),
                    _buildProductGrid(),
                    const SizedBox(height: AppStyle.sectionGap),
                  ],
                ),
              ),
      ),
    );
  }
}
