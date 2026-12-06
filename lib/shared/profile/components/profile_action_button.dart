import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';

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
    final buttonStyle = isPrimary
        ? ElevatedButton.styleFrom(
            backgroundColor: AppStyle.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          )
        : OutlinedButton.styleFrom(
            foregroundColor: AppStyle.primary,
            side: BorderSide(color: AppStyle.primary, width: 1.5),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          );

    final child = isLoading
        ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: AppStyle.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isPrimary ? Colors.white : AppStyle.primary,
                ),
              ),
            ],
          );

    return SizedBox(
      width: width ?? double.infinity,
      child: isPrimary
          ? ElevatedButton(
              onPressed: onPressed,
              style: buttonStyle,
              child: child,
            )
          : OutlinedButton(
              onPressed: onPressed,
              style: buttonStyle,
              child: child,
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
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppStyle.error,
          side: BorderSide(color: AppStyle.error, width: 1.5),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppStyle.error,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_outline, size: 20, color: AppStyle.error),
                  const SizedBox(width: 8),
                  Text(
                    'Delete Account',
                    style: AppStyle.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppStyle.error,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
