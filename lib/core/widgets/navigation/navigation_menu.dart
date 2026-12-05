import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

import '../../theme/app_style.dart';
import '../../../api/services/role_service.dart';

class NavigationMenu extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final String? userRole;

  const NavigationMenu({
    super.key,
    required this.index,
    required this.onTap,
    this.userRole,
  });

  bool get isSupplier => RoleService.isSupplier(userRole);

  List<IconData> get _icons {
    if (isSupplier) {
      return [
        Icons.inventory_2_outlined,      // Products
        Icons.shopping_bag_outlined,     // Orders
        Icons.home_rounded,              // Home
        Icons.analytics_outlined,        // Inventory
        Icons.notifications_none_rounded, // Notifications
        Icons.person_outline_rounded,    // Profile
      ];
    }
    return [
      Icons.inventory_2_outlined,      // Products
      Icons.shopping_bag_outlined,     // Orders
      Icons.home_rounded,              // Home
      Icons.notifications_none_rounded, // Notifications
      Icons.person_outline_rounded,    // Profile
    ];
  }

  

  @override
  Widget build(BuildContext context) {
    final icons = _icons;
    final homeIndex = isSupplier ? 2 : 2;

    return CurvedNavigationBar(
      index: index,
      height: 65,
      color: AppStyle.primary,
      backgroundColor: Colors.transparent,
      buttonBackgroundColor: AppStyle.secondary,
      animationCurve: Curves.easeInOut,
      animationDuration: const Duration(milliseconds: 350),
      items: icons.asMap().entries.map((entry) {
        final isHome = entry.key == homeIndex;

        return Icon(
          entry.value,
          size: isHome ? 30 : 24,
          color: isHome ? AppStyle.white : AppStyle.mint,
        );
      }).toList(),
      onTap: onTap,
    );
  }
}
