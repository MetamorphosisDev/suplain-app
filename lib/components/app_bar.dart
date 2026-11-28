import 'package:flutter/material.dart';

import '../styles/style.dart';
import '../api/services/auth_service.dart';
import '../routes/app_routes.dart';
import '../components/toast_notification.dart';

class Appbar extends StatelessWidget {
  final bool showBack;

  const Appbar({super.key, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: AppBar(
        backgroundColor: AppStyle.background,
        elevation: 0,
        titleSpacing: 24,
        leading: showBack
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        title: showBack
            ? null
            : Image.asset('assets/images/imagelogo-suplain.png', height: 35),
        actions: [
          if (!showBack)
            IconButton(
              onPressed: () async {
                await AuthService.logout();

                if (!context.mounted) return;
                CustomToast.show(
                  context,
                  message: 'Logout successful.',
                  icon: Icons.check_circle,
                  color: Colors.green,
                );
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.welcome,
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout_rounded),
              tooltip: 'Logout',
            ),
          if (!showBack) const SizedBox(width: 12),
        ],
      ),
    );
  }
}
