import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'skeleton_loading.dart';

/// Page-level skeleton templates for consistent loading states

/// Skeleton for a dashboard page with stats, sections, and grid
class DashboardSkeleton extends StatelessWidget {
  final int statCount;
  final int gridCount;
  final bool hasCarousel;

  const DashboardSkeleton({
    super.key,
    this.statCount = 4,
    this.gridCount = 4,
    this.hasCarousel = true,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppStyle.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasCarousel) ...[
            SkeletonLoading(
              height: 140,
              width: double.infinity,
              borderRadius: AppStyle.radiusCard,
            ),
            const SizedBox(height: AppStyle.sectionGap),
          ],
          // Stats row
          Row(
            children: List.generate(statCount, (index) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index < statCount - 1 ? AppStyle.itemGap : 0,
                  ),
                  child: SkeletonLoading(
                    height: 80,
                    width: double.infinity,
                    borderRadius: AppStyle.radiusCard,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppStyle.sectionGap),
          // Section header placeholder
          SkeletonLoading(
            width: 160,
            height: AppStyle.titleMd.fontSize! + 4,
            borderRadius: AppStyle.radiusSm,
          ),
          const SizedBox(height: AppStyle.itemGap),
          // Category chips row
          SkeletonLoading(
            height: 44,
            width: double.infinity,
            borderRadius: AppStyle.radiusMd,
          ),
          const SizedBox(height: AppStyle.sectionGap),
          // Section header placeholder
          SkeletonLoading(
            width: 140,
            height: AppStyle.titleMd.fontSize! + 4,
            borderRadius: AppStyle.radiusSm,
          ),
          const SizedBox(height: AppStyle.itemGap),
          // Product grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: gridCount,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppStyle.itemGap,
              mainAxisSpacing: AppStyle.itemGap,
              childAspectRatio: AppStyle.productImageAspectRatio,
            ),
            itemBuilder: (context, index) {
              return _buildProductCardSkeleton();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProductCardSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SkeletonLoading(
            height: double.infinity,
            width: double.infinity,
            borderRadius: AppStyle.radiusCard,
          ),
        ),
        const SizedBox(height: AppStyle.space3),
        SkeletonLoading(
          height: AppStyle.captionMd.fontSize! + 2,
          width: double.infinity,
          borderRadius: AppStyle.radiusSm,
        ),
        const SizedBox(height: AppStyle.space2),
        SkeletonLoading(
          height: AppStyle.bodyMd.fontSize! + 2,
          width: 100,
          borderRadius: AppStyle.radiusSm,
        ),
        const SizedBox(height: AppStyle.space2),
        SkeletonLoading(
          height: AppStyle.bodyMd.fontSize! + 2,
          width: 80,
          borderRadius: AppStyle.radiusSm,
        ),
        const SizedBox(height: AppStyle.space1),
        SkeletonLoading(
          height: AppStyle.captionMd.fontSize! + 2,
          width: 90,
          borderRadius: AppStyle.radiusSm,
        ),
      ],
    );
  }
}

/// Skeleton for a product list page (catalog, my products)
class ProductListSkeleton extends StatelessWidget {
  final bool hasHeader;
  final bool hasSearch;
  final bool hasCategoryChips;
  final int gridCount;

  const ProductListSkeleton({
    super.key,
    this.hasHeader = true,
    this.hasSearch = true,
    this.hasCategoryChips = true,
    this.gridCount = 4,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppStyle.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasHeader) ...[
            SkeletonLoading(
              height: 210,
              width: double.infinity,
              borderRadius: AppStyle.radiusXl,
            ),
            const SizedBox(height: AppStyle.sectionGap),
          ],
          if (hasSearch) ...[
            SkeletonLoading(
              height: AppStyle.inputHeightMd,
              width: double.infinity,
              borderRadius: AppStyle.radiusInput,
            ),
            const SizedBox(height: AppStyle.itemGap),
          ],
          if (hasCategoryChips) ...[
            SkeletonLoading(
              height: 44,
              width: double.infinity,
              borderRadius: AppStyle.radiusMd,
            ),
            const SizedBox(height: AppStyle.sectionGap),
          ],
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: gridCount,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppStyle.itemGap,
              mainAxisSpacing: AppStyle.itemGap,
              childAspectRatio: AppStyle.productImageAspectRatio,
            ),
            itemBuilder: (context, index) => _buildProductCardSkeleton(),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCardSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SkeletonLoading(
            height: double.infinity,
            width: double.infinity,
            borderRadius: AppStyle.radiusCard,
          ),
        ),
        const SizedBox(height: AppStyle.space3),
        SkeletonLoading(
          height: AppStyle.captionMd.fontSize! + 2,
          width: double.infinity,
          borderRadius: AppStyle.radiusSm,
        ),
        const SizedBox(height: AppStyle.space2),
        SkeletonLoading(
          height: AppStyle.bodyMd.fontSize! + 2,
          width: 100,
          borderRadius: AppStyle.radiusSm,
        ),
        const SizedBox(height: AppStyle.space2),
        SkeletonLoading(
          height: AppStyle.bodyMd.fontSize! + 2,
          width: 80,
          borderRadius: AppStyle.radiusSm,
        ),
        const SizedBox(height: AppStyle.space1),
        SkeletonLoading(
          height: AppStyle.captionMd.fontSize! + 2,
          width: 90,
          borderRadius: AppStyle.radiusSm,
        ),
      ],
    );
  }
}

/// Skeleton for a detail page (product detail, order detail)
class DetailPageSkeleton extends StatelessWidget {
  final bool hasImage;
  final bool hasDescription;
  final int infoRowCount;

  const DetailPageSkeleton({
    super.key,
    this.hasImage = true,
    this.hasDescription = true,
    this.infoRowCount = 6,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppStyle.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasImage) ...[
            SkeletonLoading(
              height: 220,
              width: double.infinity,
              borderRadius: AppStyle.radiusCard,
            ),
            const SizedBox(height: AppStyle.sectionGap),
          ],
          // Header info
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLoading(
                      height: AppStyle.headingSm.fontSize! + 4,
                      width: 180,
                      borderRadius: AppStyle.radiusSm,
                    ),
                    const SizedBox(height: AppStyle.space1),
                    SkeletonLoading(
                      height: AppStyle.captionMd.fontSize! + 2,
                      width: 100,
                      borderRadius: AppStyle.radiusSm,
                    ),
                    const SizedBox(height: AppStyle.space3),
                    SkeletonLoading(
                      height: AppStyle.bodyLg.fontSize! + 4,
                      width: 120,
                      borderRadius: AppStyle.radiusSm,
                    ),
                  ],
                ),
              ),
              SkeletonLoading(
                width: 80,
                height: 80,
                borderRadius: AppStyle.radiusFull,
              ),
            ],
          ),
          if (hasDescription) ...[
            const SizedBox(height: AppStyle.sectionGap),
            SkeletonLoading(
              width: 100,
              height: AppStyle.titleMd.fontSize! + 4,
              borderRadius: AppStyle.radiusSm,
            ),
            const SizedBox(height: AppStyle.itemGap),
            SkeletonLoading(
              height: 60,
              width: double.infinity,
              borderRadius: AppStyle.radiusSm,
            ),
          ],
          const SizedBox(height: AppStyle.sectionGap),
          SkeletonLoading(
            width: 100,
            height: AppStyle.titleMd.fontSize! + 4,
            borderRadius: AppStyle.radiusSm,
          ),
          const SizedBox(height: AppStyle.itemGap),
          // Info rows
          Column(
            children: List.generate(infoRowCount, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < infoRowCount - 1 ? AppStyle.space3 : 0,
                ),
                child: Row(
                  children: [
                    SkeletonLoading(
                      width: 100,
                      height: AppStyle.bodyMd.fontSize! + 2,
                      borderRadius: AppStyle.radiusSm,
                    ),
                    const SizedBox(width: AppStyle.space3),
                    Expanded(
                      child: SkeletonLoading(
                        height: AppStyle.bodyMd.fontSize! + 2,
                        width: double.infinity,
                        borderRadius: AppStyle.radiusSm,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: AppStyle.sectionGap),
          // Action buttons
          Row(
            children: [
              Expanded(
                child: SkeletonLoading(
                  height: AppStyle.buttonHeightMd,
                  width: double.infinity,
                  borderRadius: AppStyle.radiusButton,
                ),
              ),
              const SizedBox(width: AppStyle.itemGap),
              Expanded(
                child: SkeletonLoading(
                  height: AppStyle.buttonHeightMd,
                  width: double.infinity,
                  borderRadius: AppStyle.radiusButton,
                ),
              ),
              const SizedBox(width: AppStyle.itemGap),
              Expanded(
                child: SkeletonLoading(
                  height: AppStyle.buttonHeightMd,
                  width: double.infinity,
                  borderRadius: AppStyle.radiusButton,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Skeleton for a form page (create/edit product, profile edit)
class FormPageSkeleton extends StatelessWidget {
  final int fieldCount;
  final bool hasImageUpload;

  const FormPageSkeleton({
    super.key,
    this.fieldCount = 8,
    this.hasImageUpload = true,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppStyle.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasImageUpload) ...[
            SkeletonLoading(
              height: 200,
              width: double.infinity,
              borderRadius: AppStyle.radiusCard,
            ),
            const SizedBox(height: AppStyle.sectionGap),
          ],
          // Fields
          Column(
            children: List.generate(fieldCount, (index) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (index > 0) const SizedBox(height: AppStyle.itemGap),
                  SkeletonLoading(
                    width: 100,
                    height: AppStyle.captionMd.fontSize! + 2,
                    borderRadius: AppStyle.radiusSm,
                  ),
                  const SizedBox(height: AppStyle.space1),
                  SkeletonLoading(
                    height: AppStyle.inputHeightMd,
                    width: double.infinity,
                    borderRadius: AppStyle.radiusInput,
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: AppStyle.sectionGap),
          // Submit buttons
          Row(
            children: [
              Expanded(
                child: SkeletonLoading(
                  height: AppStyle.buttonHeightMd,
                  width: double.infinity,
                  borderRadius: AppStyle.radiusButton,
                ),
              ),
              const SizedBox(width: AppStyle.itemGap),
              Expanded(
                child: SkeletonLoading(
                  height: AppStyle.buttonHeightMd,
                  width: double.infinity,
                  borderRadius: AppStyle.radiusButton,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Skeleton for order list page
class OrderListSkeleton extends StatelessWidget {
  final int itemCount;

  const OrderListSkeleton({super.key, this.itemCount = 4});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppStyle.pagePadding),
      itemCount: itemCount,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppStyle.itemGap),
      itemBuilder: (context, index) => _buildOrderCardSkeleton(),
    );
  }

  Widget _buildOrderCardSkeleton() {
    return SkeletonLoading(
      height: 120,
      width: double.infinity,
      borderRadius: AppStyle.radiusCard,
    );
  }
}

/// Skeleton for profile page
class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppStyle.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonLoading(
                width: 88,
                height: 88,
                borderRadius: AppStyle.radiusFull,
              ),
              const SizedBox(width: AppStyle.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLoading(
                      width: 160,
                      height: AppStyle.headingSm.fontSize! + 4,
                      borderRadius: AppStyle.radiusSm,
                    ),
                    const SizedBox(height: AppStyle.space1),
                    SkeletonLoading(
                      width: 180,
                      height: AppStyle.bodyMd.fontSize! + 2,
                      borderRadius: AppStyle.radiusSm,
                    ),
                    const SizedBox(height: AppStyle.space2),
                    SkeletonLoading(
                      width: 120,
                      height: AppStyle.captionMd.fontSize! + 2,
                      borderRadius: AppStyle.radiusFull,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppStyle.sectionGap),
          // Toggle tabs
          SkeletonLoading(
            height: 46,
            width: double.infinity,
            borderRadius: AppStyle.radiusMd,
          ),
          const SizedBox(height: AppStyle.sectionGap),
          // Profile sections
          ...List.generate(2, (sectionIndex) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoading(
                  width: 160,
                  height: AppStyle.titleMd.fontSize! + 4,
                  borderRadius: AppStyle.radiusSm,
                ),
                const SizedBox(height: AppStyle.itemGap),
                ...List.generate(4, (rowIndex) {
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: rowIndex < 3 ? AppStyle.space3 : 0,
                    ),
                    child: Row(
                      children: [
                        SkeletonLoading(
                          width: 40,
                          height: 40,
                          borderRadius: AppStyle.radiusFull,
                        ),
                        const SizedBox(width: AppStyle.space3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SkeletonLoading(
                                width: 100,
                                height: AppStyle.captionMd.fontSize! + 2,
                                borderRadius: AppStyle.radiusSm,
                              ),
                              const SizedBox(height: AppStyle.space1),
                              SkeletonLoading(
                                width: 180,
                                height: AppStyle.bodyMd.fontSize! + 2,
                                borderRadius: AppStyle.radiusSm,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                if (sectionIndex == 0)
                  const SizedBox(height: AppStyle.sectionGap),
              ],
            );
          }),
          const SizedBox(height: AppStyle.sectionGap),
          // Edit button
          SkeletonLoading(
            height: AppStyle.buttonHeightMd,
            width: double.infinity,
            borderRadius: AppStyle.radiusButton,
          ),
          const SizedBox(height: AppStyle.itemGap),
          // Delete button
          SkeletonLoading(
            height: AppStyle.buttonHeightMd,
            width: double.infinity,
            borderRadius: AppStyle.radiusButton,
          ),
        ],
      ),
    );
  }
}
