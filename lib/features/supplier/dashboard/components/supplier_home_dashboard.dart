import 'dart:async';

import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/api/services/product_service.dart';
import 'package:suplain_application/api/services/order_service.dart';
import 'package:suplain_application/api/services/business_service.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/widgets/loading/page_skeletons.dart';
import 'package:suplain_application/core/widgets/status/state_views.dart';
import 'package:suplain_application/core/widgets/status/status_badge.dart';
import 'package:suplain_application/core/widgets/cards/app_card.dart';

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
        errorMessage = friendlyErrorMessage(e);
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

    return AppCard(
      padding: const EdgeInsets.all(AppStyle.space6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: AppStyle.captionMd.copyWith(
              color: AppStyle.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppStyle.space1),
          Text(
            businessName ?? 'Bisnis Saya',
            style: AppStyle.headingSm.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppStyle.space4),
          Divider(height: 1, color: AppStyle.divider),
          const SizedBox(height: AppStyle.space3),
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 360;
              final spacing = AppStyle.itemGap;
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
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: AppStyle.primary, size: AppStyle.iconMd),
        const SizedBox(height: AppStyle.space1),
        Text(
          value,
          style: AppStyle.bodyMd.copyWith(
            color: AppStyle.textPrimary,
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppStyle.space0),
        Text(
          label,
          style: AppStyle.captionSm.copyWith(
            color: AppStyle.textSecondary,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // ============================================================
  // QUICK ACTIONS
  // ============================================================

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Aksi Cepat', style: AppStyle.titleMd),
        const SizedBox(height: AppStyle.space3),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;

            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: isWide ? 4 : 2,
              mainAxisSpacing: AppStyle.itemGap,
              crossAxisSpacing: AppStyle.itemGap,
              childAspectRatio: isWide ? 1.4 : 1.5,
              children: [
                _buildActionCard(
                  Icons.add_box_outlined,
                  'Tambah Produk',
                  AppStyle.primary,
                  () => widget.onNavigateToProducts?.call(),
                ),
                _buildActionCard(
                  Icons.inventory_2_outlined,
                  'Kelola Produk',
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
                  'Stok & Inventaris',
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
    return AppCardOutlined(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: AppStyle.avatarSm,
            height: AppStyle.avatarSm,
            decoration: BoxDecoration(
              color: color.withAlpha(26),
              borderRadius: BorderRadius.circular(AppStyle.radiusSm),
            ),
            child: Icon(icon, color: color, size: AppStyle.iconMd),
          ),
          const SizedBox(width: AppStyle.space3),
          Expanded(
            child: Text(
              label,
              style: AppStyle.bodyMd.copyWith(
                fontWeight: FontWeight.w600,
                color: AppStyle.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AppStyle.textTertiary,
            size: AppStyle.iconMd,
          ),
        ],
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
                  Text('Pesanan Masuk Terbaru', style: AppStyle.titleMd),
                  const SizedBox(height: AppStyle.space1),
                  Text(
                    'Pantau pesanan terbaru',
                    style: AppStyle.captionSm.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: widget.onViewAllOrders ?? widget.onNavigateToOrders,
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
        const SizedBox(height: AppStyle.space3),
        if (displayOrders.isEmpty)
          _buildEmptyOrders()
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayOrders.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppStyle.itemGap),
            itemBuilder: (context, index) {
              return _buildOrderCard(displayOrders[index]);
            },
          ),
      ],
    );
  }

  Widget _buildEmptyOrders() {
    return AppCardOutlined(
      padding: const EdgeInsets.symmetric(vertical: AppStyle.space5),
      child: Column(
        children: [
          Container(
            width: AppStyle.avatarMd,
            height: AppStyle.avatarMd,
            decoration: BoxDecoration(
              color: AppStyle.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(AppStyle.radiusLg),
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              size: AppStyle.iconLg,
              color: AppStyle.primary,
            ),
          ),
          const SizedBox(height: AppStyle.space3),
          Text(
            'Belum Ada Pesanan Masuk',
            style: AppStyle.bodyMd.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppStyle.space1),
          Text(
            'Pesanan dari pemilik bisnis akan muncul di sini.',
            style: AppStyle.captionSm.copyWith(color: AppStyle.textSecondary),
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

    return AppCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header bar
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppStyle.space4,
              vertical: AppStyle.space2,
            ),
            child: Row(
              children: [
                const Icon(Icons.receipt_long_outlined, size: AppStyle.iconSm, color: AppStyle.primary),
                const SizedBox(width: AppStyle.space2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NO. PESANAN',
                        style: AppStyle.captionSm.copyWith(
                          color: AppStyle.textSecondary,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: AppStyle.space0),
                      Text(
                        orderNumber.toString(),
                        style: AppStyle.bodySm.copyWith(
                          color: AppStyle.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: status),
              ],
            ),
          ),
          const Divider(height: 1, color: AppStyle.divider),
          Padding(
            padding: const EdgeInsets.all(AppStyle.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBuyerInformation(order),
                const SizedBox(height: AppStyle.space3),
                Divider(height: 1, color: AppStyle.divider),
                const SizedBox(height: AppStyle.space3),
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
                const SizedBox(height: AppStyle.space3),
                _buildOrderTotal(totalPrice),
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
          width: AppStyle.avatarSm,
          height: AppStyle.avatarSm,
          decoration: BoxDecoration(
            color: AppStyle.primary.withAlpha(15),
            borderRadius: BorderRadius.circular(AppStyle.radiusMd),
          ),
          child: Icon(
            Icons.storefront_outlined,
            color: AppStyle.primary,
            size: AppStyle.iconMd,
          ),
        ),
        const SizedBox(width: AppStyle.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DIPESANKAN OLEH',
                style: AppStyle.captionSm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppStyle.textSecondary,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: AppStyle.space0),
              Text(
                _resolveBuyerName(order),
                style: AppStyle.bodyMd.copyWith(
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
        Icon(icon, size: AppStyle.iconSm, color: AppStyle.textSecondary),
        const SizedBox(width: AppStyle.space2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppStyle.captionSm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppStyle.textSecondary,
                ),
              ),
              const SizedBox(height: AppStyle.space1),
              Text(
                value,
                style: AppStyle.bodySm.copyWith(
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
                'TOTAL PESANAN',
                style: AppStyle.captionSm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppStyle.textSecondary,
                ),
              ),
              const SizedBox(height: AppStyle.space1),
              Text(
                NumberFormat.rupiahFormat(totalPrice),
                style: AppStyle.titleMd.copyWith(
                  color: AppStyle.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: null,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: AppStyle.space3, vertical: AppStyle.space2),
            backgroundColor: AppStyle.primary.withAlpha(15),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Lihat Detail',
                style: AppStyle.captionMd.copyWith(
                  color: AppStyle.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: AppStyle.space1),
              Icon(
                Icons.arrow_forward_rounded,
                size: AppStyle.iconSm,
                color: AppStyle.primary,
              ),
            ],
          ),
        ),
      ],
    );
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
      return const DashboardSkeleton(
        statCount: 3,
        gridCount: 0,
        hasCarousel: false,
      );
    }

    if (errorMessage != null) {
      return ErrorState(message: errorMessage!, onAction: _loadInitialData);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppStyle.pagePadding),
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGreetingSection(),
          const SizedBox(height: AppStyle.sectionGap),
          _buildQuickActions(),
          const SizedBox(height: AppStyle.sectionGap),
          _buildIncomingOrdersSection(),
          const SizedBox(height: AppStyle.sectionGap),
        ],
      ),
    );
  }
}