import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart';

/// Unified empty state view
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double iconSize;
  final EdgeInsetsGeometry? padding;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.iconSize = 64,
    this.padding = const EdgeInsets.all(AppStyle.space6),
    this.mainAxisAlignment = MainAxisAlignment.center,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final hasLimitedHeight = constraints.hasBoundedHeight;
        final compact = hasLimitedHeight && constraints.maxHeight < 200;

        final effectiveIconSize = compact
            ? (constraints.maxHeight * 0.25).clamp(24.0, 40.0)
            : iconSize;

        final effectivePadding = compact
            ? const EdgeInsets.all(8)
            : padding ?? EdgeInsets.zero;

        final effectiveSpacing = compact ? 6.0 : AppStyle.space4;

        return Padding(
          padding: effectivePadding,
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              mainAxisAlignment: mainAxisAlignment,
              crossAxisAlignment: crossAxisAlignment,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: effectiveIconSize + 16,
                  height: effectiveIconSize + 16,
                  decoration: BoxDecoration(
                    color: AppStyle.primary.withAlpha(15),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      size: effectiveIconSize,
                      color: AppStyle.primary,
                    ),
                  ),
                ),
                SizedBox(height: effectiveSpacing),
                Text(
                  title,
                  style: AppStyle.headingSm,
                  textAlign: TextAlign.center,
                ),
                if (message != null && message!.isNotEmpty) ...[
                  SizedBox(height: compact ? 4 : AppStyle.space2),
                  Text(
                    message!,
                    style: AppStyle.bodyMd.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                if (actionLabel != null && onAction != null) ...[
                  SizedBox(height: effectiveSpacing),
                  AppButtonBuilder(
                    button: AppButtonBuilder.primary(
                      label: actionLabel!,
                      onPressed: onAction,
                      size: AppButtonSize.md,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class EmptyStates {
  static const EmptyState noProducts = EmptyState(
    icon: Icons.inventory_2_outlined,
    title: 'Belum Ada Produk',
    message: 'Belum ada produk yang tersedia.',
  );

  static const EmptyState noOrders = EmptyState(
    icon: Icons.shopping_bag_outlined,
    title: 'Belum Ada Pesanan',
    message: 'Pesananmu akan muncul di sini setelah kamu melakukan pemesanan.',
  );

  static const EmptyState noNotifications = EmptyState(
    icon: Icons.notifications_none_rounded,
    title: 'Belum Ada Notifikasi',
    message: 'Kamu sudah tidak ada notifikasi baru.',
  );

  static const EmptyState noSearchResults = EmptyState(
    icon: Icons.search_off_outlined,
    title: 'Tidak Ada Hasil',
    message: 'Coba ubah kata kunci atau filter pencarianmu.',
  );

  static const EmptyState noBusinessProfiles = EmptyState(
    icon: Icons.business_outlined,
    title: 'Belum Ada Profil Bisnis',
    message: 'Belum ada profil bisnis supplier yang tersedia.',
  );

  static const EmptyState noConnection = EmptyState(
    icon: Icons.wifi_off_outlined,
    title: 'Tidak Ada Koneksi Internet',
    message: 'Periksa koneksi internetmu lalu coba lagi.',
  );

  static EmptyState custom({
    required IconData icon,
    required String title,
    String? message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return EmptyState(
      icon: icon,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}

/// Unified error state view
class ErrorState extends StatelessWidget {
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData icon;
  final double iconSize;
  final EdgeInsetsGeometry? padding;
  final bool showRetry;

  const ErrorState({
    super.key,
    this.title = 'Terjadi Kesalahan',
    this.message,
    this.actionLabel = 'Coba Lagi',
    this.onAction,
    this.icon = Icons.error_outline,
    this.iconSize = 64,
    this.padding = const EdgeInsets.all(AppStyle.space6),
    this.showRetry = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding!,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: iconSize + 24,
            height: iconSize + 24,
            decoration: BoxDecoration(
              color: AppStyle.error.withAlpha(15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(icon, size: iconSize, color: AppStyle.error),
            ),
          ),
          const SizedBox(height: AppStyle.space4),
          Text(title, style: AppStyle.headingSm, textAlign: TextAlign.center),
          if (message != null && message!.isNotEmpty) ...[
            const SizedBox(height: AppStyle.space2),
            Text(
              message!,
              style: AppStyle.bodyMd.copyWith(color: AppStyle.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
          if (showRetry && actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppStyle.space4),
            AppButtonBuilder(
              button: AppButtonBuilder.primary(
                label: actionLabel!,
                onPressed: onAction,
                size: AppButtonSize.md,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Predefined error states for common scenarios
class ErrorStates {
  static const ErrorState generic = ErrorState(
    title: 'Terjadi Kesalahan',
    message: 'Terjadi kesalahan tak terduga. Silakan coba lagi.',
  );

  static const ErrorState network = ErrorState(
    title: 'Koneksi Bermasalah',
    message: 'Tidak dapat terhubung ke server. Periksa koneksi internetmu.',
  );

  static const ErrorState unauthorized = ErrorState(
    title: 'Sesi Berakhir',
    message: 'Silakan masuk kembali untuk melanjutkan.',
    actionLabel: 'Masuk',
  );

  static const ErrorState notFound = ErrorState(
    title: 'Tidak Ditemukan',
    message: 'Halaman atau data yang diminta tidak ditemukan.',
  );

  static ErrorState custom({
    required String title,
    String? message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return ErrorState(
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}

/// Unified loading state view
class LoadingState extends StatelessWidget {
  final String? message;
  final double size;
  final Color? color;
  final EdgeInsetsGeometry? padding;

  const LoadingState({
    super.key,
    this.message,
    this.size = 32,
    this.color,
    this.padding = const EdgeInsets.all(AppStyle.space6),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding!,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: color ?? AppStyle.primary,
            ),
          ),
          if (message != null && message!.isNotEmpty) ...[
            const SizedBox(height: AppStyle.space3),
            Text(
              message!,
              style: AppStyle.bodyMd.copyWith(color: AppStyle.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Full-screen loading overlay
class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  final String? message;
  final Color? backgroundColor;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: backgroundColor ?? AppStyle.overlay,
            child: Center(child: LoadingState(message: message)),
          ),
      ],
    );
  }
}

/// Skeleton loading for content placeholders
class SkeletonLoader extends StatelessWidget {
  final double? width;
  final double height;
  final double borderRadius;
  final bool isCircular;

  const SkeletonLoader({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = AppStyle.radiusMd,
    this.isCircular = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isCircular ? height : width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: isCircular
            ? BorderRadius.circular(height / 2)
            : BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// Predefined skeleton shapes
class SkeletonShapes {
  static Widget avatar({double size = AppStyle.avatarLg}) {
    return SkeletonLoader(width: size, height: size, isCircular: true);
  }

  static Widget textLine({
    double width = double.infinity,
    double height = 14,
    double borderRadius = AppStyle.radiusSm,
  }) {
    return SkeletonLoader(
      width: width,
      height: height,
      borderRadius: borderRadius,
    );
  }

  static Widget card({
    double width = double.infinity,
    double height = 180,
    double borderRadius = AppStyle.radiusLg,
  }) {
    return SkeletonLoader(
      width: width,
      height: height,
      borderRadius: borderRadius,
    );
  }

  static Widget button({
    double width = 120,
    double height = AppStyle.buttonHeightMd,
    double borderRadius = AppStyle.radiusMd,
  }) {
    return SkeletonLoader(
      width: width,
      height: height,
      borderRadius: borderRadius,
    );
  }

  static Widget listItem({
    double height = 80,
    double borderRadius = AppStyle.radiusMd,
  }) {
    return SkeletonLoader(
      width: double.infinity,
      height: height,
      borderRadius: borderRadius,
    );
  }
}
