import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/routing/app_routes.dart';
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
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Welcome!', style: AppStyle.heading),
          const SizedBox(height: 8),
          Text(
            'Find raw materials and manage your business needs more easily.',
            style: AppStyle.caption,
          ),
          const SizedBox(height: 28),

          const CarouselBar(),

          const SizedBox(height: 28),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('New', style: AppStyle.title),
              TextButton(
                onPressed: onViewAll ?? () => context.go(AppRoutes.products),
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ProductSection(
            limit: 6,
            onProductTap:
                onProductTap ??
                (product) =>
                    context.push(AppRoutes.productDetail, extra: product),
          ),

          const SizedBox(height: 28),

          Text('Business', style: AppStyle.title),
          const SizedBox(height: 16),
          const BusinessProfileSection(),

          const SizedBox(height: 28),

          ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(12),
            child: Image.network(
              'https://res.cloudinary.com/epka1kuf/image/upload/v1795903881/c6e7a3c9-334c-4c30-80c3-0910c8d58cd9.png',
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const SizedBox(
                  height: 180,
                  child: Center(
                    child: CircularProgressIndicator(color: AppStyle.primary),
                  ),
                );
              },
              errorBuilder: (context, url, error) => const SizedBox(
                height: 180,
                child: Center(
                  child: Icon(
                    Icons.business_outlined,
                    color: AppStyle.textSecondary,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 28),

          Divider(color: Colors.grey.shade200, thickness: 1),

          Center(
            child: Text(
              '© 2026 Suplain. All rights reserved.',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
