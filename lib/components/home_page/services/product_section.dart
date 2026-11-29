import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../api/services/product_service.dart';
import '../../../api/services/category_service.dart';
import '../../../api/services/product_units_service.dart';

import '../../../styles/style.dart';
import '../../skeleton_loading.dart';

import '../../../utils/formatter_number.dart';

class ProductSection extends StatefulWidget {
  final String? categoryId;
  final int? limit;

  const ProductSection({super.key, this.categoryId, this.limit});

  @override
  State<ProductSection> createState() => _ProductSectionState();
}

class _ProductSectionState extends State<ProductSection> {
  List products = [];
  List categories = [];
  List product_units = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    getProducts();
  }

  @override
  void didUpdateWidget(covariant ProductSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.categoryId != widget.categoryId) {
      getProducts();
    }
  }

  Future<void> getProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final productResponse = widget.categoryId == null
          ? await ProductService.getAllProducts()
          : await ProductService.getProductsByCategory(widget.categoryId!);

      final categoryResponse = await CategoriesService.getAllCategories();
      final productunitResponse =
          await ProductunitsService.getAllProductUnits();

      if (!mounted) return;

      setState(() {
        products = productResponse is List
            ? productResponse
            : productResponse['data'] ?? [];

        categories = categoryResponse is List
            ? categoryResponse
            : categoryResponse['data'] ?? [];

        product_units = productunitResponse is List
            ? productunitResponse
            : productunitResponse['data'] ?? [];
      });
    } catch (error) {
      if (!mounted) return;
      errorMessage = 'Failed to load products.';
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // Get product unit name
  String getProductUnitName(dynamic productUnitId) {
    for (final product_unit in product_units) {
      if (product_unit['id'].toString() == productUnitId.toString()) {
        return product_unit['abbreviation'] ?? '';
      }
    }
    return '';
  }

  // Get category name
  String getCategoryName(dynamic categoryId) {
    for (final category in categories) {
      if (category['id'].toString() == categoryId.toString()) {
        return category['name'] ?? 'Unknown category';
      }
    }

    return 'Unknown category';
  }

  @override
  Widget build(BuildContext context) {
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
      return Text(errorMessage!);
    }

    if (products.isEmpty) {
      return const Text('No products available.');
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.limit == null
          ? products.length
          : products.length > widget.limit!
          ? widget.limit!
          : products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (context, index) {
        final product = products[index];

        final name = product['name'] ?? 'Unnamed product';
        final price = product['price'] ?? 0;
        final stock = product['stock'] ?? 0;
        final image = product['image_url'];
        final category = getCategoryName(product['category_id']);
        final unit = getProductUnitName(product['unit_id']);

        return Container(
          decoration: BoxDecoration(
            color: AppStyle.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppStyle.background),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product image
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: image != null && image.toString().isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: image.toString(),
                            fit: BoxFit.cover,
                            placeholder: (context, url) =>
                                const SkeletonLoading(
                                  height: double.infinity,
                                  width: double.infinity,
                                  borderRadius: 16,
                                ),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.image_not_supported_outlined),
                          )
                        : const Icon(Icons.inventory_2_outlined),
                  ),
                ),
              ),

              // Product information
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category
                    Text(
                      category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyle.caption.copyWith(
                        color: AppStyle.secondary,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Name
                    Text(
                      name.toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyle.body,
                    ),

                    const SizedBox(height: 8),

                    // Price
                    Text(
                      NumberFormat.rupiahFormat(price),
                      style: AppStyle.caption.copyWith(
                        color: AppStyle.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Stock
                    Text(
                      'Stock: ${NumberFormat.formatStock(stock)} $unit',
                      style: AppStyle.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
