import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/api/services/product_service.dart';
import 'package:suplain_application/api/services/order_service.dart';
import 'package:suplain_application/api/services/business_service.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/widgets/status/state_views.dart';

class SupplierHomeDashboard extends StatefulWidget {
  final VoidCallback? onViewAllProducts;
  final void Function(dynamic product)? onProductTap;
  final VoidCallback? onViewAllOrders;
  final VoidCallback? onNavigateToProducts;
  final VoidCallback? onNavigateToOrders;
  final VoidCallback? onNavigateToInventory;

  const SupplierHomeDashboard({
    super.key,
    this.onViewAllProducts,
    this.onProductTap,
    this.onViewAllOrders,
    this.onNavigateToProducts,
    this.onNavigateToOrders,
    this.onNavigateToInventory,
  });

  @override
  State<SupplierHomeDashboard> createState() => _SupplierHomeDashboardState();
}

class _SupplierHomeDashboardState extends State<SupplierHomeDashboard> {
  List<dynamic> myProducts = [];
  List<dynamic> orders = [];

  bool isLoading = true;
  String? errorMessage;
  String? businessName;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      await Future.wait([
        _loadBusinessInfo(),
        _loadMyProducts(),
        _loadOrders(),
      ]);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _loadBusinessInfo() async {
    try {
      final response = await ApiBusiness.getBusinessProfileInHome();

      if (!mounted) return;

      if (response is Map &&
          response['success'] == true &&
          response['data'] is List &&
          response['data'].isNotEmpty) {
        final data = response['data'][0];

        setState(() {
          businessName = data['business_name']?.toString();
        });
      }
    } catch (_) {
      // Business profile may not exist yet.
    }
  }

  Future<void> _loadMyProducts() async {
    try {
      final response = await ProductService.getMyProducts();

      if (!mounted) return;

      myProducts = parseListResponse(response);
    } catch (_) {
      myProducts = [];
    }
  }

  Future<void> _loadOrders() async {
    try {
      final response = await OrderService.getOrders();

      if (!mounted) return;

      if (response is Map &&
          response['success'] == true &&
          response['data'] is List) {
        orders = List<dynamic>.from(response['data']);
      } else if (response is List) {
        orders = List<dynamic>.from(response);
      } else {
        orders = [];
      }

      orders.sort((a, b) {
        final dateA = _parseOrderDate(a);
        final dateB = _parseOrderDate(b);

        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;

        return dateB.compareTo(dateA);
      });
    } catch (_) {
      orders = [];
    }
  }

  DateTime? _parseOrderDate(dynamic order) {
    if (order is! Map) return null;

    final value =
        order['created_at'] ?? order['ordered_at'] ?? order['order_date'];

    if (value == null) return null;

    return DateTime.tryParse(value.toString());
  }

  int _getPendingOrdersCount() {
    return orders
        .where(
          (order) => order['status']?.toString().toLowerCase() == 'pending',
        )
        .length;
  }

  int _getActiveProductsCount() {
    return myProducts
        .where((product) => (product['is_available'] ?? false) == true)
        .length;
  }

  int _getLowStockProductsCount() {
    return myProducts.where((product) {
      final stock = parseNum(product['stock']);
      final moq = parseNum(product['minimum_order_quantity']);
      final effectiveMoq = moq > 0 ? moq : 5;

      return stock > 0 && stock <= effectiveMoq * 2;
    }).length;
  }

  // ============================================================
  // GREETING SECTION
  // ============================================================

  Widget _buildGreetingSection() {
    final hour = DateTime.now().hour;

    String greeting;

    if (hour < 12) {
      greeting = 'Selamat Pagi';
    } else if (hour < 17) {
      greeting = 'Selamat Siang';
    } else {
      greeting = 'Selamat Malam';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppStyle.primary, AppStyle.primaryHover],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppStyle.primary.withValues(alpha: 0.15),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: AppStyle.body.copyWith(
              color: AppStyle.white.withValues(alpha: 0.78),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            businessName ?? 'Bisnis Saya',
            style: AppStyle.heading.copyWith(
              color: AppStyle.white,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 22),
          Container(height: 1, color: AppStyle.white.withValues(alpha: 0.15)),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 360;
              final spacing = 10.0;
              final itemWidth = isCompact
                  ? (constraints.maxWidth - spacing) / 2
                  : (constraints.maxWidth - spacing * 2) / 3;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: _buildStatChip(
                      Icons.inventory_2_outlined,
                      _getActiveProductsCount().toString(),
                      'Produk Aktif',
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _buildStatChip(
                      Icons.shopping_bag_outlined,
                      _getPendingOrdersCount().toString(),
                      'Pesanan Masuk',
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _buildStatChip(
                      Icons.warning_amber_rounded,
                      _getLowStockProductsCount().toString(),
                      'Stok Menipis',
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String value, String label) {
    return Container(
      constraints: const BoxConstraints(minHeight: 94),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 12),
      decoration: BoxDecoration(
        color: AppStyle.white.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppStyle.white.withValues(alpha: 0.13)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppStyle.white.withValues(alpha: 0.9), size: 19),
          const SizedBox(height: 7),
          Text(
            value,
            style: AppStyle.title.copyWith(
              color: AppStyle.white,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: AppStyle.caption.copyWith(
              color: AppStyle.white.withValues(alpha: 0.78),
              fontSize: 10,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // QUICK ACTIONS
  // ============================================================

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: AppStyle.title),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;

            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: isWide ? 4 : 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: isWide ? 1.35 : 1.45,
              children: [
                _buildActionCard(
                  Icons.add_box_rounded,
                  'Add Product',
                  AppStyle.primary,
                  () => widget.onNavigateToProducts?.call(),
                ),
                _buildActionCard(
                  Icons.inventory_2_outlined,
                  'Manage Products',
                  AppStyle.secondary,
                  () => widget.onNavigateToProducts?.call(),
                ),
                _buildActionCard(
                  Icons.shopping_bag_outlined,
                  'Pesanan Masuk',
                  AppStyle.accent,
                  () => widget.onNavigateToOrders?.call(),
                ),
                _buildActionCard(
                  Icons.analytics_outlined,
                  'Stock & Inventory',
                  AppStyle.secondary,
                  () => widget.onNavigateToInventory?.call(),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionCard(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppStyle.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  label,
                  style: AppStyle.body.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: AppStyle.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppStyle.textSecondary.withValues(alpha: 0.65),
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // RECENT INCOMING ORDERS
  // ============================================================

  Widget _buildIncomingOrdersSection() {
    final displayOrders = orders.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recent Incoming Orders', style: AppStyle.title),
                  const SizedBox(height: 4),
                  Text(
                    'Keep track of your latest orders',
                    style: AppStyle.caption.copyWith(
                      color: AppStyle.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: widget.onViewAllOrders ?? widget.onNavigateToOrders,
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (displayOrders.isEmpty)
          _buildEmptyOrders()
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayOrders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              return _buildOrderCard(displayOrders[index]);
            },
          ),
      ],
    );
  }

  Widget _buildEmptyOrders() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppStyle.border),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppStyle.mint,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              size: 29,
              color: AppStyle.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No Incoming Orders Yet',
            style: AppStyle.title.copyWith(fontSize: 15),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 7),
          Text(
            'Orders from business owners will appear here.',
            style: AppStyle.caption.copyWith(
              color: AppStyle.textSecondary,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(dynamic order) {
    final orderId = order['id'];
    final orderNumber = order['order_number'] ?? orderId ?? '-';
    final status = order['status']?.toString().toLowerCase() ?? 'pending';

    final orderDate = _parseOrderDate(order);
    final orderItems = order['order_items'];
    final itemCount = orderItems is List ? orderItems.length : 0;

    final totalPrice = order['total_price'] ?? order['total'] ?? 0;

    final formattedDate = orderDate == null
        ? '-'
        : '${orderDate.day.toString().padLeft(2, '0')}/'
              '${orderDate.month.toString().padLeft(2, '0')}/'
              '${orderDate.year}';

    final statusData = _getStatusStyle(status);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: orderId == null ? null : () => context.push('/orders/$orderId'),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppStyle.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildOrderCardHeader(orderNumber.toString(), statusData),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBuyerInformation(order),
                    const SizedBox(height: 17),
                    Container(height: 1, color: AppStyle.border),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: _buildOrderMeta(
                            Icons.calendar_today_outlined,
                            'ORDER DATE',
                            formattedDate,
                          ),
                        ),
                        Expanded(
                          child: _buildOrderMeta(
                            Icons.shopping_bag_outlined,
                            'TOTAL ITEMS',
                            '$itemCount item${itemCount == 1 ? '' : 's'}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 17),
                    _buildOrderTotal(totalPrice),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCardHeader(
    String orderNumber,
    Map<String, dynamic> statusData,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: AppStyle.background.withValues(alpha: 0.75),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Row(
        children: [
          Icon(Icons.receipt_long_outlined, size: 18, color: AppStyle.primary),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ORDER NUMBER',
                  style: AppStyle.caption.copyWith(
                    color: AppStyle.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  orderNumber,
                  style: AppStyle.body.copyWith(
                    color: AppStyle.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: statusData['background'] as Color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: statusData['color'] as Color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  statusData['label'] as String,
                  style: AppStyle.caption.copyWith(
                    color: statusData['color'] as Color,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuyerInformation(dynamic order) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppStyle.mint,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            Icons.storefront_rounded,
            color: AppStyle.primary,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ORDERED BY',
                style: AppStyle.caption.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                  color: AppStyle.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _resolveBuyerName(order),
                style: AppStyle.body.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppStyle.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrderMeta(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppStyle.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppStyle.caption.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: AppStyle.textSecondary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: AppStyle.body.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppStyle.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrderTotal(dynamic totalPrice) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TOTAL ORDER',
                style: AppStyle.caption.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.7,
                  color: AppStyle.textSecondary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                NumberFormat.rupiahFormat(totalPrice),
                style: AppStyle.title.copyWith(
                  color: AppStyle.primary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: AppStyle.mint,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'View Details',
                style: AppStyle.caption.copyWith(
                  color: AppStyle.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
              const SizedBox(width: 5),
              Icon(
                Icons.arrow_forward_rounded,
                size: 14,
                color: AppStyle.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Map<String, dynamic> _getStatusStyle(String status) {
    switch (status) {
      case 'confirmed':
        return {
          'label': 'Confirmed',
          'color': Colors.blue.shade700,
          'background': Colors.blue.shade50,
        };

      case 'rejected':
        return {
          'label': 'Rejected',
          'color': Colors.red.shade700,
          'background': Colors.red.shade50,
        };

      case 'completed':
        return {
          'label': 'Completed',
          'color': Colors.green.shade700,
          'background': Colors.green.shade50,
        };

      case 'cancelled':
        return {
          'label': 'Cancelled',
          'color': Colors.grey.shade700,
          'background': Colors.grey.shade100,
        };

      default:
        return {
          'label': 'Pending',
          'color': Colors.orange.shade800,
          'background': Colors.orange.shade50,
        };
    }
  }

  String _resolveBuyerName(dynamic order) {
    final buyer = order['buyer'];

    if (buyer is Map && buyer['business_name']?.toString().isNotEmpty == true) {
      return buyer['business_name'].toString();
    }

    if (buyer is Map && buyer['name']?.toString().isNotEmpty == true) {
      return buyer['name'].toString();
    }

    return 'Owner';
  }

  // ============================================================
  // MAIN BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadInitialData,
      color: AppStyle.primary,
      child: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return _buildLoadingState();
    }

    if (errorMessage != null) {
      return ErrorState(message: errorMessage!, onAction: _loadInitialData);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGreetingSection(),
          const SizedBox(height: 26),
          _buildQuickActions(),
          const SizedBox(height: 30),
          _buildIncomingOrdersSection(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ============================================================
  // LOADING STATE
  // ============================================================

  Widget _buildLoadingState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.grey.shade200,
            ),
          ),
          const SizedBox(height: 26),

          Text('Quick Actions', style: AppStyle.title),
          const SizedBox(height: 14),

          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth < 600 ? 2 : 4;

              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: crossAxisCount == 2 ? 1.45 : 1.35,
                children: List.generate(
                  4,
                  (_) => Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppStyle.border),
                    ),
                    child: const SkeletonLoading(
                      height: double.infinity,
                      width: double.infinity,
                      borderRadius: 16,
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 30),

          Text('Recent Incoming Orders', style: AppStyle.title),
          const SizedBox(height: 16),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppStyle.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const SkeletonLoading(height: 32, width: 125),
                        const Spacer(),
                        SkeletonLoading(height: 26, width: 85, borderRadius: 8),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Row(
                      children: [
                        SkeletonLoading(
                          height: 44,
                          width: 44,
                          borderRadius: 13,
                        ),
                        SizedBox(width: 12),
                        SkeletonLoading(height: 34, width: 150),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const SkeletonLoading(height: 1, width: double.infinity),
                    const SizedBox(height: 18),
                    const Row(
                      children: [
                        SkeletonLoading(height: 32, width: 100),
                        SizedBox(width: 30),
                        SkeletonLoading(height: 32, width: 100),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const SkeletonLoading(height: 38, width: double.infinity),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
