import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';

class ProductOrderSection extends StatelessWidget {
  final double quantity;
  final double minOrder;
  final double stock;
  final bool isInStock;
  final String unit;
  final String subtotalLabel;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const ProductOrderSection({
    super.key,
    required this.quantity,
    required this.minOrder,
    required this.stock,
    required this.isInStock,
    required this.unit,
    required this.subtotalLabel,
    required this.onDecrease,
    required this.onIncrease,
  });

  bool get canDecrease => quantity > minOrder;
  bool get canIncrease => quantity < stock;
  String _formatQty(double q) => NumberFormat.formatStock(q);
  String _unitSuffix(String s) => s.isNotEmpty ? ' $s' : '';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quantity', style: AppStyle.title),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppStyle.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppStyle.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Subtotal', style: AppStyle.caption),
                      const SizedBox(height: 2),
                      Text(
                        subtotalLabel,
                        style: AppStyle.title.copyWith(
                          color: AppStyle.primary,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${_formatQty(quantity)}${_unitSuffix(unit)} selected',
                    style: AppStyle.caption.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _stepperButton(
                    icon: Icons.remove,
                    enabled: canDecrease,
                    onPressed: onDecrease,
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatQty(quantity),
                        style: AppStyle.heading.copyWith(fontSize: 22),
                      ),
                      if (unit.isNotEmpty)
                        Text(
                          unit,
                          style: AppStyle.caption.copyWith(
                            color: AppStyle.textSecondary,
                          ),
                        ),
                    ],
                  ),
                  _stepperButton(
                    icon: Icons.add,
                    enabled: canIncrease,
                    onPressed: onIncrease,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (!isInStock)
                _outOfStockNotice()
              else ...[
                Text(
                  'Minimum order: ${_formatQty(minOrder)}${_unitSuffix(unit)}',
                  style: AppStyle.caption.copyWith(
                    color: AppStyle.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Available: ${_formatQty(stock)}${_unitSuffix(unit)}',
                  style: AppStyle.caption.copyWith(
                    color: AppStyle.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _outOfStockNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppStyle.error.withAlpha(20),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppStyle.error.withAlpha(35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 16, color: AppStyle.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Out of stock — you can browse this product but '
              'cannot order it right now.',
              style: AppStyle.caption.copyWith(
                color: AppStyle.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepperButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: enabled ? AppStyle.primary : AppStyle.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: enabled ? AppStyle.primary : AppStyle.border,
          ),
        ),
        child: Icon(
          icon,
          color: enabled ? AppStyle.white : AppStyle.textSecondary,
          size: 20,
        ),
      ),
    );
  }
}
