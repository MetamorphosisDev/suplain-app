import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../styles/style.dart';
import '../../skeleton_loading.dart';

class ProductHeader extends StatelessWidget {
  final dynamic product;
  final bool isInStock;
  final String name;
  final String category;
  final String supplierName;
  final String priceLabel;
  final String unit;
  final String stockLabel;
  final String minOrderLabel;

  const ProductHeader({
    super.key,
    required this.product,
    required this.isInStock,
    required this.name,
    required this.category,
    required this.supplierName,
    required this.priceLabel,
    required this.unit,
    required this.stockLabel,
    required this.minOrderLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildImage(),
        const SizedBox(height: 16),
        _buildIdentity(),
        const SizedBox(height: 16),
        _buildPricing(),
      ],
    );
  }

  Widget _buildImage() {
    final image = product['image_url'];

    Widget content;

    if (image != null && image.toString().isNotEmpty) {
      content = CachedNetworkImage(
        imageUrl: image.toString(),
        fit: BoxFit.cover,
        width: double.infinity,
        placeholder: (context, url) =>
            const SkeletonLoading(height: 320, width: double.infinity),
        errorWidget: (context, url, error) => const _ImagePlaceholder(),
      );
    } else {
      content = const _ImagePlaceholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(aspectRatio: 4 / 3, child: content),
    );
  }

  Widget _buildIdentity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (category.isNotEmpty) ...[
          Text(
            category.toUpperCase(),
            style: AppStyle.caption.copyWith(
              color: AppStyle.secondary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
        ],
        Text(
          name,
          style: AppStyle.heading.copyWith(fontSize: 22, letterSpacing: -0.2),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        if (supplierName.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.storefront_outlined,
                size: 15,
                color: AppStyle.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  supplierName,
                  style: AppStyle.caption.copyWith(
                    color: AppStyle.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildPricing() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppStyle.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppStyle.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Price', style: AppStyle.caption),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      priceLabel,
                      style: AppStyle.heading.copyWith(
                        color: AppStyle.primary,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (unit.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6, left: 6),
                      child: Text(
                        '/ $unit',
                        style: AppStyle.caption.copyWith(
                          color: AppStyle.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _infoTile(
                  icon: Icons.inventory_2_outlined,
                  label: 'Available stock',
                  value: stockLabel,
                  valueColor: isInStock ? null : AppStyle.error,
                  iconColor: isInStock ? AppStyle.primary : AppStyle.error,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _infoTile(
                  icon: Icons.remove_circle_outline,
                  label: 'Min. order',
                  value: minOrderLabel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String label,
    required String value,
    Color? iconColor,
    Color? valueColor,
  }) {
    final resolvedIconColor = iconColor ?? AppStyle.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppStyle.mint.withAlpha(28),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: resolvedIconColor),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: AppStyle.caption.copyWith(
                    color: AppStyle.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppStyle.body.copyWith(
              color: valueColor ?? AppStyle.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppStyle.mint.withAlpha(30),
      child: const Center(
        child: Icon(
          Icons.inventory_2_outlined,
          size: 48,
          color: AppStyle.textSecondary,
        ),
      ),
    );
  }
}
