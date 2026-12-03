import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../styles/style.dart';
import '../../components/skeleton_loading.dart';
import '../../api/services/order_service.dart';
import '../../api/services/role_service.dart';
import '../../api/client/api_client.dart';
import '../../routes/app_routes.dart';
import '../../utils/formatter_number.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  List<dynamic> orders = [];
  bool isLoading = true;
  String? errorMessage;
  String? currentUserRole;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await _loadUserRole();
    await _loadOrders();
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
      await Future.wait([
        APIClient.clearCache(),
      ]);

      final response = await OrderService.getOrders();

      if (!mounted) return;

      List<dynamic> orderList = [];
      if (response is Map && response['success'] == true && response['data'] is List) {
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
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  String _getStatusLabel(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return 'Menunggu Konfirmasi';
      case 'confirmed':
        return 'Dikonfirmasi';
      case 'rejected':
        return 'Ditolak';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status ?? 'Unknown';
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return AppStyle.accent;
      case 'confirmed':
        return AppStyle.secondary;
      case 'rejected':
        return AppStyle.error;
      case 'completed':
        return AppStyle.primary;
      case 'cancelled':
        return AppStyle.textSecondary;
      default:
        return AppStyle.textSecondary;
    }
  }

  String _formatDate(dynamic dateValue) {
    if (dateValue == null) return '-';
    try {
      final date = DateTime.parse(dateValue.toString());
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (_) {
      return dateValue.toString();
    }
  }

  Widget _buildOrderCard(dynamic order) {
    final orderNumber = order['order_number'] ?? order['id'] ?? '-';
    final totalPrice = order['total_price'] ?? order['total'] ?? 0;
    final status = order['status']?.toString() ?? 'pending';
    final orderDate = order['created_at'] ?? order['ordered_at'] ?? order['order_date'];
    final isOwner = RoleService.isOwner(currentUserRole);

    // Backend returns buyer_id/supplier_id UUIDs; may include nested objects
    final supplierName = order['supplier']?['business_name'] ?? order['supplier']?['name'] ?? order['supplier_id']?.toString() ?? '-';
    final ownerName = order['buyer']?['business_name'] ?? order['buyer']?['name'] ?? order['buyer_id']?.toString() ?? '-';
    final displayName = isOwner ? supplierName : ownerName;

    final statusLabel = _getStatusLabel(status);
    final statusColor = _getStatusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: AppStyle.white,
      child: InkWell(
        onTap: () => context.push(AppRoutes.orderDetail, extra: order['id']),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      orderNumber.toString(),
                      style: AppStyle.title.copyWith(fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: statusColor.withAlpha(50)),
                    ),
                    child: Text(
                      statusLabel,
                      style: AppStyle.caption.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    isOwner ? Icons.storefront_outlined : Icons.person_outline,
                    size: 14,
                    color: AppStyle.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      displayName.toString(),
                      style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined, size: 14, color: AppStyle.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                    _formatDate(orderDate),
                    style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.attach_money_outlined, size: 14, color: AppStyle.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                    NumberFormat.rupiahFormat(totalPrice),
                    style: AppStyle.body.copyWith(
                      color: AppStyle.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final isOwner = RoleService.isOwner(currentUserRole);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isOwner ? Icons.shopping_bag_outlined : Icons.inventory_2_outlined,
              size: 64,
              color: AppStyle.textSecondary.withAlpha(120),
            ),
            const SizedBox(height: 16),
            Text(
              isOwner ? 'Belum ada pesanan pembelian' : 'Belum ada pesanan masuk',
              style: AppStyle.title.copyWith(color: AppStyle.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isOwner
                  ? 'Pesan bahan baku dari supplier untuk memulai transaksi.'
                  : 'Pesanan dari owner akan muncul di sini.',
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
    final isOwner = RoleService.isOwner(currentUserRole);
    final appBarTitle = isOwner ? 'Pesanan Saya' : 'Pesanan Masuk';

    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: AppBar(
        title: Text(appBarTitle, style: AppStyle.title),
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
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: AppStyle.error.withAlpha(120)),
              const SizedBox(height: 12),
              Text(
                'Gagal memuat pesanan',
                style: AppStyle.title.copyWith(color: AppStyle.error),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadOrders,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppStyle.primary,
                  foregroundColor: AppStyle.white,
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (orders.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height - 200,
          ),
          child: _buildEmptyState(),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) => _buildOrderCard(orders[index]),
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