import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../theme/app_style.dart';

/// Unified avatar component for user images, business logos, and placeholders.
/// Consistent sizing, fallback handling, and styling across the app.
class AppAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? initials;
  final double size;
  final AppAvatarShape shape;
  final Color? backgroundColor;
  final Color? textColor;
  final Border? border;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;
  final VoidCallback? onTap;
  final bool showEditIcon;
  final Color? editIconColor;
  final BorderRadius? borderRadius;

  const AppAvatar({
    super.key,
    this.imageUrl,
    this.initials,
    this.size = AppStyle.avatarMd,
    this.shape = AppAvatarShape.circle,
    this.backgroundColor,
    this.textColor,
    this.border,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
    this.onTap,
    this.showEditIcon = false,
    this.editIconColor,
    this.borderRadius,
  });

  /// Create avatar from user name (generates initials)
  factory AppAvatar.user({
    String? name,
    String? email,
    String? imageUrl,
    double size = AppStyle.avatarMd,
    Color? backgroundColor,
    Color? textColor,
    VoidCallback? onTap,
  }) {
    final initials = _generateInitials(name, email);
    return AppAvatar(
      imageUrl: imageUrl,
      initials: initials,
      size: size,
      backgroundColor: backgroundColor,
      textColor: textColor,
      onTap: onTap,
    );
  }

  /// Create avatar for business/logo
  factory AppAvatar.business({
    String? businessName,
    String? logoUrl,
    double size = AppStyle.avatarLg,
    Color? backgroundColor,
    VoidCallback? onTap,
  }) {
    final initials = _generateBusinessInitials(businessName);
    return AppAvatar(
      imageUrl: logoUrl,
      initials: initials,
      size: size,
      backgroundColor: backgroundColor ?? AppStyle.mint,
      textColor: AppStyle.primary,
      shape: AppAvatarShape.rounded,
      onTap: onTap,
    );
  }

  /// Create avatar for product image
  factory AppAvatar.product({
    String? imageUrl,
    double size = AppStyle.avatarXl,
    BorderRadius? borderRadius,
    VoidCallback? onTap,
  }) {
    return AppAvatar(
      imageUrl: imageUrl,
      size: size,
      shape: AppAvatarShape.rounded,
      borderRadius: borderRadius,
      onTap: onTap,
    );
  }

  static String _generateInitials(String? name, String? email) {
    if (name != null && name.trim().isNotEmpty) {
      final parts = name.trim().split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      }
      return name.trim()[0].toUpperCase();
    }
    if (email != null && email.isNotEmpty) {
      return email[0].toUpperCase();
    }
    return '?';
  }

  static String _generateBusinessInitials(String? name) {
    if (name != null && name.trim().isNotEmpty) {
      final parts = name.trim().split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      }
      return name.trim().substring(0, 2).toUpperCase();
    }
    return 'BP';
  }

  @override
  Widget build(BuildContext context) {
    final effectiveShape = shape;
    final effectiveSize = size;
    final effectiveBorderRadius = _getBorderRadius(
      effectiveShape,
      effectiveSize,
    );

    Widget avatar;

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      avatar = CachedNetworkImage(
        imageUrl: imageUrl!,
        width: effectiveSize,
        height: effectiveSize,
        fit: fit,
        placeholder: (context, url) =>
            _buildPlaceholder(effectiveSize, effectiveBorderRadius),
        errorWidget: (context, url, error) =>
            _buildErrorOrInitials(effectiveSize, effectiveBorderRadius),
        imageBuilder: (context, imageProvider) => Container(
          width: effectiveSize,
          height: effectiveSize,
          decoration: BoxDecoration(
            borderRadius: effectiveBorderRadius,
            image: DecorationImage(image: imageProvider, fit: fit),
            border: border,
          ),
        ),
      );
    } else {
      avatar = _buildInitialsOrPlaceholder(
        effectiveSize,
        effectiveBorderRadius,
      );
    }

    if (onTap != null || showEditIcon) {
      return GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            avatar,
            if (showEditIcon)
              Positioned(
                right: -4,
                bottom: -4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppStyle.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppStyle.surface, width: 2),
                    boxShadow: AppStyle.shadowSm,
                  ),
                  child: Icon(
                    Icons.edit_outlined,
                    size: effectiveSize * 0.25,
                    color: editIconColor ?? Colors.white,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return avatar;
  }

  BorderRadius _getBorderRadius(
    AppAvatarShape effectiveShape,
    double effectiveSize,
  ) {
    if (borderRadius != null) return borderRadius!;
    return effectiveShape == AppAvatarShape.rounded
        ? BorderRadius.circular(AppStyle.radiusMd)
        : BorderRadius.circular(effectiveSize / 2);
  }

  Widget _buildPlaceholder(
    double effectiveSize,
    BorderRadius effectiveBorderRadius,
  ) {
    if (placeholder != null) return placeholder!;

    return Container(
      width: effectiveSize,
      height: effectiveSize,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppStyle.mint.withAlpha(30),
        borderRadius: effectiveBorderRadius,
        border: border,
      ),
      child: Center(
        child: SizedBox(
          width: effectiveSize * 0.3,
          height: effectiveSize * 0.3,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppStyle.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorOrInitials(
    double effectiveSize,
    BorderRadius effectiveBorderRadius,
  ) {
    if (errorWidget != null) return errorWidget!;
    return _buildInitialsOrPlaceholder(effectiveSize, effectiveBorderRadius);
  }

  Widget _buildInitialsOrPlaceholder(
    double effectiveSize,
    BorderRadius effectiveBorderRadius,
  ) {
    if (initials != null && initials!.isNotEmpty) {
      return Container(
        width: effectiveSize,
        height: effectiveSize,
        decoration: BoxDecoration(
          color: backgroundColor ?? AppStyle.mint,
          borderRadius: effectiveBorderRadius,
          border: border,
        ),
        child: Center(
          child: Text(
            initials!,
            style: TextStyle(
              fontSize: effectiveSize * 0.35,
              fontWeight: FontWeight.w700,
              color:
                  textColor ??
                  (backgroundColor == AppStyle.mint
                      ? AppStyle.primary
                      : Colors.white),
              height: 1,
            ),
          ),
        ),
      );
    }

    // Default placeholder icon based on shape
    final icon = shape == AppAvatarShape.circle
        ? Icons.person_outline
        : Icons.image_not_supported_outlined;

    return Container(
      width: effectiveSize,
      height: effectiveSize,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppStyle.mint.withAlpha(30),
        borderRadius: effectiveBorderRadius,
        border: border,
      ),
      child: Center(
        child: Icon(
          icon,
          size: effectiveSize * 0.45,
          color: textColor ?? AppStyle.textSecondary,
        ),
      ),
    );
  }
}

enum AppAvatarShape { circle, rounded, square }

/// Avatar with a status indicator dot
class AppAvatarWithStatus extends StatelessWidget {
  final String? imageUrl;
  final String? initials;
  final double size;
  final Color statusColor;
  final double statusSize;
  final AppAvatarShape shape;
  final Color? backgroundColor;
  final Color? textColor;
  final Border? border;
  final VoidCallback? onTap;

  const AppAvatarWithStatus({
    super.key,
    this.imageUrl,
    this.initials,
    this.size = AppStyle.avatarMd,
    required this.statusColor,
    this.statusSize = 12,
    this.shape = AppAvatarShape.circle,
    this.backgroundColor,
    this.textColor,
    this.border,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = AppAvatar(
      imageUrl: imageUrl,
      initials: initials,
      size: size,
      shape: shape,
      backgroundColor: backgroundColor,
      textColor: textColor,
      border: border,
    );

    final statusPosition = _getStatusPosition();

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(
            right: statusPosition.dx,
            bottom: statusPosition.dy,
            child: Container(
              width: statusSize,
              height: statusSize,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
                border: Border.all(color: AppStyle.surface, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Offset _getStatusPosition() {
    final offset = size * 0.05;
    return Offset(offset, offset);
  }
}

/// Avatar group for showing multiple avatars (e.g., team members, collaborators)
class AppAvatarGroup extends StatelessWidget {
  final List<Widget> avatars;
  final int maxVisible;
  final double size;
  final double overlap;
  final Color? backgroundColor;
  final bool showCount;
  final TextStyle? countStyle;

  const AppAvatarGroup({
    super.key,
    required this.avatars,
    this.maxVisible = 5,
    this.size = AppStyle.avatarSm,
    this.overlap = 8,
    this.backgroundColor,
    this.showCount = true,
    this.countStyle,
  });

  @override
  Widget build(BuildContext context) {
    final visibleAvatars = avatars.take(maxVisible).toList();
    final remainingCount = avatars.length - maxVisible;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...visibleAvatars.asMap().entries.map((entry) {
          final index = entry.key;
          final avatar = entry.value;
          return Container(
            margin: EdgeInsets.only(left: index == 0 ? 0 : -overlap),
            child: SizedBox(width: size, height: size, child: avatar),
          );
        }),
        if (showCount && remainingCount > 0)
          Container(
            margin: EdgeInsets.only(left: -overlap),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: backgroundColor ?? AppStyle.background,
              shape: BoxShape.circle,
              border: Border.all(color: AppStyle.surface, width: 2),
            ),
            child: Center(
              child: Text(
                '+$remainingCount',
                style:
                    countStyle ??
                    AppStyle.captionMd.copyWith(
                      color: AppStyle.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
      ],
    );
  }
}
