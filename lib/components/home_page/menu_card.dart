import 'package:flutter/material.dart';

import '../../styles/style.dart';


class MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const MenuCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppStyle.primary, size: 30),
          const SizedBox(height: 16),
          Text(title, style: AppStyle.body),
          const SizedBox(height: 4),
          Text(subtitle, style: AppStyle.caption),
        ],
      ),
    );
  }
}
