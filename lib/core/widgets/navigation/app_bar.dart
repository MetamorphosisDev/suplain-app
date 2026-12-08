import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_style.dart';
import '../../../api/client/api_cache.dart';
import '../../../api/services/auth_service.dart';
import '../../routing/app_routes.dart';
import '../feedback/toast_notification.dart';

class Appbar extends StatelessWidget implements PreferredSizeWidget {
  final bool showBack;
  final bool logout;
  final bool showLogo;
  final String? title;
  final String? fallbackLocation;
  final VoidCallback? onBack;

  const Appbar({
    super.key,
    this.showBack = false,
    this.logout = false,
    this.showLogo = true,
    this.title,
    this.fallbackLocation,
    this.onBack,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 56,
      backgroundColor: AppStyle.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleSpacing: 24,
      leading: showBack
          ? IconButton(
              onPressed:
                  onBack ??
                  () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(fallbackLocation ?? AppRoutes.home);
                    }
                  },
              icon: const Icon(Icons.arrow_back),
            )
          : null,
      title: title != null
          ? Text(title!, style: AppStyle.title)
          : (showBack || !showLogo
                ? null
                : Image.asset(
                    'assets/images/imagelogo-suplain.png',
                    height: 35,
                    fit: BoxFit.contain,
                  )),
      actions: [
        if (logout)
          IconButton(
            onPressed: () async {
              await APICache.clear();
              await AuthService.logout();

              if (!context.mounted) return;

              CustomToast.show(
                context,
                message: 'Logout successful.',
                icon: Icons.check_circle,
                color: AppStyle.success,
              );

              context.go(AppRoutes.welcome);
            },
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
          ),
        if (logout) const SizedBox(width: 12),
      ],
    );
  }
}
