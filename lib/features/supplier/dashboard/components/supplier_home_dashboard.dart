import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/app_style.dart';
import '../../../../../api/services/product_service.dart';
import '../../../../../api/services/order_service.dart';
import '../../../../../api/services/business_service.dart';
import '../../../../../api/services/category_service.dart';
import '../../../../../api/services/product_units_service.dart';
import '../../../../../core/utils/api_helpers.dart';
import '../../../../../core/widgets/loading/skeleton_loading.dart';
import '../../../../../shared/products/components/product_card.dart';
import './business_profile_section.dart';
import '../../../../../core/widgets/status/state_views.dart';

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
  List<dynamic> businessProfiles = [];
  List<dynamic> categories = [];
  List<dynamic> productUnits = [];

  bool isLoading = true;
  String? errorMessage;
  String? businessName;
  String? businessLogoUrl;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await Future.wait([
        _loadBusinessInfo(),
        _loadMyProducts(),
        _loadOrders(),
        _loadCategoriesAndUnits(),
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
          businessLogoUrl = data['business_logo_url']?.toString();
        });
      }
    } catch (_) {
      // Business profile may not exist yet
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

      if (response is Map && response['success'] == true && response['data'] is List) {
        orders = response['data'];
      } else if (response is List) {
        orders = response;
      }
    } catch (_) {
      orders = [];
    }
  }

  Future<void> _loadCategoriesAndUnits() async {
    try {
      final results = await Future.wait([
        _fetchCategories(),
        _fetchProductUnits(),
      ]);
      if (!mounted) return;
      categories = results[0];
      productUnits = results[1];
    } catch (_) {
      categories = [];
      productUnits = [];
    }
  }

  Future<List<dynamic>> _fetchCategories() async {
    try {
      final response = await CategoriesService.getAllCategories();
      return parseListResponse(response);
    } catch (_) {
      return [];
    }
  }

  Future<List<dynamic>> _fetchProductUnits() async {
    try {
      final response = await ProductunitsService.getAllProductUnits();
      return parseListResponse(response);
    } catch (_) {
      return [];
    }
  }

  int _getPendingOrdersCount() {
    return orders.where((o) => (o['status']?.toString() ?? '') == 'pending').length;
  }

  int _getActiveProductsCount() {
    return myProducts.where((p) => (p['is_available'] ?? false) == true).length;
  }

  int _getLowStockProductsCount() {
    return myProducts.where((p) {
      final stock = parseNum(p['stock']);
      final moq = parseNum(p['minimum_order_quantity']);
      return stock > 0 && stock <= moq * 2;
    }).length;
  }

  String _formatCurrency(dynamic value) {
    final numVal = parseNum(value);
    return numVal.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  Widget _buildGreetingSection() {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good Morning';
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
    } else {
      greeting = 'Good Evening';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppStyle.primary, AppStyle.primaryHover],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppStyle.white.withAlpha(30),
                backgroundImage: businessLogoUrl != null && businessLogoUrl!.isNotEmpty
                    ? NetworkImage(businessLogoUrl!)
                    : null,
                child: businessLogoUrl == null || businessLogoUrl!.isEmpty
                    ? Icon(Icons.storefront_rounded, size: 28, color: AppStyle.white)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: AppStyle.body.copyWith(
                        color: AppStyle.white.withAlpha(200),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      businessName ?? 'My Store',
                      style: AppStyle.heading.copyWith(
                        color: AppStyle.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildStatChip(
                Icons.inventory_2_outlined,
                _getActiveProductsCount().toString(),
                'Active Products',
              ),
              const SizedBox(width: 16),
              _buildStatChip(
                Icons.shopping_bag_outlined,
                _getPendingOrdersCount().toString(),
                'Incoming Orders',
              ),
              const SizedBox(width: 16),
              _buildStatChip(
                Icons.warning_amber_rounded,
                _getLowStockProductsCount().toString(),
                'Low Stock',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String value, String label) {
    return Flexible(
      fit: FlexFit.loose,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 80),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          decoration: BoxDecoration(
            color: AppStyle.white.withAlpha(20),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppStyle.white.withAlpha(40)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppStyle.white, size: 20),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  value,
                  style: AppStyle.title.copyWith(
                    color: AppStyle.white,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
              Flexible(
                child: Text(
                  label,
                  style: AppStyle.caption.copyWith(
                    color: AppStyle.white.withAlpha(200),
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Quick Actions', style: AppStyle.title),
          ],
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.85,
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
              'Incoming Orders',
              AppStyle.accent,
              () => widget.onNavigateToOrders?.call(),
            ),
            _buildActionCard(
              Icons.analytics_outlined,
              'Stock & Inventory',
              AppStyle.secondary,
              () {
                widget.onNavigateToInventory?.call();
              },
            ),
          ],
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppStyle.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withAlpha(15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: AppStyle.body.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: AppStyle.textPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyProductsSection() {
    final displayProducts = myProducts.take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('My Products', style: AppStyle.title),
            if (myProducts.length > 6)
              TextButton(
                onPressed: widget.onViewAllProducts ?? widget.onNavigateToProducts,
                child: const Text('View All'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (displayProducts.isEmpty)
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppStyle.border),
            ),
            child: const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No Products Yet',
              message: 'Add your first product to start selling.',
              actionLabel: 'Add Product',
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth < 600 ? 2 : 3;
              final childAspectRatio = constraints.maxWidth < 360 ? 0.65 : 0.6;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: displayProducts.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 16,
                  childAspectRatio: childAspectRatio,
                ),
                itemBuilder: (context, index) {
                  final product = displayProducts[index];
                  return ProductCard(
                    product: product,
                    productUnits: productUnits,
                    categories: categories,
                    onTap: () => widget.onProductTap?.call(product),
                  );
                },
              );
            },
          ),
      ],
    );
  }

  Widget _buildIncomingOrdersSection() {
    final displayOrders = orders.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent Incoming Orders', style: AppStyle.title),
            if (orders.length > 4)
              TextButton(
                onPressed: widget.onViewAllOrders ?? widget.onNavigateToOrders,
                child: const Text('View All'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (displayOrders.isEmpty)
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppStyle.border),
            ),
            child: const EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'No Incoming Orders Yet',
              message: 'Orders from owners will appear here.',
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayOrders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final order = displayOrders[index];
              return _buildOrderCard(order);
            },
          ),
      ],
    );
  }

  Widget _buildOrderCard(dynamic order) {
    final orderNumber = order['order_number'] ?? order['id'] ?? '-';
    final status = order['status']?.toString() ?? 'pending';
    final orderDate = order['created_at'] ?? order['ordered_at'] ?? order['order_date'];
    final orderItemsRaw = order['order_items'];
    final itemCount = orderItemsRaw is List ? orderItemsRaw.length : 0;

    String statusLabel;
    Color statusColor;
    switch (status) {
      case 'confirmed':
        statusLabel = 'Confirmed';
        statusColor = Colors.blue;
        break;
      case 'rejected':
        statusLabel = 'Rejected';
        statusColor = Colors.red;
        break;
      case 'completed':
        statusLabel = 'Completed';
        statusColor = Colors.green;
        break;
      case 'cancelled':
        statusLabel = 'Cancelled';
        statusColor = Colors.grey;
        break;
      default:
        statusLabel = 'Pending';
        statusColor = Colors.orange;
    }

    String formattedDate = '';
    if (orderDate != null) {
      try {
        final date = DateTime.parse(orderDate.toString());
        formattedDate = '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
      } catch (_) {
        formattedDate = orderDate.toString();
      }
    }

    return GestureDetector(
      onTap: () => context.push('/orders/${order['id']}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppStyle.border),
        ),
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
                Icon(Icons.person_outline, size: 14, color: AppStyle.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _resolveBuyerName(order),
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
                  formattedDate,
                  style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
                ),
                const SizedBox(width: 16),
                Icon(Icons.attach_money_outlined, size: 14, color: AppStyle.textSecondary),
                const SizedBox(width: 6),
                Text(
                  'Rp ${_formatCurrency(order['total_price'] ?? order['total'] ?? 0)}',
                  style: AppStyle.body.copyWith(
                    color: AppStyle.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (itemCount > 0) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.list_alt_outlined, size: 14, color: AppStyle.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                    '$itemCount item${itemCount > 1 ? 's' : ''}',
                    style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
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
      return ErrorState(
        message: errorMessage!,
        onAction: _loadInitialData,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGreetingSection(),
          const SizedBox(height: 28),
          _buildQuickActions(),
          const SizedBox(height: 28),
          _buildMyProductsSection(),
          const SizedBox(height: 28),
          _buildIncomingOrdersSection(),
          const SizedBox(height: 28),
          const BusinessProfileSection(),
          const SizedBox(height: 28),
          Divider(color: Colors.grey.shade200, thickness: 1),
          const SizedBox(height: 16),
          Center(
            child: Text(
              '© 2026 Suplain. All rights reserved.',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting skeleton
          Container(
            width: double.infinity,
            height: 160,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.grey.shade200,
            ),
          ),
          const SizedBox(height: 28),
          // Quick actions skeleton
          Text('Quick Actions', style: AppStyle.title),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth < 600 ? 3 : 4;
              final childAspectRatio = constraints.maxWidth < 360 ? 0.9 : 0.85;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: childAspectRatio,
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
          const SizedBox(height: 28),
          // My products skeleton
          Text('My Products', style: AppStyle.title),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth < 600 ? 2 : 3;
              final childAspectRatio = constraints.maxWidth < 360 ? 0.65 : 0.6;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 4,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 16,
                  childAspectRatio: childAspectRatio,
                ),
                itemBuilder: (context, index) {
                  return const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLoading(height: 170, width: double.infinity, borderRadius: 16),
                      SizedBox(height: 12),
                      SkeletonLoading(height: 14, width: double.infinity),
                      SizedBox(height: 8),
                      SkeletonLoading(height: 14, width: 100),
                      SizedBox(height: 10),
                      SkeletonLoading(height: 16, width: 80),
                    ],
                  );
                },
              );
            },
          ),
          const SizedBox(height: 28),
          // Orders skeleton
          Text('Recent Incoming Orders', style: AppStyle.title),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppStyle.border),
                ),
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
              );
            },
          ),
        ],
      ),
    );
  }
}