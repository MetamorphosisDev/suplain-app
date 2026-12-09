import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';

class ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  final String role;
  final String? businessName;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.email,
    required this.role,
    this.businessName,
  });

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppStyle.surface,
        border: Border(bottom: BorderSide(color: AppStyle.border, width: 1)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: AppStyle.mint,
            child: Text(
              _getInitials(name),
              style: AppStyle.heading.copyWith(
                fontSize: 28,
                color: AppStyle.primary,
                height: 1,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(name, style: AppStyle.heading, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            email,
            style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _RoleBadge(role: role),
              if (businessName != null && businessName!.isNotEmpty)
                _BusinessBadge(businessName: businessName!),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final String role;

  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    final isOwner = role.toLowerCase() == 'owner';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isOwner ? AppStyle.mint : AppStyle.accent.withAlpha(50),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isOwner ? "Owner" : "Supplier",
        style: AppStyle.caption.copyWith(
          fontWeight: FontWeight.w600,
          color: isOwner ? AppStyle.primary : AppStyle.accent,
        ),
      ),
    );
  }
}

class _BusinessBadge extends StatelessWidget {
  final String businessName;

  const _BusinessBadge({required this.businessName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppStyle.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppStyle.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.business_outlined,
            size: 14,
            color: AppStyle.textSecondary,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              businessName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
