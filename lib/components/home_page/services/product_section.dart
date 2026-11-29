import 'package:flutter/material.dart';

import '../../../api/services/product_service.dart';
import '../../../api/services/category_service.dart';
import '../../../api/services/product_units_service.dart';

import '../../../styles/style.dart';
import '../../skeleton_loading.dart';
import '../../products/product_card.dart';

/// A reusable product catalog section.
///
/// Used on both the Home page (limited set) and the Products page (full catalog).
/// Products are fetched from the API once and rendered as tappable cards that
/// open [ProductDetailPage] via [onProductTap].
class ProductSection extends StatefulWidget {
  /// Optional category id to filter products by.
  final String? categoryId;

  /// Optional pre-fetched categories (avoids a duplicate request when the
  /// parent already loaded them, e.g. for category chips).
  final List<dynamic>? categories;

  /// Maximum number of products to show.
  final int? limit;

  /// Optional search query used to filter the already-loaded products locally.
  final String? searchQuery;

  /// Called when a product card is tapped, with the tapped product as argument.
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

    if (oldWidget.categoryId != widget.categoryId) {
      loadData();
    }
  }

  // Load categories (only when not provided by the parent).
  Future<void> loadCategories() async {
    if (widget.categories != null) {
      if (mounted) {
        setState(() {
          categories = List<dynamic>.from(widget.categories!);
        });
      }
      return;
    }

    try {
      final response = await CategoriesService.getAllCategories();
      if (!mounted) return;
      setState(() {
        categories = _asList(response);
      });
    } catch (error) {
      // Ignore; category labels simply stay empty.
    }
  }

  // Load product units.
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

  // Load products and their supporting lookups.
  Future<void> loadData() async {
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
    } catch (error) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'Failed to load products.';
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _loadProducts() async {
    final productResponse = widget.categoryId == null
        ? await ProductService.getAllProducts()
        : await ProductService.getProductsByCategory(widget.categoryId!);

    if (!mounted) return;
    setState(() {
      products = _asList(productResponse);
    });
  }

  // Get product unit abbreviation from the units list.
  String getProductUnitName(dynamic productUnitId) {
    for (final product_unit in productUnits) {
      if (product_unit['id'].toString() == productUnitId.toString()) {
        return product_unit['abbreviation'] ?? '';
      }
    }
    return '';
  }

  // Get category name from the categories list.
  String getCategoryName(dynamic categoryId) {
    for (final category in categories) {
      if (category['id'].toString() == categoryId.toString()) {
        return category['name'] ?? 'Unknown category';
      }
    }
    return 'Unknown category';
  }

  // Filter the loaded products by the search query (local, no extra request).
  List<dynamic> _filteredProducts() {
    final query = (widget.searchQuery ?? '').trim();
    if (query.isEmpty) return products;

    final lower = query.toLowerCase();
    return products.where((product) {
      final name = (product['name'] ?? '').toString().toLowerCase();
      return name.contains(lower);
    }).toList();
  }

  // Helper: unwrap API response into a list.
  List<dynamic> _asList(dynamic response) {
    if (response is List) return response;
    if (response is Map) return (response['data'] ?? []) as List<dynamic>;
    return <dynamic>[];
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredProducts();

    if (isLoading) {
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
              widget.searchQuery != null && widget.searchQuery!.isNotEmpty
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
      itemCount: widget.limit == null
          ? items.length
          : items.length > widget.limit!
          ? widget.limit!
          : items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        final product = items[index];

        return ProductCard(
          product: product,
          productUnits: productUnits,
          categories: categories,
          onTap: () {
            widget.onProductTap?.call(product);
          },
        );
      },
    );
  }
}
