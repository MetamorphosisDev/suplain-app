import 'package:flutter/material.dart';

import 'package:suplain_application/api/services/product_service.dart';
import 'package:suplain_application/api/services/category_service.dart';
import 'package:suplain_application/api/services/product_units_service.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/widgets/status/state_views.dart';
import 'package:suplain_application/shared/products/components/product_card.dart';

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

      categories = parseListResponse(response);
    } catch (_) {}
  }

  Future<void> loadProductUnits() async {
    try {
      final response = await ProductunitsService.getAllProductUnits();
      if (!mounted) return;

      productUnits = parseListResponse(response);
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

      errorMessage = 'Gagal memuat produk.';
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

    products = parseListResponse(response);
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

  @override
  Widget build(BuildContext context) {
    final items = _filteredProducts();
    final displayedCount = widget.limit == null
        ? items.length
        : items.length.clamp(0, widget.limit!);

    if (isLoading) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = constraints.maxWidth < 600 ? 2 : 3;
          final childAspectRatio = constraints.maxWidth < 360 ? 0.65 : 0.6;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              childAspectRatio: childAspectRatio,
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
        },
      );
    }

    if (errorMessage != null) {
      return ErrorState(message: errorMessage, onAction: loadData);
    }

    if (items.isEmpty) {
      final searching =
          widget.searchQuery != null && widget.searchQuery!.trim().isNotEmpty;
      return EmptyState(
        icon: searching
            ? Icons.search_off_outlined
            : Icons.inventory_2_outlined,
        title: searching ? 'Tidak Ada Hasil Pencarian' : 'Belum Ada Produk',
        message: searching
            ? 'Coba ubah kata kunci pencarianmu.'
            : 'Belum ada produk yang tersedia.',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth < 600 ? 2 : 3;
        final childAspectRatio = constraints.maxWidth < 360 ? 0.65 : 0.6;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: displayedCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 16,
            childAspectRatio: childAspectRatio,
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
      },
    );
  }
}
