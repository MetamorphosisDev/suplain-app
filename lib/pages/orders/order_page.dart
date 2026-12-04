import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../styles/style.dart';
import '../../components/skeleton_loading.dart';
import '../../api/services/order_service.dart';
import '../../api/services/business_service.dart';
import '../../api/services/role_service.dart';
import '../../api/client/api_client.dart';
import '../../utils/formatter_number.dart';
import '../../utils/api_helpers.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  List<dynamic> orders = [];
  List<dynamic> businessProfiles = [];
  bool isLoading = true;
  String? errorMessage;
  String? currentUserRole;
  String? selectedStatusFilter;

  static const List<String> _statusFilters = [
    'all',
    'pending',
    'confirmed',
    'rejected',
    'completed',
    'cancelled',
  ];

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

  // Loads the business profiles so the supplier name on each order card can be
  // resolved from the order's supplier_id (a users.id, not the profile id).
  // Reuses the shared Dio cache, so this is typically a no-op when the home
  // screen already fetched the profiles.
  Future<void> _loadBusinessProfiles() async {
    try {
      final response = await ApiBusiness.getAllBusinessProfiles();
      if (!mounted) return;
      businessProfiles = parseListResponse(response);
      if (mounted) setState(() {});
    } catch (_) {
      // Missing business profiles only affects the display name; the order
      // list itself is unaffected, so ignore the failure.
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

  String _getStatusLabel(String? status) => getOrderStatusLabel(status);

  Color _getStatusColor(String? status) {
    final colorValue = getOrderStatusColorValue(status);
    return Color(colorValue);
  }

  String _formatDate(dynamic dateValue) => formatDateIndonesian(dateValue);

  List<dynamic> _filteredOrders() {
    if (selectedStatusFilter == null || selectedStatusFilter == 'all') {
      return orders;
    }
    return orders.where((o) => o['status']?.toString() == selectedStatusFilter).toList();
  }

  // Returns the business_name of the profile whose user_id matches [userId].
  // Falls back to 'Supplier' when no matching profile exists.
  String _resolveBusinessName(String? userId) {
    if (userId == null || userId.isEmpty) return 'Supplier';

    for (final profile in businessProfiles) {
      if (profile is Map &&
          profile['user_id']?.toString() == userId &&
          profile['business_name']?.toString().isNotEmpty == true) {
        return profile['business_name'].toString();
      }
    }

    return 'Supplier';
  }

  // For supplier-facing orders the backend does not send owner info, so show a
  // generic label instead of a raw buyer_id.
  String _ownerDisplayName(dynamic order) {
    final buyer = order['buyer'];
    if (buyer is Map && buyer['business_name']?.toString().isNotEmpty == true) {
      return buyer['business_name'].toString();
    }
    if (buyer is Map && buyer['name']?.toString().isNotEmpty == true) {
      return buyer['name'].toString();
    }
    return 'Owner';
  }

  Widget _buildOrderCard(dynamic order) {
    final orderNumber = order['order_number'] ?? order['id'] ?? '-';
    final totalPrice = order['total_price'] ?? order['total'] ?? 0;
    final status = order['status']?.toString() ?? 'pending';
    final orderDate = order['created_at'] ?? order['ordered_at'] ?? order['order_date'];
    final isOwner = RoleService.isOwner(currentUserRole);

    // orders.supplier_id / buyer_id reference users.id, not the business
    // profile id. Resolve the display name by matching the profile's user_id
    // to the order's supplier_id.
    final supplierId = order['supplier_id']?.toString();
    final supplierName = isOwner ? _resolveBusinessName(supplierId) : '-';

    final displayName = isOwner ? supplierName : _ownerDisplayName(order);

    final statusLabel = _getStatusLabel(status);
    final statusColor = _getStatusColor(status);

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
              if (_itemCountLabel(order) != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.list_alt_outlined, size: 14, color: AppStyle.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      _itemCountLabel(order)!,
                      style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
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

  // Returns an "N item" label when the order carries its items, otherwise null.
  String? _itemCountLabel(dynamic order) {
    final items = order['order_items'];
    if (items is List && items.isNotEmpty) {
      return '${items.length} item';
    }
    return null;
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _statusFilters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final status = _statusFilters[index];
          final isSelected = selectedStatusFilter == status;
          String label;
          switch (status) {
            case 'all':
              label = 'Semua';
              break;
            case 'pending':
              label = 'Menunggu';
              break;
            case 'confirmed':
              label = 'Dikonfirmasi';
              break;
            case 'rejected':
              label = 'Ditolak';
              break;
            case 'completed':
              label = 'Selesai';
              break;
            case 'cancelled':
              label = 'Dibatalkan';
              break;
            default:
              label = status;
          }

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedStatusFilter = isSelected ? null : status;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppStyle.primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppStyle.primary : AppStyle.border,
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : Colors.black87,
                ),
              ),
            ),
          );
        },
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
    final filteredOrders = _filteredOrders();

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

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          _buildFilterChips(),
          const SizedBox(height: 12),
          if (filteredOrders.isEmpty)
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height - 280,
              ),
              child: _buildEmptyState(),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: filteredOrders.length,
              itemBuilder: (context, index) => _buildOrderCard(filteredOrders[index]),
            ),
        ],
      ),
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