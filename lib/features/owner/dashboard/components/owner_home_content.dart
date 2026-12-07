import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/routing/app_routes.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart';
import './owner_carousel_bar.dart';
import '../../catalog/components/product_section.dart';
import '../../../supplier/dashboard/components/business_profile_section.dart';

class OwnerHomeContent extends StatelessWidget {
  final VoidCallback? onViewAll;
  final void Function(dynamic product)? onProductTap;

  const OwnerHomeContent({super.key, this.onViewAll, this.onProductTap});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.pagePadding,
        vertical: AppStyle.space6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting
          Text('Halo!', style: AppStyle.headingMd),
          const SizedBox(height: AppStyle.space1),
          Text(
            'Temukan bahan baku dan kelola kebutuhan bisnismu lebih mudah.',
            style: AppStyle.bodyMd.copyWith(color: AppStyle.textSecondary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppStyle.sectionGap),

          // Banner carousel
          const CarouselBar(),
          const SizedBox(height: AppStyle.sectionGap),

          // New products section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Produk Terbaru', style: AppStyle.titleLg),
              AppButtonBuilder(
                button: AppButtonBuilder.text(
                  label: 'Lihat Semua',
                  onPressed: onViewAll ?? () => context.go(AppRoutes.products),
                  size: AppButtonSize.sm,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppStyle.itemGap),
          ProductSection(
            limit: 6,
            onProductTap:
                onProductTap ??
                (product) =>
                    context.push(AppRoutes.productDetail, extra: product),
          ),
          const SizedBox(height: AppStyle.sectionGap),

          // Business profiles
          Text('Bisnis', style: AppStyle.titleLg),
          const SizedBox(height: AppStyle.itemGap),
          const BusinessProfileSection(),
          const SizedBox(height: AppStyle.sectionGap),

          // Footer
          Divider(color: AppStyle.divider, thickness: 1),
          const SizedBox(height: AppStyle.space3),
          Center(
            child: Text(
              '© 2026 Suplain. Hak cipta dilindungi.',
              style: AppStyle.bodyXs.copyWith(color: AppStyle.textTertiary),
            ),
          ),
          const SizedBox(height: AppStyle.space4),
        ],
      ),
    );
  }
}
