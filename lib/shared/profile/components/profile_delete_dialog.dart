import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'profile_action_button.dart';

class ProfileDeleteDialog extends StatelessWidget {
  final String userName;
  final String userEmail;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final bool isLoading;

  const ProfileDeleteDialog({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.onConfirm,
    required this.onCancel,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppStyle.error.withAlpha(50),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.warning_amber_rounded,
              color: AppStyle.error,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Delete Account',
              style: AppStyle.title.copyWith(color: AppStyle.error),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Are you sure you want to permanently delete your account?',
            style: AppStyle.body,
          ),
          const SizedBox(height: 12),
          Text(
            'This action will delete:',
            style: AppStyle.body.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          ..._buildConsequenceList(),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppStyle.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppStyle.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Account to be deleted:',
                  style: AppStyle.caption.copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(userName, style: AppStyle.body),
                Text(userEmail, style: AppStyle.caption),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'This action cannot be undone.',
            style: AppStyle.caption.copyWith(
              color: AppStyle.error,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      actions: [
        ProfileActionButton(
          label: 'Cancel',
          onPressed: isLoading ? null : onCancel,
          isPrimary: false,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton(
            onPressed: isLoading ? null : onConfirm,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppStyle.error,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    'Delete Permanently',
                    style: AppStyle.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ],
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    );
  }

  List<Widget> _buildConsequenceList() {
    final items = [
      'Your user account and profile',
      'All associated business profiles (for suppliers)',
      'Business information and products',
      'Order history',
      'Notifications',
    ];

    return items
        .map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• ',
                  style: AppStyle.body.copyWith(color: AppStyle.error),
                ),
                Expanded(child: Text(item, style: AppStyle.caption)),
              ],
            ),
          ),
        )
        .toList();
  }
}
