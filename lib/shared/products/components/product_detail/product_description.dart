import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';

class ProductDescription extends StatelessWidget {
  final String text;

  const ProductDescription({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Description', style: AppStyle.title),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppStyle.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppStyle.border),
          ),
          child: Text(
            text,
            style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
          ),
        ),
      ],
    );
  }
}
