import 'package:flutter/material.dart';

import '../../theme/app_style.dart';

/// Unified status badge component.
/// Replaces all custom badge implementations across the app.
class StatusBadge extends StatelessWidget {
  final String status;
  final String? label;
  final Size size;
  final EdgeInsetsGeometry? padding;

  const StatusBadge({
    super.key,
    required this.status,
    this.label,
    this.size = const Size(10, 10),
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  @override
  Widget build(BuildContext context) {
    final displayLabel = label ?? AppStyle.getStatusLabel(status);
    final color = AppStyle.getStatusColor(status);
    final bgColor = AppStyle.getStatusBgColor(status);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppStyle.radiusChip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppStyle.space1),
          Text(
            displayLabel,
            style: AppStyle.captionLg.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
