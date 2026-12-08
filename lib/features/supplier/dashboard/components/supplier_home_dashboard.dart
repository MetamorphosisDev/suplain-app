import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
  Map<String, double> _orderQuantities = {};

  bool isLoading = true;
  String? errorMessage;
  String? businessName;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  // ============================================================
  // LOAD DATA
  // ============================================================

  Future<void> _loadInitialData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;

      businessName = null;
      myProducts = [];
      orders = [];
      _orderQuantities = {};
    });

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
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _loadBusinessInfo() async {
    try {
      final response = await ApiBusiness.getBusinessProfileInHome();

      if (!mounted) return;

      String? newBusinessName;

      if (response is Map &&
          response['success'] == true &&
          response['data'] is List &&
          (response['data'] as List).isNotEmpty) {
        final data = response['data'][0];

        if (data is Map) {
          newBusinessName = data['business_name']?.toString();
        }
      } else if (response is Map && response['data'] is Map) {
        final data = response['data'];

        newBusinessName = data['business_name']?.toString();
      }

      if (newBusinessName != null && newBusinessName.trim().isEmpty) {
        newBusinessName = null;
      }

      setState(() {
        businessName = newBusinessName;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        businessName = null;
      });

      debugPrint('LOAD BUSINESS INFO ERROR: $e');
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
      } else if (response is Map && response['data'] is Map) {
        orders = [response['data']];
      } else {
        orders = [];
      }

      // Urutkan pesanan terbaru.
      orders.sort((a, b) {
        final dateA = _parseOrderDate(a);
        final dateB = _parseOrderDate(b);

        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;

        return dateB.compareTo(dateA);
      });

      // Ambil detail item hanya untuk 4 pesanan terbaru.
      final recentOrders = orders.take(4).toList();

      final quantityResults = await Future.wait(
        recentOrders.map((order) async {
          final orderId = _getOrderId(order);

          if (orderId.isEmpty) {
            return const MapEntry<String, double>('', 0);
          }

          try {
            final itemResponse = await OrderService.getOrderItems(orderId);

            final items = parseListResponse(itemResponse);

            double totalQuantity = 0;

            for (final item in items) {
              if (item is! Map) continue;

              totalQuantity += parseNum(item['quantity']);
            }

            debugPrint('ORDER $orderId TOTAL QUANTITY: $totalQuantity');

            return MapEntry(orderId, totalQuantity);
          } catch (e) {
            debugPrint('LOAD ORDER ITEMS ERROR ($orderId): $e');

            return MapEntry<String, double>(orderId, 0);
          }
        }),
      );

      _orderQuantities = {
        for (final entry in quantityResults)
          if (entry.key.isNotEmpty) entry.key: entry.value,
      };
    } catch (e) {
      debugPrint('LOAD ORDERS ERROR: $e');

      orders = [];
      _orderQuantities = {};
    }
  }

  // ============================================================
  // ORDER HELPERS
  // ============================================================

  DateTime? _parseOrderDate(dynamic order) {
    if (order is! Map) return null;

    final value =
        order['created_at'] ?? order['ordered_at'] ?? order['order_date'];

    if (value == null) return null;

    return DateTime.tryParse(value.toString());
  }

  String _getOrderId(dynamic order) {
    if (order is! Map) return '';

    final id = order['id'] ?? order['order_id'] ?? order['orderId'];

    return id?.toString() ?? '';
  }

  void _openOrderDetail(dynamic order) {
    final orderId = _getOrderId(order);

    if (orderId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID pesanan tidak ditemukan.')),
      );
      return;
    }

    context.pushNamed('orderDetail', pathParameters: {'id': orderId});
  }

  double _getOrderTotalQuantity(dynamic order) {
    if (order is! Map) return 0;

    final orderId = _getOrderId(order);

    if (_orderQuantities.containsKey(orderId)) {
      return _orderQuantities[orderId]!;
    }

    final items = order['order_items'] ?? order['items'] ?? order['orderItems'];

    if (items is List) {
      double total = 0;

      for (final item in items) {
        if (item is! Map) continue;

        total += parseNum(item['quantity']);
      }

      return total;
    }

    return parseNum(
      order['total_quantity'] ??
          order['quantity'] ??
          order['order_quantity'] ??
          order['qty'],
    );
  }

  String _formatQuantity(double quantity) {
    if (quantity == quantity.truncateToDouble()) {
      return quantity.toInt().toString();
    }

    return quantity
        .toStringAsFixed(3)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  String _resolveOrderNumber(dynamic order) {
    if (order is! Map) return '-';

    return (order['order_number'] ??
            order['po_number'] ??
            order['order_code'] ??
            order['id'] ??
            '-')
        .toString();
  }

  String _resolveOrderStatus(dynamic order) {
    if (order is! Map) return 'pending';

    return (order['status'] ?? 'pending').toString().toLowerCase();
  }

  dynamic _resolveOrderTotal(dynamic order) {
    if (order is! Map) return 0;

    return order['total_price'] ?? order['total_amount'] ?? order['total'] ?? 0;
  }

  String _resolveBuyerName(dynamic order) {
    if (order is! Map) return 'Owner';

    final buyer = order['buyer'] ?? order['owner'] ?? order['business'];

    if (buyer is Map) {
      final name =
          buyer['business_name'] ??
          buyer['name'] ??
          buyer['full_name'] ??
          buyer['owner_name'];

      if (name != null && name.toString().trim().isNotEmpty) {
        return name.toString();
      }
    }

    final directName =
        order['buyer_business_name'] ??
        order['business_name'] ??
        order['buyer_name'] ??
        order['owner_name'];

    if (directName != null && directName.toString().trim().isNotEmpty) {
      return directName.toString();
    }

    return 'Owner';
  }

  // ============================================================
  // DASHBOARD STATISTICS
  // ============================================================

  int _getPendingOrdersCount() {
    return orders.where((order) {
      return _resolveOrderStatus(order) == 'pending';
    }).length;
  }

  int _getActiveProductsCount() {
    return myProducts.where((product) {
      if (product is! Map) return false;

      final available = product['is_available'];

      return available == true ||
          available == 1 ||
          available?.toString().toLowerCase() == 'true';
    }).length;
  }

  int _getLowStockProductsCount() {
    return myProducts.where((product) {
      if (product is! Map) return false;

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
                    'Pantau pesanan terbaru dari pelanggan',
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
            separatorBuilder: (_, _) {
              return const SizedBox(height: AppStyle.itemGap);
            },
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

  // ============================================================
  // ORDER CARD
  // ============================================================

  Widget _buildOrderCard(dynamic order) {
    final orderNumber = _resolveOrderNumber(order);
    final status = _resolveOrderStatus(order);
    final orderDate = _parseOrderDate(order);

    final itemQuantity = _getOrderTotalQuantity(order);
    final totalPrice = _resolveOrderTotal(order);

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
          // ORDER HEADER
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppStyle.space4,
              vertical: AppStyle.space3,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  size: AppStyle.iconSm,
                  color: AppStyle.primary,
                ),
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
                        orderNumber,
                        style: AppStyle.bodySm.copyWith(
                          color: AppStyle.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppStyle.space2),
                StatusBadge(status: status),
              ],
            ),
          ),

          const Divider(height: 1, color: AppStyle.divider),

          // ORDER INFORMATION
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildOrderMeta(
                        Icons.calendar_today_outlined,
                        'TANGGAL PESANAN',
                        formattedDate,
                      ),
                    ),
                    const SizedBox(width: AppStyle.space3),
                    Expanded(
                      child: _buildOrderMeta(
                        Icons.shopping_bag_outlined,
                        'JUMLAH BARANG',
                        '${_formatQuantity(itemQuantity)} unit',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppStyle.space3),

                Divider(height: 1, color: AppStyle.divider),

                const SizedBox(height: AppStyle.space3),

                _buildOrderTotal(totalPrice, order),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BUYER INFORMATION
  // ============================================================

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
                'DIPESAN OLEH',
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

  // ============================================================
  // ORDER META
  // ============================================================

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
                maxLines: 2,
              ),
              const SizedBox(height: AppStyle.space1),
              Text(
                value,
                style: AppStyle.bodySm.copyWith(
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

  // ============================================================
  // ORDER TOTAL AND DETAIL BUTTON
  // ============================================================

  Widget _buildOrderTotal(dynamic totalPrice, dynamic order) {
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppStyle.space2),
        TextButton(
          onPressed: () => _openOrderDetail(order),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: AppStyle.space3,
              vertical: AppStyle.space2,
            ),
            backgroundColor: AppStyle.primary.withAlpha(15),
            foregroundColor: AppStyle.primary,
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
