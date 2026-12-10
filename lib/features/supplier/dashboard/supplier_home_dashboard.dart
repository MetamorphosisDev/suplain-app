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
      final response = await ApiBusiness.getMyBusinessProfile();

      if (!mounted) return;

      String? newBusinessName;
      if (response is Map &&
          response['success'] == true &&
          response['data'] is Map) {
        newBusinessName = response['data']['business_name']?.toString();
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

      orders.sort((a, b) {
        final dateA = _parseOrderDate(a);
        final dateB = _parseOrderDate(b);

        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;

        return dateB.compareTo(dateA);
      });

      // Load item details only for the four most recent orders.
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
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Order ID not found.')));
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
    if (order is! Map) return "Owner";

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

    return "Owner";
  }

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

  Widget _buildGreetingSection() {
    final hour = DateTime.now().hour;

    String greeting;

    if (hour < 12) {
      greeting = "Good Morning";
    } else if (hour < 17) {
      greeting = "Good Afternoon";
    } else {
      greeting = "Good Evening";
    }

    return Column(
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
          businessName ?? "My Business",
          style: AppStyle.headingSm.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppStyle.space4),
        const SizedBox(height: AppStyle.space4),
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
                    "Active Products",
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: _buildStatChip(
                    Icons.shopping_bag_outlined,
                    _getPendingOrdersCount().toString(),
                    "Incoming Orders",
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: _buildStatChip(
                    Icons.warning_amber_rounded,
                    _getLowStockProductsCount().toString(),
                    "Low Stock",
                  ),
                ),
              ],
            );
          },
        ),
      ],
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

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Quick Actions", style: AppStyle.titleMd),
        const SizedBox(height: AppStyle.space3),

        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.65,
          children: [
            _buildActionCard(
              icon: Icons.add_box_outlined,
              label: "Add Product",
              description: "Add a new product",
              color: AppStyle.primary,
              onTap: () => widget.onNavigateToProducts?.call(),
            ),
            _buildActionCard(
              icon: Icons.inventory_2_outlined,
              label: "My Products",
              description: "Manage your products",
              color: AppStyle.secondary,
              onTap: () => widget.onNavigateToProducts?.call(),
            ),
            _buildActionCard(
              icon: Icons.shopping_bag_outlined,
              label: "Orders",
              description: "Manage incoming orders",
              color: AppStyle.accent,
              onTap: () => widget.onNavigateToOrders?.call(),
            ),
            _buildActionCard(
              icon: Icons.warehouse_outlined,
              label: "Inventory",
              description: "Monitor product stock",
              color: AppStyle.secondary,
              onTap: () => widget.onNavigateToInventory?.call(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppStyle.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppStyle.border.withAlpha(150),
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Text(
                label,
                style: AppStyle.bodyMd.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppStyle.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: AppStyle.captionSm.copyWith(
                  color: AppStyle.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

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
                  Text("Latest Incoming Orders", style: AppStyle.titleMd),
                  const SizedBox(height: AppStyle.space1),
                  Text(
                    "Monitor latest orders from customers",
                    style: AppStyle.captionSm.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: widget.onViewAllOrders ?? widget.onNavigateToOrders,
              child: const Text("View All"),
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
            "No Incoming Orders Yet",
            style: AppStyle.bodyMd.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppStyle.space1),
          Text(
            'Orders from business owners will appear here.',
            style: AppStyle.captionSm.copyWith(color: AppStyle.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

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
                "View Details",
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
