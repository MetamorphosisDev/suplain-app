import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';

import 'package:suplain_application/shared/notifications/notification_item.dart';

import 'package:suplain_application/core/widgets/status/state_views.dart';

import 'package:suplain_application/api/services/notification_service.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

import 'package:suplain_application/core/routing/app_routes.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<dynamic> notifications = [];
  bool isLoading = true;
  String? errorMessage;

  // Local read tracking (since no mark-as-read endpoint)
  Set<String> _readIds = {};

  @override
  void initState() {
    super.initState();
    _loadReadIds();
    loadNotifications();
  }

  Future<void> _loadReadIds() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('notification_read_ids') ?? [];
    if (mounted) setState(() => _readIds = ids.toSet());
  }

  Future<void> _markAsRead(String id) async {
    if (_readIds.contains(id)) return;
    setState(() => _readIds.add(id));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('notification_read_ids', _readIds.toList());
  }

  Future<void> loadNotifications() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await NotificationService.getMyNotifications();

      if (!mounted) return;

      final list = parseListResponse(response);
      for (final n in list) {
        final id = n['id']?.toString();
        if (id != null && _readIds.contains(id)) {
          n['is_read'] = true;
        }
      }

      setState(() => notifications = list);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        notifications = [];
        errorMessage = 'Failed to load notifications. Check your connection.';
      });
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _onRefresh() async {
    await loadNotifications();
  }

  void _handleTap(dynamic notification) {
    final id = notification['id']?.toString();
    if (id != null) _markAsRead(id);

    final data = notification['data'];
    if (data is Map) {
      final orderId = data['order_id']?.toString();
      final productId = data['product_id']?.toString();
      final productCode = data['product_code']?.toString();

      if (orderId != null && orderId.isNotEmpty) {
        context.push(AppRoutes.orderDetail, extra: orderId);
      } else if (productId != null && productId.isNotEmpty) {
        context.push(AppRoutes.productDetail, extra: {'id': productId});
      } else if (productCode != null && productCode.isNotEmpty) {
        context.push(AppRoutes.productDetail, extra: {'code': productCode});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: AppStyle.primary,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Notifications", style: AppStyle.heading),
            const SizedBox(height: 8),
            Text(
              'Stay updated with your business activity.',
              style: AppStyle.caption,
            ),
            const SizedBox(height: 24),

            if (isLoading)
              _buildLoading()
            else if (errorMessage != null)
              ErrorState(message: errorMessage!, onAction: loadNotifications)
            else if (notifications.isEmpty)
              EmptyState(
                icon: Icons.notifications_none_outlined,
                title: 'No notifications yet',
                message:
                    'Notifications will appear here when there is new activity.',
                actionLabel: "Reload",
                onAction: loadNotifications,
              )
            else
              ...notifications.map(
                (notification) => NotificationItem(
                  notification: notification,
                  onTap: () => _handleTap(notification),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      itemBuilder: (context, index) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              SkeletonLoading(height: 44, width: 44, borderRadius: 22),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLoading(height: 14, width: 160),
                    SizedBox(height: 8),
                    SkeletonLoading(height: 12, width: double.infinity),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
