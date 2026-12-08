import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

/// Unified product card for both Owner and Supplier roles.
///
/// Uses the existing design tokens from [AppStyle] for consistent spacing,
/// typography, and border radius. Supports optional action menu for supplier
/// product management.
class ProductCard extends StatelessWidget {
  final dynamic product;
  final List productUnits;
  final List categories;
  final VoidCallback onTap;
  final bool showAvailability;
  final Widget? actionWidget;

  const ProductCard({
    super.key,
    required this.product,
    required this.productUnits,
    required this.categories,
    required this.onTap,
    this.showAvailability = true,
    this.actionWidget,
  });

  String _getUnitName(dynamic unitId) {
    for (final unit in productUnits) {
      if (unit['id'].toString() == unitId.toString()) {
        return unit['abbreviation'].toString();
      }
    }
    return '';
  }

  String _getCategoryName(dynamic categoryId) {
    for (final category in categories) {
      if (category['id'].toString() == categoryId.toString()) {
        return category['name'].toString();
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final name = (product['name'] ?? 'Produk tanpa nama').toString();
    final price = product['price'] ?? 0;
    final stock = parseNum(product['stock']);
    final image = product['image_url'];
    final unit = _getUnitName(product['unit_id']);
    final category = _getCategoryName(product['category_id']);
    final outOfStock = parseInt(stock) == 0;
    final isAvailable = product['is_available'] == true;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppStyle.surface,
          borderRadius: BorderRadius.circular(AppStyle.radiusCard),
          border: Border.all(color: AppStyle.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppStyle.radiusCard),
                ),
                child: image != null && image.toString().isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: image.toString(),
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (context, url) => const SkeletonLoading(
                          height: double.infinity,
                          width: double.infinity,
                          borderRadius: 0,
                        ),
                        errorWidget: (context, url, error) =>
                            const ImagePlaceholder(),
                      )
                    : const ImagePlaceholder(),
              ),
            ),

            // Product info
            Padding(
              padding: const EdgeInsets.all(AppStyle.space3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (category.isNotEmpty) ...[
                    Text(
                      category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyle.captionMd.copyWith(
                        color: AppStyle.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppStyle.space1),
                  ],

                  // Product name
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyle.bodyMd.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isAvailable
                          ? AppStyle.textPrimary
                          : AppStyle.textSecondary,
                    ),
                  ),

                  const SizedBox(height: AppStyle.space2),

                  // Price
                  Text(
                    NumberFormat.rupiahFormat(price),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyle.bodyMd.copyWith(
                      color: AppStyle.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: AppStyle.space1),

                  // Stock / action row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          outOfStock
                              ? 'Stok habis'
                              : 'Stok: ${NumberFormat.formatStock(stock)}'
                                  '${unit.isNotEmpty ? ' $unit' : ''}',
                          style: AppStyle.captionMd.copyWith(
                            color: outOfStock
                                ? AppStyle.statusOutOfStock
                                : AppStyle.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (actionWidget != null) ...[
                        const SizedBox(width: AppStyle.space1),
                        actionWidget!,
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Standardized image placeholder for product cards
class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.inventory_2_outlined,
        size: AppStyle.iconLg,
        color: AppStyle.textTertiary,
      ),
    );
  }
}