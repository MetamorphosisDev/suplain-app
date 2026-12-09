import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/widgets/status/state_views.dart';
import 'package:suplain_application/core/widgets/status/status_badge.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

import 'package:suplain_application/api/services/order_service.dart';
import 'package:suplain_application/api/services/business_service.dart';
import 'package:suplain_application/api/services/role_service.dart';
import 'package:suplain_application/api/client/api_client.dart';

class OwnerOrderPage extends StatefulWidget {
  const OwnerOrderPage({super.key});

  @override
  State<OwnerOrderPage> createState() => _OwnerOrderPageState();
}

class _OwnerOrderPageState extends State<OwnerOrderPage> {
  List<dynamic> orders = [];
  List<dynamic> businessProfiles = [];

  bool isLoading = true;
  String? errorMessage;
  String? currentUserRole;

  String selectedStatusFilter = 'all';

  static const List<String> _statusFilters = [
    'all',
    'pending',
    'confirmed',
    'rejected',
    'completed',
    'cancelled',
  ];

  static const Map<String, String> _statusLabels = {
    'all': 'Semua',
    'pending': 'Menunggu',
    'confirmed': 'Dikonfirmasi',
    'rejected': 'Ditolak',
    'completed': 'Selesai',
    'cancelled': 'Dibatalkan',
  };

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await _loadUserRole();
    await _loadOrders();
    await _loadBusinessProfiles();
  }

  Future<void> _loadBusinessProfiles() async {
    try {
      final response = await ApiBusiness.getAllBusinessProfiles();

      if (!mounted) return;

      businessProfiles = parseListResponse(response);
      setState(() {});
    } catch (_) {
      // Missing business profiles only affects the display name.
    }
  }

  Future<void> _loadUserRole() async {
    final role = await RoleService.getCurrentUserRole();

    if (mounted) {
      setState(() => currentUserRole = role);
    }
  }

  Future<void> _loadOrders() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await APIClient.clearCache();

      final response = await OrderService.getOrders();

      if (!mounted) return;

      List<dynamic> orderList = [];

      if (response is Map &&
          response['success'] == true &&
          response['data'] is List) {
        orderList = response['data'];
      } else if (response is List) {
        orderList = response;
      } else if (response is Map && response['data'] is List) {
        orderList = response['data'];
      }

      setState(() {
        orders = orderList;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = friendlyErrorMessage(e);
        isLoading = false;
      });
    }
  }

  String _getStatusLabel(String? status) {
    return getOrderStatusLabel(status);
  }

  String _formatDate(dynamic dateValue) {
    return formatDateIndonesian(dateValue);
  }

  List<dynamic> _filteredOrders() {
    if (selectedStatusFilter == 'all') {
      return orders;
    }

    return orders
        .where((order) => order['status']?.toString() == selectedStatusFilter)
        .toList();
  }

  String _resolveBusinessName(String? userId) {
    if (userId == null || userId.isEmpty) {
      return 'Supplier';
    }

    for (final profile in businessProfiles) {
      if (profile is Map &&
          profile['user_id']?.toString() == userId &&
          isPresent(profile['business_name'])) {
        return profile['business_name'].toString();
      }
    }

    return 'Supplier';
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _statusFilters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final status = _statusFilters[index];
          final isSelected = selectedStatusFilter == status;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedStatusFilter = status;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppStyle.primary : AppStyle.surface,
                borderRadius: BorderRadius.circular(AppStyle.radiusMd),
                border: Border.all(
                  color: isSelected ? AppStyle.primary : AppStyle.border,
                ),
              ),
              child: Text(
                _statusLabels[status] ?? status,
                style: AppStyle.bodySm.copyWith(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppStyle.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(dynamic order) {
    final orderNumber = order['order_number'] ?? order['id'] ?? '-';

    final totalPrice = order['total_price'] ?? order['total'] ?? 0;

    final status = order['status']?.toString() ?? 'pending';

    final orderDate =
        order['created_at'] ?? order['ordered_at'] ?? order['order_date'];

    final supplierId = order['supplier_id']?.toString();
    final supplierName = _resolveBusinessName(supplierId);

    final statusLabel = _getStatusLabel(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: AppStyle.white,
      child: InkWell(
        onTap: () => context.push('/orders/${order['id']}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      orderNumber.toString(),
                      style: AppStyle.title.copyWith(fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: status, label: statusLabel),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.storefront_outlined,
                    size: 14,
                    color: AppStyle.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      supplierName,
                      style: AppStyle.body.copyWith(
                        color: AppStyle.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: AppStyle.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _formatDate(orderDate),
                      style: AppStyle.body.copyWith(
                        color: AppStyle.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    Icons.attach_money_outlined,
                    size: 14,
                    color: AppStyle.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      NumberFormat.rupiahFormat(totalPrice),
                      style: AppStyle.body.copyWith(
                        color: AppStyle.primary,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (_itemCountLabel(order) != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.list_alt_outlined,
                      size: 14,
                      color: AppStyle.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _itemCountLabel(order)!,
                      style: AppStyle.body.copyWith(
                        color: AppStyle.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String? _itemCountLabel(dynamic order) {
    final items = order['order_items'];

    if (items is List && items.isNotEmpty) {
      return '${items.length} item';
    }

    return null;
  }

  Widget _buildEmptyState() {
    final isFiltered = selectedStatusFilter != 'all';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 64,
              color: AppStyle.textSecondary.withAlpha(120),
            ),
            const SizedBox(height: 16),
            Text(
              isFiltered ? 'Tidak Ada Pesanan' : 'Belum ada pesanan pembelian',
              style: AppStyle.title.copyWith(color: AppStyle.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isFiltered
                  ? 'Tidak ada pesanan dengan status ${_statusLabels[selectedStatusFilter]}.'
                  : 'Pesan bahan baku dari supplier untuk memulai transaksi.',
              style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: AppBar(
        title: Text('Pesanan Saya', style: AppStyle.title),
        backgroundColor: AppStyle.background,
        elevation: 0,
        foregroundColor: AppStyle.textPrimary,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        color: AppStyle.primary,
        onRefresh: _loadOrders,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 6,
        itemBuilder: (context, index) => const _OrderCardSkeleton(),
      );
    }

    if (errorMessage != null) {
      return ErrorState(message: errorMessage!, onAction: _loadOrders);
    }

    final filteredOrders = _filteredOrders();

    return Column(
      children: [
        const SizedBox(height: 12),
        _buildFilterChips(),
        const SizedBox(height: 12),
        Expanded(
          child: filteredOrders.isEmpty
              ? SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.of(context).size.height - 280,
                    ),
                    child: _buildEmptyState(),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) {
                    return _buildOrderCard(filteredOrders[index]);
                  },
                ),
        ),
      ],
    );
  }
}

class _OrderCardSkeleton extends StatelessWidget {
  const _OrderCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppStyle.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SkeletonLoading(height: 20, width: 120),
                SkeletonLoading(height: 24, width: 100, borderRadius: 8),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const SkeletonLoading(height: 14, width: 14, borderRadius: 7),
                const SizedBox(width: 6),
                const SkeletonLoading(height: 16, width: 150),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const SkeletonLoading(height: 14, width: 14, borderRadius: 7),
                const SizedBox(width: 6),
                const SkeletonLoading(height: 16, width: 80),
                const SizedBox(width: 16),
                const SkeletonLoading(height: 14, width: 14, borderRadius: 7),
                const SizedBox(width: 6),
                const SkeletonLoading(height: 16, width: 100),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
