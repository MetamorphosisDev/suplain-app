import 'package:flutter/material.dart';

import '../styles/style.dart';
import 'app_button.dart';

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
    return Padding(
      padding: padding!,
      child: Column(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: iconSize + 24,
            height: iconSize + 24,
            decoration: BoxDecoration(
              color: AppStyle.primary.withAlpha(15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                icon,
                size: iconSize,
                color: AppStyle.primary,
              ),
            ),
          ),
          const SizedBox(height: AppStyle.space4),
          Text(
            title,
            style: AppStyle.headingSm,
            textAlign: TextAlign.center,
          ),
          if (message != null && message!.isNotEmpty) ...[
            const SizedBox(height: AppStyle.space2),
            Text(
              message!,
              style: AppStyle.bodyMd.copyWith(color: AppStyle.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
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

/// Predefined empty states for common scenarios
class EmptyStates {
  static const EmptyState noProducts = EmptyState(
    icon: Icons.inventory_2_outlined,
    title: 'No Products Found',
    message: 'There are no products available at the moment.',
  );

  static const EmptyState noOrders = EmptyState(
    icon: Icons.shopping_bag_outlined,
    title: 'No Orders Yet',
    message: 'Your orders will appear here once you place them.',
  );

  static const EmptyState noNotifications = EmptyState(
    icon: Icons.notifications_none_rounded,
    title: 'No Notifications',
    message: 'You\'re all caught up! New notifications will appear here.',
  );

  static const EmptyState noSearchResults = EmptyState(
    icon: Icons.search_off_outlined,
    title: 'No Results Found',
    message: 'Try adjusting your search or filter criteria.',
  );

  static const EmptyState noBusinessProfiles = EmptyState(
    icon: Icons.business_outlined,
    title: 'No Business Profiles',
    message: 'No supplier business profiles available.',
  );

  static const EmptyState noConnection = EmptyState(
    icon: Icons.wifi_off_outlined,
    title: 'No Internet Connection',
    message: 'Please check your connection and try again.',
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
    this.title = 'Something Went Wrong',
    this.message,
    this.actionLabel = 'Try Again',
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
              child: Icon(
                icon,
                size: iconSize,
                color: AppStyle.error,
              ),
            ),
          ),
          const SizedBox(height: AppStyle.space4),
          Text(
            title,
            style: AppStyle.headingSm,
            textAlign: TextAlign.center,
          ),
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
    title: 'Something Went Wrong',
    message: 'An unexpected error occurred. Please try again.',
  );

  static const ErrorState network = ErrorState(
    title: 'Connection Error',
    message: 'Unable to connect to the server. Please check your internet.',
  );

  static const ErrorState unauthorized = ErrorState(
    title: 'Session Expired',
    message: 'Please log in again to continue.',
    actionLabel: 'Log In',
  );

  static const ErrorState notFound = ErrorState(
    title: 'Not Found',
    message: 'The requested resource could not be found.',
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
            child: Center(
              child: LoadingState(message: message),
            ),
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
    return SkeletonLoader(
      width: size,
      height: size,
      isCircular: true,
    );
  }

  static Widget textLine({
    double width = double.infinity,
    double height = 14,
    double borderRadius = AppStyle.radiusSm,
  }) {
    return SkeletonLoader(width: width, height: height, borderRadius: borderRadius);
  }

  static Widget card({
    double width = double.infinity,
    double height = 180,
    double borderRadius = AppStyle.radiusLg,
  }) {
    return SkeletonLoader(width: width, height: height, borderRadius: borderRadius);
  }

  static Widget button({
    double width = 120,
    double height = AppStyle.buttonHeightMd,
    double borderRadius = AppStyle.radiusMd,
  }) {
    return SkeletonLoader(width: width, height: height, borderRadius: borderRadius);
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