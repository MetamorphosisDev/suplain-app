import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';

/// Unified dropdown component with consistent styling
class AppDropdown<T> extends StatelessWidget {
  final T? value;
  final String label;
  final String? hintText;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final FormFieldValidator<T>? validator;
  final bool enabled;
  final IconData? prefixIcon;
  final String? helperText;
  final EdgeInsetsGeometry? contentPadding;

  const AppDropdown({
    super.key,
    required this.value,
    required this.label,
    required this.items,
    required this.onChanged,
    this.hintText,
    this.validator,
    this.enabled = true,
    this.prefixIcon,
    this.helperText,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppStyle.bodySm.copyWith(color: AppStyle.textSecondary),
        hintText: hintText,
        hintStyle: AppStyle.bodySm.copyWith(color: AppStyle.textTertiary),
        helperText: helperText,
        helperStyle: AppStyle.captionSm.copyWith(color: AppStyle.textTertiary),
        prefixIcon: prefixIcon != null
            ? Icon(
                prefixIcon,
                size: AppStyle.iconSm,
                color: AppStyle.textSecondary,
              )
            : null,
        filled: true,
        fillColor: AppStyle.surface,
        contentPadding:
            contentPadding ??
            const EdgeInsets.symmetric(
              horizontal: AppStyle.space4,
              vertical: AppStyle.space3,
            ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyle.radiusInput),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyle.radiusInput),
          borderSide: BorderSide(color: AppStyle.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyle.radiusInput),
          borderSide: BorderSide(color: AppStyle.primary, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyle.radiusInput),
          borderSide: BorderSide(
            color: AppStyle.border.withAlpha(100),
            width: 1,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyle.radiusInput),
          borderSide: BorderSide(color: AppStyle.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyle.radiusInput),
          borderSide: BorderSide(color: AppStyle.error, width: 2),
        ),
      ),
      items: items,
      onChanged: enabled ? onChanged : null,
      validator: validator,
      dropdownColor: AppStyle.surface,
      style: AppStyle.bodyMd.copyWith(color: AppStyle.textPrimary),
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        size: AppStyle.iconMd,
        color: AppStyle.textSecondary,
      ),
      iconEnabledColor: AppStyle.textSecondary,
      iconDisabledColor: AppStyle.textTertiary,
      menuMaxHeight: 300,
      borderRadius: BorderRadius.circular(AppStyle.radiusMd),
    );
  }
}

/// Simple dropdown item builder for common use cases
class AppDropdownItem<T> {
  final T value;
  final String label;
  final String? subtitle;
  final IconData? leadingIcon;

  const AppDropdownItem({
    required this.value,
    required this.label,
    this.subtitle,
    this.leadingIcon,
  });
}

extension AppDropdownItemExtension<T> on List<AppDropdownItem<T>> {
  List<DropdownMenuItem<T>> toMenuItems() {
    return map(
      (item) => DropdownMenuItem<T>(
        value: item.value,
        child: Row(
          children: [
            if (item.leadingIcon != null) ...[
              Icon(
                item.leadingIcon!,
                size: AppStyle.iconSm,
                color: AppStyle.textSecondary,
              ),
              const SizedBox(width: AppStyle.space2),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.label,
                    style: AppStyle.bodyMd.copyWith(
                      color: AppStyle.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle!,
                      style: AppStyle.captionSm.copyWith(
                        color: AppStyle.textTertiary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ).toList();
  }
}
