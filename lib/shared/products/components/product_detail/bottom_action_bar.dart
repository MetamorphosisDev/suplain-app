import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart';

class BottomActionBar extends StatelessWidget {
  final String subtotalLabel;
  final String quantityDisplay;
  final String unit;
  final bool isInStock;
  final bool isLoading;
  final VoidCallback onOrder;

  const BottomActionBar({
    super.key,
    required this.subtotalLabel,
    required this.quantityDisplay,
    required this.unit,
    required this.isInStock,
    required this.onOrder,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool canOrder = isInStock && !isLoading;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppStyle.surface,
        border: Border(top: BorderSide(color: AppStyle.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Subtotal', style: AppStyle.caption),
                const SizedBox(height: 2),
                Text(
                  subtotalLabel,
                  style: AppStyle.title.copyWith(
                    color: AppStyle.primary,
                    fontSize: 18,
                  ),
                ),
                if (unit.isNotEmpty)
                  Text(
                    '$quantityDisplay $unit',
                    style: AppStyle.caption.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          AppButtonBuilder(
            button: AppButton(
              label: isInStock ? 'Pesan Sekarang' : 'Stok Habis',
              onPressed: canOrder ? onOrder : null,
              variant: AppButtonVariant.primary,
              size: AppButtonSize.md,
              width: 140,
            ),
          ),
        ],
      ),
    );
  }
}
