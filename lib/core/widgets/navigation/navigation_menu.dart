import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

import '../../theme/app_style.dart';

class NavigationMenu extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;

  const NavigationMenu({super.key, required this.index, required this.onTap});

  static const List<IconData> icons = [
    Icons.inventory_2_outlined,
    Icons.shopping_bag_outlined,
    Icons.home_rounded,
    Icons.notifications_none_rounded,
    Icons.person_outline_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final safeIndex = index.clamp(0, icons.length - 1).toInt();

    return CurvedNavigationBar(
      index: safeIndex,
      height: 65,
      color: AppStyle.primary,
      backgroundColor: Colors.transparent,
      buttonBackgroundColor: AppStyle.secondary,
      animationCurve: Curves.easeInOut,
      animationDuration: const Duration(milliseconds: 350),
      items: icons.asMap().entries.map((entry) {
        final isHome = entry.key == 2;

        return Icon(
          entry.value,
          size: isHome ? 30 : 24,
          color: isHome ? Colors.white : AppStyle.mint,
        );
      }).toList(),
      onTap: onTap,
    );
  }
}
