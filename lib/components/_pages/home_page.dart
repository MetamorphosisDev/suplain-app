import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../styles/style.dart';
import '../../../routes/app_routes.dart';
import '../home_page/carousel_bar.dart';
import '../home_page/services/product_section.dart';
import '../home_page/business_profile_section.dart';

/// Content widget for the home dashboard tab.
///
/// Receives callbacks from the parent shell for navigation actions
/// so that tab switching happens in-place without remounting the shell.
class HomeContent extends StatelessWidget {
  final VoidCallback? onViewAll;
  final void Function(dynamic product)? onProductTap;

  const HomeContent({super.key, this.onViewAll, this.onProductTap});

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
