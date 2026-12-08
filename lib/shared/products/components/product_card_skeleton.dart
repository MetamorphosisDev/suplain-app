import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';

/// Skeleton loader matching the [ProductCard] layout exactly.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppStyle.surface,
        borderRadius: BorderRadius.circular(AppStyle.radiusCard),
        border: Border.all(color: AppStyle.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image skeleton (top-rounded only, matching ProductCard's image clip)
          SkeletonLoading(
            height: 150,
            width: double.infinity,
            borderRadius: AppStyle.radiusCard,
          ),

          // Content skeleton
          Padding(
            padding: const EdgeInsets.all(AppStyle.space3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category
                SkeletonLoading(
                  height: AppStyle.captionMd.fontSize! + 2,
                  width: 80,
                  borderRadius: AppStyle.radiusSm,
                ),
                const SizedBox(height: AppStyle.space1),

                // Name (2 lines)
                SkeletonLoading(
                  height: AppStyle.bodyMd.fontSize! + 2,
                  width: double.infinity,
                  borderRadius: AppStyle.radiusSm,
                ),
                const SizedBox(height: AppStyle.space1),
                SkeletonLoading(
                  height: AppStyle.bodyMd.fontSize! + 2,
                  width: 120,
                  borderRadius: AppStyle.radiusSm,
                ),
                const SizedBox(height: AppStyle.space2),

                // Price
                SkeletonLoading(
                  height: AppStyle.bodyMd.fontSize! + 4,
                  width: 90,
                  borderRadius: AppStyle.radiusSm,
                ),
                const SizedBox(height: AppStyle.space1),

                // Stock row
                Row(
                  children: [
                    Expanded(
                      child: SkeletonLoading(
                        height: AppStyle.captionMd.fontSize! + 2,
                        width: double.infinity,
                        borderRadius: AppStyle.radiusSm,
                      ),
                    ),
                    const SizedBox(width: AppStyle.space2),
                    // Action menu placeholder
                    SkeletonLoading(
                      height: AppStyle.iconMd,
                      width: AppStyle.iconMd,
                      borderRadius: AppStyle.radiusFull,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
