import 'package:flutter/material.dart';

import '../../theme/app_style.dart';

/// Unified status badge component for consistent status display across the app.
/// Supports order status, payment status, stock status, and custom statuses.
class StatusBadge extends StatelessWidget {
  final String label;
  final StatusBadgeType type;
  final StatusBadgeSize size;
  final bool showIcon;
  final IconData? customIcon;
  final Color? customColor;
  final Color? customBackgroundColor;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  const StatusBadge({
    super.key,
    required this.label,
    required this.type,
    this.size = StatusBadgeSize.md,
    this.showIcon = false,
    this.customIcon,
    this.customColor,
    this.customBackgroundColor,
    this.padding,
    this.borderRadius,
    this.onTap,
  });

  /// Create from order status string
  factory StatusBadge.orderStatus(
    String status, {
    StatusBadgeSize size = StatusBadgeSize.md,
    bool showIcon = false,
    VoidCallback? onTap,
  }) {
    return StatusBadge(
      label: _getOrderStatusLabel(status),
      type: _getOrderStatusType(status),
      size: size,
      showIcon: showIcon,
      onTap: onTap,
    );
  }

  /// Create from payment status string
  factory StatusBadge.paymentStatus(
    String status, {
    StatusBadgeSize size = StatusBadgeSize.md,
    bool showIcon = false,
    VoidCallback? onTap,
  }) {
    return StatusBadge(
      label: _getPaymentStatusLabel(status),
      type: _getPaymentStatusType(status),
      size: size,
      showIcon: showIcon,
      onTap: onTap,
    );
  }

  /// Create from stock status
  factory StatusBadge.stockStatus({
    required double stock,
    required double minOrder,
    StatusBadgeSize size = StatusBadgeSize.md,
    bool showIcon = false,
    VoidCallback? onTap,
  }) {
    if (stock <= 0) {
      return StatusBadge(
        label: 'Out of Stock',
        type: StatusBadgeType.destructive,
        size: size,
        showIcon: showIcon,
        onTap: onTap,
      );
    } else if (stock <= minOrder) {
      return StatusBadge(
        label: 'Low Stock',
        type: StatusBadgeType.warning,
        size: size,
        showIcon: showIcon,
        onTap: onTap,
      );
    } else {
      return StatusBadge(
        label: 'In Stock',
        type: StatusBadgeType.success,
        size: size,
        showIcon: showIcon,
        onTap: onTap,
      );
    }
  }

  /// Create a custom badge with custom colors
  factory StatusBadge.custom({
    required String label,
    required Color color,
    required Color backgroundColor,
    StatusBadgeSize size = StatusBadgeSize.md,
    IconData? icon,
    VoidCallback? onTap,
  }) {
    return StatusBadge(
      label: label,
      type: StatusBadgeType.custom,
      size: size,
      showIcon: icon != null,
      customIcon: icon,
      customColor: color,
      customBackgroundColor: backgroundColor,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final spec = _getSizeSpec(size);
    final (fgColor, bgColor, icon) = _resolveColorsAndIcon();

    final badge = Container(
      padding: padding ??
          EdgeInsets.symmetric(
            horizontal: spec.horizontalPadding,
            vertical: spec.verticalPadding,
          ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: borderRadius ?? BorderRadius.circular(spec.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon && icon != null) ...[
            Icon(icon, size: spec.iconSize, color: fgColor),
            SizedBox(width: spec.iconGap),
          ],
          Flexible(
            child: Text(
              label,
              style: spec.textStyle.copyWith(color: fgColor),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: borderRadius ?? BorderRadius.circular(spec.radius),
        child: badge,
      );
    }

    return badge;
  }

  (Color, Color, IconData?) _resolveColorsAndIcon() {
    if (type == StatusBadgeType.custom) {
      return (
        customColor ?? AppStyle.textPrimary,
        customBackgroundColor ?? AppStyle.background,
        customIcon,
      );
    }

    return switch (type) {
      StatusBadgeType.success => (
          AppStyle.success,
          AppStyle.mint,
          Icons.check_circle_outline,
        ),
      StatusBadgeType.warning => (
          AppStyle.accent,
          Color(0xFFFEF3E2),
          Icons.warning_amber_outlined,
        ),
      StatusBadgeType.destructive => (
          AppStyle.error,
          Color(0xFFFDECEC),
          Icons.cancel_outlined,
        ),
      StatusBadgeType.info => (
          AppStyle.secondary,
          Color(0xFFE0F2F1),
          Icons.info_outline,
        ),
      StatusBadgeType.neutral => (
          AppStyle.textSecondary,
          AppStyle.background,
          Icons.remove_outlined,
        ),
      StatusBadgeType.pending => (
          AppStyle.accent,
          Color(0xFFFEF3E2),
          Icons.hourglass_empty,
        ),
      StatusBadgeType.processing => (
          AppStyle.primary,
          AppStyle.mint,
          Icons.sync_outlined,
        ),
      StatusBadgeType.completed => (
          AppStyle.success,
          AppStyle.mint,
          Icons.check_circle_outline,
        ),
      StatusBadgeType.cancelled => (
          AppStyle.textSecondary,
          AppStyle.background,
          Icons.cancel_outlined,
        ),
      StatusBadgeType.custom => (
          customColor ?? AppStyle.textPrimary,
          customBackgroundColor ?? AppStyle.background,
          customIcon,
        ),
    };
  }

  _SizeSpec _getSizeSpec(StatusBadgeSize size) {
    return switch (size) {
      StatusBadgeSize.xs => _SizeSpec(
          radius: AppStyle.radiusXs,
          horizontalPadding: AppStyle.space2,
          verticalPadding: AppStyle.space0,
          iconSize: AppStyle.iconXs,
          iconGap: AppStyle.space1,
          textStyle: AppStyle.overline,
        ),
      StatusBadgeSize.sm => _SizeSpec(
          radius: AppStyle.radiusSm,
          horizontalPadding: AppStyle.space3,
          verticalPadding: AppStyle.space1,
          iconSize: AppStyle.iconSm,
          iconGap: AppStyle.space2,
          textStyle: AppStyle.captionSm,
        ),
      StatusBadgeSize.md => _SizeSpec(
          radius: AppStyle.radiusMd,
          horizontalPadding: AppStyle.space3,
          verticalPadding: AppStyle.space2,
          iconSize: AppStyle.iconSm,
          iconGap: AppStyle.space2,
          textStyle: AppStyle.captionMd,
        ),
      StatusBadgeSize.lg => _SizeSpec(
          radius: AppStyle.radiusLg,
          horizontalPadding: AppStyle.space4,
          verticalPadding: AppStyle.space2,
          iconSize: AppStyle.iconMd,
          iconGap: AppStyle.space2,
          textStyle: AppStyle.captionLg,
        ),
    };
  }

  static String _getOrderStatusLabel(String status) {
    return switch (status.toLowerCase()) {
      'pending' => 'Pending',
      'confirmed' => 'Confirmed',
      'rejected' => 'Rejected',
      'completed' => 'Completed',
      'cancelled' => 'Cancelled',
      _ => status,
    };
  }

  static StatusBadgeType _getOrderStatusType(String status) {
    return switch (status.toLowerCase()) {
      'pending' => StatusBadgeType.pending,
      'confirmed' => StatusBadgeType.processing,
      'completed' => StatusBadgeType.completed,
      'rejected' => StatusBadgeType.destructive,
      'cancelled' => StatusBadgeType.cancelled,
      _ => StatusBadgeType.neutral,
    };
  }

  static String _getPaymentStatusLabel(String status) {
    return switch (status.toLowerCase()) {
      'paid' => 'Paid',
      'pending' => 'Pending',
      'failed' => 'Failed',
      'expired' => 'Expired',
      'refunded' => 'Refunded',
      _ => status,
    };
  }

  static StatusBadgeType _getPaymentStatusType(String status) {
    return switch (status.toLowerCase()) {
      'paid' => StatusBadgeType.completed,
      'pending' => StatusBadgeType.pending,
      'failed' => StatusBadgeType.destructive,
      'expired' => StatusBadgeType.cancelled,
      'refunded' => StatusBadgeType.info,
      _ => StatusBadgeType.neutral,
    };
  }
}

enum StatusBadgeType {
  success,
  warning,
  destructive,
  info,
  neutral,
  pending,
  processing,
  completed,
  cancelled,
  custom,
}

enum StatusBadgeSize {
  xs,
  sm,
  md,
  lg,
}

class _SizeSpec {
  final double radius;
  final double horizontalPadding;
  final double verticalPadding;
  final double iconSize;
  final double iconGap;
  final TextStyle textStyle;

  const _SizeSpec({
    required this.radius,
    required this.horizontalPadding,
    required this.verticalPadding,
    required this.iconSize,
    required this.iconGap,
    required this.textStyle,
  });
}

/// Badge with a colored dot indicator (for lists, cards)
class StatusDotBadge extends StatelessWidget {
  final String label;
  final Color dotColor;
  final Color? textColor;
  final StatusBadgeSize size;
  final double dotSize;
  final double gap;

  const StatusDotBadge({
    super.key,
    required this.label,
    required this.dotColor,
    this.textColor,
    this.size = StatusBadgeSize.md,
    this.dotSize = 8,
    this.gap = 6,
  });

  @override
  Widget build(BuildContext context) {
    final spec = _getTextStyle(size);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: dotSize,
          height: dotSize,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: gap),
        Text(
          label,
          style: spec.copyWith(color: textColor ?? AppStyle.textPrimary),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  TextStyle _getTextStyle(StatusBadgeSize size) {
    return switch (size) {
      StatusBadgeSize.xs => AppStyle.captionSm,
      StatusBadgeSize.sm => AppStyle.captionSm,
      StatusBadgeSize.md => AppStyle.captionMd,
      StatusBadgeSize.lg => AppStyle.captionLg,
    };
  }
}