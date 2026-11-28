import 'package:flutter/material.dart';

import '../styles/style.dart';
import 'skeleton_loading.dart';

/// Skeleton layout for the dashboard home screen.
///
/// Mirrors the real home screen structure so that no visible layout shift
/// occurs once the actual content (carousel, sections, products) loads.
class DashboardHomeSkeleton extends StatelessWidget {
  const DashboardHomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome heading
          const SkeletonLoading(height: 24, width: 160, borderRadius: 6),
          const SizedBox(height: 8),
          const SkeletonLoading(height: 14, width: 280, borderRadius: 6),
          const SizedBox(height: 28),

          // Carousel banner
          const SkeletonLoading(height: 180, width: double.infinity, borderRadius: 20),
          const SizedBox(height: 28),

          // Section title
          const SkeletonLoading(height: 18, width: 120, borderRadius: 6),
          const SizedBox(height: 16),

          // Product grid (2 x 2)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                  color: AppStyle.background,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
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
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
