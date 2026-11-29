import 'package:flutter/material.dart';

import '../../../api/services/product_service.dart';
import '../../../api/services/category_service.dart';
import '../../../api/services/product_units_service.dart';

import '../../../styles/style.dart';
import '../../skeleton_loading.dart';
import '../../products/product_card.dart';

class ProductSection extends StatefulWidget {
  final String? categoryId;
  final List<dynamic>? categories;
  final int? limit;
  final String? searchQuery;
  final void Function(dynamic product)? onProductTap;

  const ProductSection({
    super.key,
    this.categoryId,
    this.categories,
    this.limit,
    this.searchQuery,
    this.onProductTap,
  });

  @override
  State<ProductSection> createState() => _ProductSectionState();
}

class _ProductSectionState extends State<ProductSection> {
  List<dynamic> products = [];
  List<dynamic> categories = [];
  List<dynamic> productUnits = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void didUpdateWidget(covariant ProductSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.categoryId != widget.categoryId ||
        oldWidget.categories != widget.categories) {
      loadData();
    }
  }

  Future<void> loadCategories() async {
    if (widget.categories != null) {
      categories = List<dynamic>.from(widget.categories!);
      return;
    }

    try {
      final response = await CategoriesService.getAllCategories();
      if (!mounted) return;

      categories = _asList(response);
    } catch (_) {}
  }

  Future<void> loadProductUnits() async {
    try {
      final response = await ProductunitsService.getAllProductUnits();
      if (!mounted) return;

      productUnits = _asList(response);
    } catch (_) {}
  }

  Future<void> loadData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await Future.wait([
        loadCategories(),
        loadProductUnits(),
        _loadProducts(),
      ]);
    } catch (_) {
      if (!mounted) return;

      errorMessage = 'Failed to load products.';
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _loadProducts() async {
    final response = widget.categoryId == null
        ? await ProductService.getAllProducts()
        : await ProductService.getProductsByCategory(widget.categoryId!);

    if (!mounted) return;

    products = _asList(response);
  }

  String getProductUnitName(dynamic productUnitId) {
    for (final productUnit in productUnits) {
      if (productUnit['id'].toString() == productUnitId.toString()) {
        return productUnit['abbreviation'] ?? '';
      }
    }
    return '';
  }

  String getCategoryName(dynamic categoryId) {
    for (final category in categories) {
      if (category['id'].toString() == categoryId.toString()) {
        return category['name'] ?? 'Unknown category';
      }
    }
    return 'Unknown category';
  }

  List<dynamic> _filteredProducts() {
    final query = (widget.searchQuery ?? '').trim().toLowerCase();

    if (query.isEmpty) return products;

    return products.where((product) {
      final name = (product['name'] ?? '').toString().toLowerCase();
      return name.contains(query);
    }).toList();
  }

  List<dynamic> _asList(dynamic response) {
    if (response is List) return response;

    if (response is Map && response['data'] is List) {
      return response['data'];
    }

    return [];
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredProducts();
    final displayedCount = widget.limit == null
        ? items.length
        : items.length.clamp(0, widget.limit!);

    if (isLoading) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 4,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
          childAspectRatio: 0.58,
        ),
        itemBuilder: (context, index) {
          return const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonLoading(
                height: 170,
                width: double.infinity,
                borderRadius: 16,
              ),
              SizedBox(height: 12),
              SkeletonLoading(height: 14, width: double.infinity),
              SizedBox(height: 8),
              SkeletonLoading(height: 14, width: 100),
              SizedBox(height: 10),
              SkeletonLoading(height: 16, width: 80),
            ],
          );
        },
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: AppStyle.error.withAlpha(120),
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage!,
              style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: AppStyle.textSecondary.withAlpha(120),
            ),
            const SizedBox(height: 12),
            Text(
              widget.searchQuery != null &&
                      widget.searchQuery!.trim().isNotEmpty
                  ? 'No products match your search.'
                  : 'No products available.',
              style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: displayedCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 16,
        childAspectRatio: 0.58,
      ),
      itemBuilder: (context, index) {
        final product = items[index];

        return ProductCard(
          product: product,
          productUnits: productUnits,
          categories: categories,
          onTap: () => widget.onProductTap?.call(product),
        );
      },
    );
  }
}
