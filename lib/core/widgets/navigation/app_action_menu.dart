import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';

/// Action menu item model
class AppActionMenuItem {
  final String value;
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final Color? labelColor;
  final bool isDestructive;

  const AppActionMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.iconColor,
    this.labelColor,
    this.isDestructive = false,
  });
}

/// Unified action menu (popup menu) with consistent styling
class AppActionMenu extends StatelessWidget {
  final List<AppActionMenuItem> items;
  final ValueChanged<String> onSelected;
  final Widget? icon;
  final String? tooltip;
  final EdgeInsetsGeometry? padding;
  final Offset? offset;
  final bool enableFeedback;

  const AppActionMenu({
    super.key,
    required this.items,
    required this.onSelected,
    this.icon,
    this.tooltip,
    this.padding,
    this.offset,
    this.enableFeedback = true,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      tooltip: tooltip ?? 'Aksi',
      iconSize: AppStyle.iconMd,
      offset: offset ?? const Offset(0, 40),
      enableFeedback: enableFeedback,
      icon:
          icon ??
          const SizedBox(
            width: 32,
            height: 32,
            child: Icon(
              Icons.more_vert_rounded,
              color: AppStyle.textSecondary,
              size: AppStyle.iconMd,
            ),
          ),
      onSelected: onSelected,
      itemBuilder: (context) => items.map((item) {
        final isDestructive = item.isDestructive;
        final effectiveIconColor =
            item.iconColor ??
            (isDestructive ? AppStyle.error : AppStyle.textSecondary);
        final effectiveLabelColor =
            item.labelColor ??
            (isDestructive ? AppStyle.error : AppStyle.textPrimary);

        return PopupMenuItem<String>(
          value: item.value,
          padding: const EdgeInsets.symmetric(
            horizontal: AppStyle.space4,
            vertical: AppStyle.space2,
          ),
          child: Row(
            children: [
              if (item.icon != null) ...[
                Icon(
                  item.icon!,
                  size: AppStyle.iconSm,
                  color: effectiveIconColor,
                ),
                const SizedBox(width: AppStyle.space2),
              ],
              Text(
                item.label,
                style: AppStyle.bodySm.copyWith(
                  color: effectiveLabelColor,
                  fontWeight: isDestructive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        );
      }).toList(),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyle.radiusMd),
      ),
      color: AppStyle.surface,
      elevation: 2,
      shadowColor: AppStyle.shadow,
    );
  }
}

/// Convenience method for common product actions
class ProductActionMenu {
  static List<AppActionMenuItem> forSupplierProduct({
    required bool isAvailable,
    required VoidCallback onEdit,
    required VoidCallback onToggle,
    required VoidCallback onDelete,
  }) {
    return [
      AppActionMenuItem(
        value: 'edit',
        label: 'Edit Produk',
        icon: Icons.edit_outlined,
        iconColor: AppStyle.primary,
      ),
      AppActionMenuItem(
        value: 'toggle',
        label: isAvailable ? 'Nonaktifkan' : 'Aktifkan',
        icon: isAvailable
            ? Icons.visibility_off_outlined
            : Icons.visibility_outlined,
        iconColor: isAvailable ? AppStyle.accent : AppStyle.success,
      ),
      AppActionMenuItem(
        value: 'delete',
        label: 'Hapus',
        icon: Icons.delete_outline,
        iconColor: AppStyle.error,
        isDestructive: true,
      ),
    ];
  }

  static List<AppActionMenuItem> forOrderActions({
    required bool canConfirm,
    required bool canReject,
    required bool canShip,
    required bool canCancel,
    required VoidCallback? onConfirm,
    required VoidCallback? onReject,
    required VoidCallback? onShip,
    required VoidCallback? onCancel,
  }) {
    final items = <AppActionMenuItem>[];

    if (canConfirm && onConfirm != null) {
      items.add(
        AppActionMenuItem(
          value: 'confirm',
          label: 'Konfirmasi',
          icon: Icons.check_circle_outline,
          iconColor: AppStyle.success,
        ),
      );
    }
    if (canReject && onReject != null) {
      items.add(
        AppActionMenuItem(
          value: 'reject',
          label: 'Tolak',
          icon: Icons.cancel_outlined,
          iconColor: AppStyle.error,
        ),
      );
    }
    if (canShip && onShip != null) {
      items.add(
        AppActionMenuItem(
          value: 'ship',
          label: 'Kirim',
          icon: Icons.local_shipping_outlined,
          iconColor: AppStyle.primary,
        ),
      );
    }
    if (canCancel && onCancel != null) {
      items.add(
        AppActionMenuItem(
          value: 'cancel',
          label: 'Batalkan',
          icon: Icons.close_outlined,
          iconColor: AppStyle.error,
          isDestructive: true,
        ),
      );
    }
    return items;
  }
}
