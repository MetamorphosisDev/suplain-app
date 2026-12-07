import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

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

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: AppStyle.surface,
          borderRadius: BorderRadius.circular(AppStyle.radiusLg),
          border: Border.all(color: AppStyle.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                        errorWidget: (context, url, error) =>
                            const _ImagePlaceholder(),
                      )
                    : const _ImagePlaceholder(),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (category.isNotEmpty) ...[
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
                  ],

                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyle.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppStyle.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    NumberFormat.rupiahFormat(price),
                    style: AppStyle.body.copyWith(
                      color: AppStyle.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    outOfStock
                        ? 'Stok Habis'
                        : 'Stok: ${NumberFormat.formatStock(stock)}'
                              '${unit.isNotEmpty ? ' $unit' : ''}',
                    style: AppStyle.caption.copyWith(
                      color: outOfStock
                          ? AppStyle.statusOutOfStock
                          : AppStyle.textSecondary,
                    ),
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

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(Icons.inventory_2_outlined, color: AppStyle.textSecondary),
    );
  }
}
