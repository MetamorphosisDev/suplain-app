import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';

class ProductInformation extends StatelessWidget {
  final List<(String, String)> rows;

  const ProductInformation({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Product Information', style: AppStyle.title),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppStyle.surface,
            borderRadius: BorderRadius.circular(AppStyle.radiusLg),
            border: Border.all(color: AppStyle.border),
          ),
          child: Column(
            children: [
              for (int i = 0; i < rows.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 110,
                        child: Text(
                          rows[i].$1,
                          style: AppStyle.caption.copyWith(
                            color: AppStyle.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          rows[i].$2,
                          style: AppStyle.body.copyWith(
                            color: AppStyle.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < rows.length - 1)
                  const Divider(height: 1, color: AppStyle.border),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
