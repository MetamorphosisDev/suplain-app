import 'package:flutter/material.dart';

import '../../../styles/style.dart';
import '../home_page/carousel_bar.dart';
import '../home_page/services/product_section.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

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

          Text('New', style: AppStyle.title),
          const SizedBox(height: 16),

          ProductSection(limit: 6),
        ],
      ),
    );
  }
}
