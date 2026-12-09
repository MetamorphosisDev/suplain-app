import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';

/// Minimalist 5-item bottom nav with Home centered; replaces CurvedNavigationBar.
class NavigationMenu extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;

  const NavigationMenu({super.key, required this.index, required this.onTap});

  static const List<_NavItemDef> _items = [
    _NavItemDef(
      "Products",
      Icons.inventory_2_outlined,
      Icons.inventory_2_rounded,
    ),
    _NavItemDef(
      "Orders",
      Icons.shopping_bag_outlined,
      Icons.shopping_bag_rounded,
    ),
    _NavItemDef("Home", Icons.home_outlined, Icons.home_rounded),
    _NavItemDef(
      "Info",
      Icons.notifications_none_outlined,
      Icons.notifications_none_rounded,
    ),
    _NavItemDef("Account", Icons.person_outline_rounded, Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final safeIndex = index.clamp(0, _items.length - 1).toInt();

    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: AppStyle.surface,
          border: Border(top: BorderSide(color: AppStyle.divider)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppStyle.space1),
          child: Row(
            children: [
              for (int i = 0; i < _items.length; i++) ...[
                Expanded(child: _buildItem(_items[i], i == safeIndex, i)),
                if (i < _items.length - 1) const SizedBox(width: 4),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(_NavItemDef item, bool isSelected, int itemIndex) {
    final isHome = itemIndex == 2;
    final icon = isSelected ? item.filled : item.outline;
    final size = isHome ? AppStyle.iconLg : AppStyle.iconMd;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(itemIndex),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: AppStyle.durationFast,
            curve: AppStyle.curveStandard,
            width: 40,
            height: 28,
            margin: const EdgeInsets.only(bottom: AppStyle.space1),
            decoration: BoxDecoration(
              color: isSelected ? AppStyle.mint : Colors.transparent,
              borderRadius: BorderRadius.circular(AppStyle.radiusFull),
            ),
            child: Center(
              child: AnimatedScale(
                scale: isSelected ? 1.0 : 0.92,
                duration: AppStyle.durationFast,
                curve: AppStyle.curveStandard,
                child: Icon(
                  icon,
                  size: size,
                  color: isSelected ? AppStyle.primary : AppStyle.textTertiary,
                ),
              ),
            ),
          ),
          Text(
            item.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? AppStyle.primary : AppStyle.textTertiary,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _NavItemDef {
  final String label;
  final IconData outline;
  final IconData filled;

  const _NavItemDef(this.label, this.outline, this.filled);
}
