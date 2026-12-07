import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';

class ProfileSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  const ProfileSection({
    super.key,
    required this.title,
    required this.children,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: padding ?? const EdgeInsets.fromLTRB(24, 24, 24, 8),
          child: Text(title, style: AppStyle.title),
        ),
        Container(
          color: AppStyle.surface,
          child: Column(children: children),
        ),
      ],
    );
  }
}

class ProfileSectionDivider extends StatelessWidget {
  const ProfileSectionDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: AppStyle.border,
      indent: 24,
      endIndent: 24,
    );
  }
}
