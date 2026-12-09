import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';

/// Unified card component with consistent styling across the app
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final List<BoxShadow>? shadows;
  final BorderRadius? borderRadius;
  final Border? border;
  final VoidCallback? onTap;
  final bool interactive;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppStyle.space4),
    this.margin,
    this.color,
    this.shadows,
    this.borderRadius,
    this.border,
    this.onTap,
    this.interactive = false,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppStyle.surface,
        borderRadius: borderRadius ?? BorderRadius.circular(AppStyle.radiusLg),
        border: border ?? Border.all(color: AppStyle.border, width: 1),
        boxShadow: shadows ?? AppStyle.shadowSm,
      ),
      child: child,
    );

    if (!interactive || onTap == null) return card;

    return InkWell(
      onTap: onTap,
      borderRadius: borderRadius ?? BorderRadius.circular(AppStyle.radiusLg),
      child: card,
    );
  }
}

/// Elevated card variant with stronger shadow
class AppCardElevated extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final bool interactive;

  const AppCardElevated({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppStyle.space4),
    this.margin,
    this.color,
    this.borderRadius,
    this.onTap,
    this.interactive = false,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppStyle.surface,
        borderRadius: borderRadius ?? BorderRadius.circular(AppStyle.radiusLg),
        boxShadow: AppStyle.shadowMd,
      ),
      child: child,
    );

    if (!interactive || onTap == null) return card;

    return InkWell(
      onTap: onTap,
      borderRadius: borderRadius ?? BorderRadius.circular(AppStyle.radiusLg),
      child: card,
    );
  }
}

/// Outlined card variant (no shadow, just border)
class AppCardOutlined extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final BorderRadius? borderRadius;
  final BorderSide? borderSide;
  final VoidCallback? onTap;
  final bool interactive;

  const AppCardOutlined({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppStyle.space4),
    this.margin,
    this.color,
    this.borderRadius,
    this.borderSide,
    this.onTap,
    this.interactive = false,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppStyle.surface,
        borderRadius: borderRadius ?? BorderRadius.circular(AppStyle.radiusLg),
        border: borderSide != null
            ? Border.fromBorderSide(borderSide!)
            : Border.all(color: AppStyle.border, width: 1),
      ),
      child: child,
    );

    if (onTap == null) return card;

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius ?? BorderRadius.circular(AppStyle.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius ?? BorderRadius.circular(AppStyle.radiusLg),
        child: card,
      ),
    );
  }
}

/// Card with a colored accent border on the left
class AppCardAccented extends StatelessWidget {
  final Widget child;
  final Color accentColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final BorderRadius? borderRadius;

  const AppCardAccented({
    super.key,
    required this.child,
    required this.accentColor,
    this.padding = const EdgeInsets.all(AppStyle.space4),
    this.margin,
    this.color,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? AppStyle.surface,
        borderRadius: borderRadius ?? BorderRadius.circular(AppStyle.radiusLg),
        border: Border.all(color: AppStyle.border, width: 1),
        boxShadow: AppStyle.shadowSm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(
                  (borderRadius ?? BorderRadius.circular(AppStyle.radiusLg))
                      .topLeft
                      .x,
                ),
                bottomLeft: Radius.circular(
                  (borderRadius ?? BorderRadius.circular(AppStyle.radiusLg))
                      .bottomLeft
                      .x,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(padding: padding!, child: child),
          ),
        ],
      ),
    );
  }
}
