import 'package:flutter/material.dart';

import 'package:suplain_application/core/widgets/buttons/app_button.dart';

class ProfileActionButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isPrimary;
  final IconData? icon;
  final double? width;

  const ProfileActionButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isPrimary = true,
    this.icon,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final variant = isPrimary
        ? AppButtonVariant.primary
        : AppButtonVariant.outline;

    return AppButtonBuilder(
      button: AppButton(
        label: label,
        icon: icon,
        onPressed: isLoading ? null : onPressed,
        variant: variant,
        size: AppButtonSize.md,
        width: width ?? double.infinity,
      ),
    );
  }
}

class ProfileDeleteButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;

  const ProfileDeleteButton({
    super.key,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppButtonBuilder(
      button: AppButton(
        label: "Delete Account",
        icon: Icons.delete_outline,
        onPressed: isLoading ? null : onPressed,
        variant: AppButtonVariant.destructiveOutline,
        size: AppButtonSize.md,
        width: double.infinity,
      ),
    );
  }
}
