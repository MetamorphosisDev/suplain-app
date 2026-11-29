import 'package:flutter/material.dart';

import '../../styles/style.dart';
import '../../utils/token_storage.dart';

import '../../components/app_bar.dart';
import '../../components/navigation_menu.dart';
import '../../components/dashboard_skeleton.dart';
import '../../components/skeleton_loading.dart';
import '../../components/notifications/notification_item.dart';

import '../../api/services/notification_service.dart';

import '../../routes/app_routes.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  String? token;

  // Navigation
  int selectedIndex = 3;

  // Notifications data
  List<dynamic> notifications = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    checkToken();
    loadNotifications();
  }

  // Check token
  Future<void> checkToken() async {
    final savedToken = await TokenStorage.getToken();

    if (!mounted) return;

    if (savedToken == null || savedToken.isEmpty) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.welcome,
        (route) => false,
      );
      return;
    }

    setState(() {
      token = savedToken;
    });
  }

  // Load notifications from API
  Future<void> loadNotifications() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await NotificationService.getMyNotifications();

      if (!mounted) return;

      setState(() {
        notifications = _asList(response);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        notifications = [];
        errorMessage =
            'Failed to load notifications. Please check your connection.';
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // Refresh
  Future<void> _onRefresh() async {
    await loadNotifications();
  }

  // Helper: unwrap the API response into a list.
  List<dynamic> _asList(dynamic response) {
    if (response is List) return response;
    if (response is Map) return (response['data'] ?? []) as List<dynamic>;
    return <dynamic>[];
  }

  // Navigation
  void onNavigationTap(int index) {
    switch (index) {
      case 0:
        // Products
        Navigator.pushReplacementNamed(context, AppRoutes.products);
        break;

      case 2:
        // Home
        Navigator.pushReplacementNamed(context, AppRoutes.home);
        break;

      case 3:
        // Already on Notifications
        break;

      case 1:
      case 4:
      default:
        // Orders / Profile (future phases) — stay on Notifications
        break;
    }

    setState(() => selectedIndex = index);
  }

  // Loading state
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

  // Empty state
  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.notifications_none_outlined,
              size: 56,
              color: AppStyle.textSecondary.withAlpha(120),
            ),
            const SizedBox(height: 16),
            Text(
              'No notifications yet.',
              style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  // Error state
  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 56,
              color: AppStyle.error.withAlpha(120),
            ),
            const SizedBox(height: 16),
            Text(
              errorMessage ?? 'Failed to load notifications.',
              style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: loadNotifications,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppStyle.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (token == null) {
      return const Scaffold(body: DashboardHomeSkeleton());
    }

    return Scaffold(
      backgroundColor: AppStyle.background,

      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(56),
        child: Appbar(),
      ),

      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: AppStyle.primary,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Notifications', style: AppStyle.heading),
              const SizedBox(height: 8),
              Text(
                'Stay updated with your business activity.',
                style: AppStyle.caption,
              ),
              const SizedBox(height: 24),

              if (isLoading)
                _buildLoading()
              else if (errorMessage != null)
                _buildError()
              else if (notifications.isEmpty)
                _buildEmpty()
              else
                ...notifications.map(
                  (notification) => NotificationItem(
                    notification: notification,
                    onTap: () {
                      // Navigate to a relevant destination only when
                      // the notification carries a valid, supported
                      // reference. Orders / Payments are future phases,
                      // so we only support the destinations that exist.
                      final data = notification['data'];
                      if (data is Map && data['id'] != null) {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.productDetail,
                          arguments: data,
                        );
                      }
                    },
                  ),
                ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: NavigationMenu(index: selectedIndex, onTap: onNavigationTap),
      ),
    );
  }
}
