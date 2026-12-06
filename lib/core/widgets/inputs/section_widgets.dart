import 'package:flutter/material.dart';

import '../../theme/app_style.dart';
import '../cards/app_card.dart';

/// Unified section header component
class AppSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  final EdgeInsetsGeometry? padding;
  final bool showDivider;

  const AppSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppStyle.space6,
      vertical: AppStyle.space4,
    ),
    this.showDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppStyle.titleMd.copyWith(
                        fontSize: AppStyle.bodySm.fontSize,
                        color: AppStyle.textPrimary,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: AppStyle.space1),
                      Text(
                        subtitle!,
                        style: AppStyle.captionMd.copyWith(
                          color: AppStyle.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (action != null) ...[action!],
            ],
          ),
          if (showDivider) ...[
            const SizedBox(height: AppStyle.space3),
            Divider(height: 1, color: AppStyle.divider),
          ],
        ],
      ),
    );
  }
}

/// Simple horizontal divider
class AppDivider extends StatelessWidget {
  final double height;
  final Color color;
  final double indent;
  final double endIndent;
  final double thickness;

  const AppDivider({
    super.key,
    this.height = AppStyle.space4,
    this.color = AppStyle.divider,
    this.indent = 0,
    this.endIndent = 0,
    this.thickness = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: height,
      color: color,
      indent: indent,
      endIndent: endIndent,
      thickness: thickness,
    );
  }
}

/// Info row - label + value pair with optional icon
class AppInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;
  final double labelWidth;
  final EdgeInsetsGeometry? padding;
  final bool showDivider;
  final Color? dividerColor;
  final int maxLines;
  final TextOverflow overflow;

  const AppInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
    this.labelWidth = 100,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppStyle.space4,
      vertical: AppStyle.space3,
    ),
    this.showDivider = false,
    this.dividerColor,
    this.maxLines = 2,
    this.overflow = TextOverflow.ellipsis,
  });

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: padding!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: AppStyle.iconSm,
                  color: iconColor ?? AppStyle.textTertiary,
                ),
                const SizedBox(width: AppStyle.space2),
              ],
              SizedBox(
                width: icon != null ? labelWidth - AppStyle.iconSm : labelWidth,
                child: Text(
                  label,
                  style: AppStyle.captionMd.copyWith(
                    color: AppStyle.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppStyle.space3),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    value,
                    style: AppStyle.bodyMd.copyWith(
                      color: AppStyle.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.right,
                    maxLines: maxLines,
                    overflow: overflow,
                  ),
                ),
              ),
            ],
          ),
          if (showDivider) ...[
            const SizedBox(height: AppStyle.space2),
            Divider(height: 1, color: dividerColor ?? AppStyle.divider),
          ],
        ],
      ),
    );

    return row;
  }
}

/// Info row group - multiple [AppInfoRow] items with consistent spacing
class AppInfoRowGroup extends StatelessWidget {
  final String title;
  final List<AppInfoRow> rows;
  final EdgeInsetsGeometry? padding;
  final bool showCardBackground;

  const AppInfoRowGroup({
    super.key,
    this.title = '',
    required this.rows,
    this.padding,
    this.showCardBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    final effectivePadding = padding ?? const EdgeInsets.all(AppStyle.space4);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.fromLTRB(
              effectivePadding is EdgeInsets
                  ? effectivePadding.left
                  : AppStyle.space4,
              0,
              effectivePadding is EdgeInsets
                  ? effectivePadding.right
                  : AppStyle.space4,
              AppStyle.space2,
            ),
            child: Text(
              title,
              style: AppStyle.titleMd.copyWith(
                color: AppStyle.textSecondary,
                fontSize: AppStyle.bodySm.fontSize,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
        ...rows.map(
          (row) => Padding(
            padding: EdgeInsets.only(
              left: effectivePadding is EdgeInsets
                  ? effectivePadding.left
                  : AppStyle.space4,
            ),
            child: row,
          ),
        ),
      ],
    );

    if (!showCardBackground) return content;

    return AppCard(padding: effectivePadding, child: content);
  }
}

/// Horizontal scrolling chip row for category filters
class AppChipRow extends StatelessWidget {
  final String selectedValue;
  final Map<String, String> options;
  final ValueChanged<String> onChanged;
  final EdgeInsetsGeometry? padding;
  final bool showClear;

  const AppChipRow({
    super.key,
    required this.selectedValue,
    required this.options,
    required this.onChanged,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppStyle.space6,
      vertical: AppStyle.space2,
    ),
    this.showClear = true,
  });

  @override
  Widget build(BuildContext context) {
    final allLabel = 'All';
    final allValue = '';

    final chips = [
      _buildChip(allValue, allLabel),
      ...options.entries.map((e) => _buildChip(e.key, e.value)),
    ];

    return SingleChildScrollView(
      padding: padding,
      scrollDirection: Axis.horizontal,
      child: Row(children: chips),
    );
  }

  Widget _buildChip(String value, String label) {
    final isSelected = selectedValue == value;

    return Padding(
      padding: const EdgeInsets.only(right: AppStyle.space2),
      child: Material(
        color: isSelected ? AppStyle.primary : AppStyle.surface,
        borderRadius: BorderRadius.circular(AppStyle.radiusFull),
        child: InkWell(
          onTap: () => onChanged(value),
          borderRadius: BorderRadius.circular(AppStyle.radiusFull),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppStyle.space4,
              vertical: AppStyle.space2,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppStyle.radiusFull),
              border: Border.all(
                color: isSelected ? AppStyle.primary : AppStyle.border,
                width: 1,
              ),
            ),
            child: Text(
              label,
              style: AppStyle.bodySm.copyWith(
                color: isSelected ? Colors.white : AppStyle.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Progress indicator for loading states
class AppProgressIndicator extends StatelessWidget {
  final double value;
  final double size;
  final Color color;
  final int segments;

  const AppProgressIndicator({
    super.key,
    required this.value,
    this.size = 32,
    this.color = AppStyle.primary,
    this.segments = 1,
  });

  @override
  Widget build(BuildContext context) {
    if (segments <= 1) {
      return CircularProgressIndicator(
        value: value,
        strokeWidth: 3,
        color: color,
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        value: value,
        strokeWidth: 3,
        color: color,
        backgroundColor: color.withAlpha(30),
      ),
    );
  }
}

/// Statistic display card
class AppStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;
  final String? change;
  final bool isPositive;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const AppStatCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
    this.change,
    this.isPositive = true,
    this.padding = const EdgeInsets.all(AppStyle.space4),
    this.margin = const EdgeInsets.only(right: AppStyle.space3),
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: padding,
      margin: margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Container(
              width: AppStyle.avatarSm,
              height: AppStyle.avatarSm,
              decoration: BoxDecoration(
                color: (iconColor ?? AppStyle.primary).withAlpha(15),
                borderRadius: BorderRadius.circular(AppStyle.radiusSm),
              ),
              child: Icon(
                icon,
                size: AppStyle.iconMd,
                color: iconColor ?? AppStyle.primary,
              ),
            ),
          if (icon != null) const SizedBox(height: AppStyle.space2),
          Text(
            label,
            style: AppStyle.captionMd.copyWith(color: AppStyle.textSecondary),
          ),
          const SizedBox(height: AppStyle.space1),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: AppStyle.displaySmall.copyWith(fontSize: 20),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              if (change != null && change!.isNotEmpty) ...[
                const SizedBox(width: AppStyle.space1),
                Text(
                  change!,
                  style: AppStyle.captionSm.copyWith(
                    color: isPositive ? AppStyle.success : AppStyle.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Tag/Label chip
class AppTag extends StatelessWidget {
  final String label;
  final Color? color;
  final Color? backgroundColor;
  final IconData? icon;
  final double size;
  final bool filled;

  const AppTag({
    super.key,
    required this.label,
    this.color,
    this.backgroundColor,
    this.icon,
    this.size = 12,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppStyle.textSecondary;
    final effectiveBg = filled
        ? backgroundColor ?? AppStyle.mint
        : Colors.transparent;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.space2,
        vertical: AppStyle.space1,
      ),
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: BorderRadius.circular(AppStyle.radiusFull),
        border: filled ? null : Border.all(color: AppStyle.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: size - 2, color: effectiveColor),
            const SizedBox(width: AppStyle.space1),
          ],
          Text(
            label,
            style: AppStyle.captionSm.copyWith(
              color: effectiveColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
