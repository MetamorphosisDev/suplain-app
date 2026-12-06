import 'package:flutter/material.dart';

import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';

class ProfileLoading extends StatelessWidget {
  const ProfileLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                const SkeletonLoading(height: 88, width: 88, borderRadius: 44),
                const SizedBox(height: 16),
                const SkeletonLoading(height: 22, width: 160, borderRadius: 6),
                const SizedBox(height: 8),
                const SkeletonLoading(height: 14, width: 200, borderRadius: 6),
                const SizedBox(height: 12),
                const SkeletonLoading(height: 28, width: 100, borderRadius: 20),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionSkeleton('Personal Information'),
          const SizedBox(height: 24),
          _buildSectionSkeleton('Address Information'),
          const SizedBox(height: 24),
          _buildSectionSkeleton('Account Information'),
        ],
      ),
    );
  }

  Widget _buildSectionSkeleton(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SkeletonLoading(height: 18, width: 180, borderRadius: 6),
        const SizedBox(height: 16),
        Container(
          color: Colors.white,
          child: Column(
            children: List.generate(
              4,
              (index) => Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
                child: Row(
                  children: [
                    const SkeletonLoading(
                      height: 22,
                      width: 22,
                      borderRadius: 6,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SkeletonLoading(
                            height: 12,
                            width: 80,
                            borderRadius: 6,
                          ),
                          const SizedBox(height: 2),
                          const SkeletonLoading(
                            height: 14,
                            width: 160,
                            borderRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
