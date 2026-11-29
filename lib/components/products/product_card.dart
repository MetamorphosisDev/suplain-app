import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../styles/style.dart';
import '../../components/skeleton_loading.dart';
import '../../utils/formatter_number.dart';

/// A reusable product card used in the product catalog.
///
/// Displays the product image, category, name, price and stock.
/// Tapping the card notifies the parent via [onTap].
class ProductCard extends StatelessWidget {
  final dynamic product;
  final List productUnits;
  final List categories;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.productUnits,
    required this.categories,
    required this.onTap,
  });

  // Get product unit abbreviation from the units list.
  String _getUnitName(dynamic unitId) {
    for (final unit in productUnits) {
      if (unit['id'].toString() == unitId.toString()) {
        return unit['abbreviation'] ?? '';
      }
    }
    return '';
  }

  // Get category name from the categories list.
  String _getCategoryName(dynamic categoryId) {
    for (final category in categories) {
      if (category['id'].toString() == categoryId.toString()) {
        return category['name'] ?? 'Unknown category';
      }
    }
    return 'Unknown category';
  }

  @override
  Widget build(BuildContext context) {
    final name = product['name'] ?? 'Unnamed product';
    final price = product['price'] ?? 0;
    final stock = product['stock'] ?? 0;
    final image = product['image_url'];
    final unit = _getUnitName(product['unit_id']);
    final category = _getCategoryName(product['category_id']);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppStyle.border),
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
                        errorWidget: (context, url, error) => const Center(
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            color: AppStyle.textSecondary,
                          ),
                        ),
                      )
                    : const Center(
                        child: Icon(
                          Icons.inventory_2_outlined,
                          color: AppStyle.textSecondary,
                        ),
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
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Name
                  Text(
                    name.toString(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyle.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppStyle.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Price and stock
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        NumberFormat.rupiahFormat(price),
                        style: AppStyle.caption.copyWith(
                          color: AppStyle.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (unit.isNotEmpty)
                        Flexible(
                          child: Text(
                            'Stock: $stock $unit',
                            style: AppStyle.caption,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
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
