import 'package:flutter/material.dart';

import '../../styles/style.dart';

/// A single notification row.
///
/// Shows an icon (by type), title, message, a relative/absolute time,
/// and a read / unread indicator.
class NotificationItem extends StatelessWidget {
  final dynamic notification;
  final VoidCallback onTap;

  const NotificationItem({
    super.key,
    required this.notification,
    required this.onTap,
  });

  // Icon based on the notification type.
  IconData _getIcon(dynamic type) {
    switch (type) {
      case 'order':
        return Icons.shopping_bag_outlined;
      case 'stock':
      case 'product':
        return Icons.inventory_2_outlined;
      case 'payment':
        return Icons.payment_outlined;
      case 'system':
        return Icons.info_outline;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  // Color for the icon container by type.
  Color _getColor(dynamic type) {
    switch (type) {
      case 'order':
        return AppStyle.accent;
      case 'stock':
      case 'product':
        return AppStyle.primary;
      case 'payment':
        return AppStyle.secondary;
      default:
        return AppStyle.textSecondary;
    }
  }

  // Format the created_at timestamp into a friendly string.
  String _getTimestamp(dynamic value) {
    if (value == null) return '';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

    return '${date.day} ${_monthName(date.month)} ${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[(month - 1).clamp(0, 11)];
  }

  @override
  Widget build(BuildContext context) {
    final title = notification['title'] ?? 'Notification';
    final message = notification['message'] ?? '';
    final type = notification['type'];
    final isRead = notification['is_read'] ?? false;
    final timestamp = _getTimestamp(notification['created_at']);

    final iconColor = _getColor(type);
    final icon = _getIcon(type);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isRead ? AppStyle.border : AppStyle.mint),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconColor.withAlpha(24),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),

            const SizedBox(width: 12),

            // Title + message + time
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title.toString(),
                          style: AppStyle.body.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isRead
                                ? AppStyle.textSecondary
                                : AppStyle.textPrimary,
                          ),
                        ),
                      ),

                      if (!isRead)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppStyle.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),

                  if (message.toString().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      message.toString(),
                      style: AppStyle.caption.copyWith(
                        color: isRead
                            ? AppStyle.textSecondary
                            : AppStyle.textPrimary,
                      ),
                    ),
                  ],

                  if (timestamp.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      timestamp,
                      style: AppStyle.caption.copyWith(
                        fontSize: 11,
                        color: AppStyle.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
