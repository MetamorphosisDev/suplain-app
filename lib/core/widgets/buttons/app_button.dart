import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_style.dart';

/// Unified button system with consistent sizing, spacing, and styling.
/// All buttons share the same visual language: Plus Jakarta Sans font,
/// consistent border radius, and predictable height.
class AppButton {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool iconTrailing;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Widget? child;

  const AppButton({
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.iconTrailing = false,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.width,
    this.padding,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.child,
  });

  @override
  String toString() => 'AppButton($label)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppButton &&
          runtimeType == other.runtimeType &&
          label == other.label &&
          variant == other.variant &&
          size == other.size;

  @override
  int get hashCode => label.hashCode ^ variant.hashCode ^ size.hashCode;
}

enum AppButtonVariant {
  primary,
  secondary,
  outline,
  text,
  destructive,
  destructiveOutline,
  ghost,
}

enum AppButtonSize {
  xs,
  sm,
  md,
  lg,
}

/// Build a button from an [AppButton] config.
/// This keeps the builder API clean while the [AppButton] object is the
/// single source of truth for the button spec.
class AppButtonBuilder extends StatelessWidget {
  final AppButton button;

  const AppButtonBuilder({super.key, required this.button});

  static AppButton primary({
    required String label,
    VoidCallback? onPressed,
    bool isLoading = false,
    IconData? icon,
    bool iconTrailing = false,
    AppButtonSize size = AppButtonSize.md,
    double? width,
    Color? backgroundColor,
    Color? foregroundColor,
  }) =>
      AppButton(
        label: label,
        onPressed: onPressed,
        isLoading: isLoading,
        icon: icon,
        iconTrailing: iconTrailing,
        variant: AppButtonVariant.primary,
        size: size,
        width: width,
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
      );

  static AppButton secondary({
    required String label,
    VoidCallback? onPressed,
    bool isLoading = false,
    IconData? icon,
    bool iconTrailing = false,
    AppButtonSize size = AppButtonSize.md,
    double? width,
    Color? backgroundColor,
    Color? foregroundColor,
  }) =>
      AppButton(
        label: label,
        onPressed: onPressed,
        isLoading: isLoading,
        icon: icon,
        iconTrailing: iconTrailing,
        variant: AppButtonVariant.secondary,
        size: size,
        width: width,
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
      );

  static AppButton outline({
    required String label,
    VoidCallback? onPressed,
    bool isLoading = false,
    IconData? icon,
    bool iconTrailing = false,
    AppButtonSize size = AppButtonSize.md,
    double? width,
    Color? borderColor,
    Color? foregroundColor,
  }) =>
      AppButton(
        label: label,
        onPressed: onPressed,
        isLoading: isLoading,
        icon: icon,
        iconTrailing: iconTrailing,
        variant: AppButtonVariant.outline,
        size: size,
        width: width,
        backgroundColor: borderColor,
        foregroundColor: foregroundColor,
      );

  static AppButton destructive({
    required String label,
    VoidCallback? onPressed,
    bool isLoading = false,
    IconData? icon,
    bool iconTrailing = false,
    AppButtonSize size = AppButtonSize.md,
    double? width,
  }) =>
      AppButton(
        label: label,
        onPressed: onPressed,
        isLoading: isLoading,
        icon: icon,
        iconTrailing: iconTrailing,
        variant: AppButtonVariant.destructive,
        size: size,
        width: width,
      );

  static AppButton text({
    required String label,
    VoidCallback? onPressed,
    IconData? icon,
    AppButtonSize size = AppButtonSize.md,
    double? width,
    Color? foregroundColor,
  }) =>
      AppButton(
        label: label,
        onPressed: onPressed,
        icon: icon,
        variant: AppButtonVariant.text,
        size: size,
        width: width,
        foregroundColor: foregroundColor,
      );

  @override
  Widget build(BuildContext context) {
    final b = button;
    final size = _getSize(b.size);
    final radius = b.borderRadius ?? BorderRadius.circular(size.radius);
    final bgColor = _getBackgroundColor(b);
    final fgColor = _getForegroundColor(b, size);
    final iconSize = size.iconSize;

    final Widget childWidget;
    if (b.child != null) {
      childWidget = b.child!;
    } else if (b.isLoading) {
      childWidget = SizedBox(
        width: size.height * 0.45,
        height: size.height * 0.45,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: b.variant == AppButtonVariant.outline ||
                  b.variant == AppButtonVariant.text ||
                  b.variant == AppButtonVariant.ghost
              ? fgColor
              : (b.foregroundColor ?? Colors.white),
        ),
      );
    } else {
      childWidget = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (b.icon != null && !b.iconTrailing) ...[
            Icon(b.icon, size: iconSize),
            if (b.label.isNotEmpty) const SizedBox(width: AppStyle.space2),
          ],
          Text(
            b.label,
            style: _getTextStyle(b, fgColor, size),
          ),
          if (b.icon != null && b.iconTrailing) ...[
            if (b.label.isNotEmpty) const SizedBox(width: AppStyle.space2),
            Icon(b.icon, size: iconSize),
          ],
        ],
      );
    }

    final Widget buttonWidget = switch (b.variant) {
      AppButtonVariant.primary ||
      AppButtonVariant.secondary ||
      AppButtonVariant.destructive ||
      AppButtonVariant.destructiveOutline =>
        SizedBox(
          width: b.width ?? double.infinity,
          height: size.height,
          child: ElevatedButton(
            onPressed: b.isLoading ? null : b.onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: bgColor,
              foregroundColor: fgColor,
              elevation: 0,
              shadowColor: AppStyle.shadow,
              shape: RoundedRectangleBorder(borderRadius: radius),
              padding: b.padding,
            ),
            child: childWidget,
          ),
        ),
      AppButtonVariant.outline => SizedBox(
          width: b.width ?? double.infinity,
          height: size.height,
          child: OutlinedButton(
            onPressed: b.isLoading ? null : b.onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: fgColor,
              side: BorderSide(
                color: bgColor,
                width: 1.5,
              ),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: radius),
              padding: b.padding,
            ),
            child: childWidget,
          ),
        ),
      AppButtonVariant.text => SizedBox(
          width: b.width,
          height: size.height,
          child: TextButton(
            onPressed: b.onPressed,
            style: TextButton.styleFrom(
              foregroundColor: fgColor,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: radius),
              padding: b.padding ??
                  const EdgeInsets.symmetric(
                    horizontal: AppStyle.space4,
                    vertical: AppStyle.space3,
                  ),
            ),
            child: childWidget,
          ),
        ),
      AppButtonVariant.ghost => SizedBox(
          width: b.width,
          height: size.height,
          child: InkWell(
            onTap: b.onPressed,
            borderRadius: radius,
            child: Container(
              padding: b.padding ??
                  const EdgeInsets.symmetric(
                    horizontal: AppStyle.space4,
                    vertical: AppStyle.space3,
                  ),
              child: Center(child: childWidget),
            ),
          ),
        ),
    };

    return buttonWidget;
  }

  _SizeSpec _getSize(AppButtonSize size) {
    return switch (size) {
      AppButtonSize.xs => _SizeSpec(
          height: AppStyle.buttonHeightXs,
          radius: AppStyle.radiusMd,
          iconSize: AppStyle.iconSm,
          labelStyle: AppStyle.buttonSm,
          fontSize: 12,
        ),
      AppButtonSize.sm => _SizeSpec(
          height: AppStyle.buttonHeightSm,
          radius: AppStyle.radiusMd,
          iconSize: AppStyle.iconMd,
          labelStyle: AppStyle.buttonSm,
          fontSize: 13,
        ),
      AppButtonSize.md => _SizeSpec(
          height: AppStyle.buttonHeightMd,
          radius: AppStyle.radiusMd,
          iconSize: AppStyle.iconMd,
          labelStyle: AppStyle.buttonMd,
          fontSize: 14,
        ),
      AppButtonSize.lg => _SizeSpec(
          height: AppStyle.buttonHeightLg,
          radius: AppStyle.radiusLg,
          iconSize: AppStyle.iconLg,
          labelStyle: AppStyle.buttonLg,
          fontSize: 16,
        ),
    };
  }

  Color _getBackgroundColor(AppButton b) {
    if (b.backgroundColor != null) return b.backgroundColor!;
    return switch (b.variant) {
      AppButtonVariant.primary => AppStyle.primary,
      AppButtonVariant.secondary => AppStyle.secondary,
      AppButtonVariant.destructive => AppStyle.error,
      AppButtonVariant.destructiveOutline => Colors.transparent,
      AppButtonVariant.outline => Colors.transparent,
      AppButtonVariant.text || AppButtonVariant.ghost => Colors.transparent,
    };
  }

  Color _getForegroundColor(AppButton b, _SizeSpec size) {
    if (b.foregroundColor != null) return b.foregroundColor!;
    return switch (b.variant) {
      AppButtonVariant.outline => AppStyle.primary,
      AppButtonVariant.destructiveOutline => AppStyle.error,
      AppButtonVariant.text => AppStyle.primary,
      AppButtonVariant.ghost => AppStyle.textPrimary,
      AppButtonVariant.primary ||
      AppButtonVariant.secondary ||
      AppButtonVariant.destructive => Colors.white,
    };
  }

  TextStyle _getTextStyle(AppButton b, Color fgColor, _SizeSpec size) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size.fontSize,
      fontWeight: FontWeight.w600,
      color: fgColor,
      height: 1.2,
    );
  }
}

class _SizeSpec {
  final double height;
  final double radius;
  final double iconSize;
  final TextStyle labelStyle;
  final double fontSize;

  const _SizeSpec({
    required this.height,
    required this.radius,
    required this.iconSize,
    required this.labelStyle,
    required this.fontSize,
  });
}
