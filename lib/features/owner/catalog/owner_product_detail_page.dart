import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/navigation/app_bar.dart';
import 'package:suplain_application/core/widgets/feedback/toast_notification.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

import 'package:suplain_application/api/services/category_service.dart';
import 'package:suplain_application/api/services/product_units_service.dart';
import 'package:suplain_application/api/services/business_service.dart';
import 'package:suplain_application/api/services/order_service.dart';
import 'package:suplain_application/api/services/role_service.dart';

import 'package:suplain_application/shared/products/product_detail/product_header.dart';
import 'package:suplain_application/shared/products/product_detail/product_description.dart';
import 'package:suplain_application/shared/products/product_detail/product_information.dart';
import 'package:suplain_application/shared/products/product_detail/product_order_section.dart';
import 'package:suplain_application/shared/products/product_detail/bottom_action_bar.dart';

class OwnerProductDetailPage extends StatefulWidget {
  final dynamic product;

  const OwnerProductDetailPage({super.key, required this.product});

  @override
  State<OwnerProductDetailPage> createState() => _OwnerProductDetailPageState();
}

class _OwnerProductDetailPageState extends State<OwnerProductDetailPage> {
  List<dynamic> categories = [];
  List<dynamic> productUnits = [];

  Map<String, dynamic>? _supplierProfile;
  bool _isLoadingSupplier = true;

  String? currentUserRole;
  bool _isLoadingRole = true;
  bool _isCreatingOrder = false;

  double _quantity = 1;

  @override
  void initState() {
    super.initState();
    _quantity = _minOrder;
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await Future.wait([_loadUserRole(), loadLookups()]);
  }

  Future<void> _loadUserRole() async {
    final role = await RoleService.getCurrentUserRole();
    if (mounted) {
      setState(() {
        currentUserRole = role;
        _isLoadingRole = false;
      });
    }
  }

  bool get _isOwner => RoleService.isOwner(currentUserRole);
  bool get _canShowOrderButton => _isOwner && _canOrder && !_isLoadingRole;

  // Exact supplier name from the product's supplier_id
  String get supplierName => _supplierProfile?['business_name']?.toString() ?? '';

  Future<void> loadLookups() async {
    try {
      final categoryResponse = await CategoriesService.getAllCategories();

      final unitResponse = await ProductunitsService.getAllProductUnits();

      if (!mounted) return;

      setState(() {
        categories = parseListResponse(categoryResponse);
        productUnits = parseListResponse(unitResponse);
      });
    } catch (error) {
      // Ignore lookup failure.
    }

    await _loadSupplierProfile();
  }

  // Looks up the store profile of the exact supplier owning this product
  // (products.supplier_id = business_profiles.user_id).
  Future<void> _loadSupplierProfile() async {
    final supplierId = _product['supplier_id']?.toString() ?? '';

    if (supplierId.isEmpty) {
      if (mounted) setState(() => _isLoadingSupplier = false);
      return;
    }

    try {
      final response = await ApiBusiness.getBusinessProfileBySupplierId(supplierId);
      final list = parseListResponse(response);

      if (!mounted) return;

      setState(() {
        _supplierProfile =
            list.isNotEmpty && list.first is Map
                ? Map<String, dynamic>.from(list.first as Map)
                : null;
        _isLoadingSupplier = false;
      });
    } catch (error) {
      // Supplier profile failure must not affect ordering.
      if (!mounted) return;
      setState(() {
        _supplierProfile = null;
        _isLoadingSupplier = false;
      });
    }
  }

  double _parseDouble(dynamic value, {double fallback = 0}) {
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }

  dynamic get _product => widget.product;

  double get _price => _parseDouble(_product['price']);

  double get _minOrder =>
      _parseDouble(_product['minimum_order_quantity'], fallback: 1);

  double get _stock => _parseDouble(_product['stock']);

  bool get _isInStock => _stock > 0;

  bool get _canOrder => _isInStock && _stock >= _minOrder;

  String _getCategoryName() {
    final id = _product['category_id'];

    for (final category in categories) {
      if (category['id']?.toString() == id?.toString()) {
        return category['name']?.toString() ?? '';
      }
    }

    return '';
  }

  String _getUnitName() {
    final id = _product['unit_id'];

    for (final unit in productUnits) {
      if (unit['id']?.toString() == id?.toString()) {
        return unit['abbreviation']?.toString() ?? '';
      }
    }

    return '';
  }

  Widget _buildStoreSection() {
    final supplierId = _product['supplier_id']?.toString() ?? '';

    if (supplierId.isEmpty) return const SizedBox.shrink();

    if (_isLoadingSupplier) {
      return const SkeletonLoading(
        height: 96,
        width: double.infinity,
        borderRadius: AppStyle.radiusCard,
      );
    }

    if (_supplierProfile == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppStyle.surface,
          borderRadius: BorderRadius.circular(AppStyle.radiusCard),
          border: Border.all(color: AppStyle.border),
        ),
        child: Row(
          children: [
            Icon(Icons.storefront_outlined, color: AppStyle.textTertiary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Store information is unavailable.',
                style: AppStyle.bodyMd,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    final profile = _supplierProfile!;
    final category = profile['business_category']?.toString() ?? '';
    final district = profile['district']?.toString() ?? '';
    final city = profile['city']?.toString() ?? '';
    final location = [district, city].where((v) => v.isNotEmpty).join(', ');

    return GestureDetector(
      onTap: () => context.pushNamed(
        'supplierStore',
        pathParameters: {'supplierId': supplierId},
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppStyle.surface,
          borderRadius: BorderRadius.circular(AppStyle.radiusCard),
          border: Border.all(color: AppStyle.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Supplier Store',
              style: AppStyle.caption.copyWith(
                color: AppStyle.textSecondary,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStoreLogo(profile['business_logo_url']?.toString()),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        supplierName,
                        style: AppStyle.bodyMd.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (category.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          category,
                          style: AppStyle.captionSm.copyWith(
                            color: AppStyle.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (location.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          location,
                          style: AppStyle.captionSm.copyWith(
                            color: AppStyle.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'View Store',
                  style: AppStyle.captionSm.copyWith(
                    color: AppStyle.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppStyle.primary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreLogo(String? url) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppStyle.radiusSm),
      child: Container(
        width: 48,
        height: 48,
        color: AppStyle.mint.withAlpha(30),
        child: url != null && url.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    const SkeletonLoading(height: 48, width: 48),
                errorWidget: (context, url, error) => const Icon(
                  Icons.storefront_outlined,
                  color: AppStyle.textSecondary,
                ),
              )
            : const Icon(
                Icons.storefront_outlined,
                color: AppStyle.textSecondary,
              ),
      ),
    );
  }

  void _changeQuantity(double delta) {
    if (!_canOrder) {
      _showToast('This product is unavailable.');
      return;
    }

    final next = (_quantity + delta).clamp(_minOrder, _stock);

    if (next != _quantity) {
      setState(() => _quantity = next);
      return;
    }

    if (delta > 0) {
      _showToast('Only ${NumberFormat.formatStock(_stock)} available.');
    } else if (delta < 0) {
      _showToast('Minimum order: ${NumberFormat.formatStock(_minOrder)}.');
    }
  }

  void _showToast(String message) {
    CustomToast.show(
      context,
      message: message,
      icon: Icons.info_outline,
      color: AppStyle.accent,
    );
  }

  void _showErrorToast(String message) {
    CustomToast.show(
      context,
      message: message,
      icon: Icons.error_outline,
      color: AppStyle.error,
    );
  }

  void _showSuccessToast(String message) {
    CustomToast.show(
      context,
      message: message,
      icon: Icons.check_circle_outline,
      color: AppStyle.success,
    );
  }

  Future<void> _onOrder() async {
    if (!_canShowOrderButton || _isCreatingOrder) return;

    final notesController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order ${NumberFormat.formatStock(_quantity)} ${_getUnitName().isNotEmpty ? _getUnitName() : ''} ${(_product['name'] ?? '').toString()}',
              style: AppStyle.body.copyWith(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                hintText: 'Catatan pesanan (opsional)',
                border: OutlineInputBorder(),
                labelText: 'Catatan',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppStyle.primary),
            child: const Text('Order'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await _createOrder(notesController.text.trim());
  }

  Future<void> _createOrder(String notes) async {
    setState(() => _isCreatingOrder = true);

    try {
      final supplierId = _product['supplier_id']?.toString();
      final productCode = _product['code']?.toString();

      if (supplierId == null || supplierId.isEmpty) {
        throw Exception('Supplier ID tidak ditemukan untuk produk ini');
      }

      if (productCode == null || productCode.isEmpty) {
        throw Exception('Product code not found');
      }

      final qty = double.parse(_quantity.toStringAsFixed(3));
      if (qty < _minOrder) {
        throw Exception(
          'Order quantity cannot be less than minimum order (${NumberFormat.formatStock(_minOrder)} ${_getUnitName()})',
        );
      }
      if (qty > _stock) {
        throw Exception(
          'Order quantity exceeds available stock (${NumberFormat.formatStock(_stock)} ${_getUnitName()})',
        );
      }

      final orderData = {
        'supplier_id': supplierId,
        'notes': notes.isEmpty ? null : notes,
        'items': [
          {'product_code': productCode, 'quantity': qty},
        ],
      };

      if (orderData['notes'] == null) {
        orderData.remove('notes');
      }

      final response = await OrderService.createOrder(orderData);

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        _showSuccessToast('Order created successfully');
      } else {
        throw Exception(response['message'] ?? 'Failed to create order');
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorToast(friendlyErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isCreatingOrder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = (_product['name'] ?? 'Product').toString();

    final description = (_product['description'] ?? '').toString().trim();

    final unit = _getUnitName();
    final category = _getCategoryName();

    final stockValue = NumberFormat.formatStock(_product['stock']);

    final minOrderValue = NumberFormat.formatStock(
      _product['minimum_order_quantity'],
    );

    final priceLabel = NumberFormat.rupiahFormat(_price);

    final subtotalLabel = NumberFormat.rupiahFormat(_price * _quantity);

    final stockLabel = stockValue + (unit.isNotEmpty ? ' $unit' : '');

    final minOrderLabel = minOrderValue + (unit.isNotEmpty ? ' $unit' : '');

    final infoRows = <(String, String)>[
      ('Category', category),
      if (unit.isNotEmpty) ('Satuan', unit),
      ('Min. Order', minOrderLabel),
      ("Stock", stockLabel),
      ('Status', _canOrder ? "Available" : "Unavailable"),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/products');
      },
      child: Scaffold(
        backgroundColor: AppStyle.background,
        appBar: Appbar(
          showBack: true,
          fallbackLocation: '/products',
          onBack: () => context.go('/products'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProductHeader(
                  product: _product,
                  isInStock: _isInStock,
                  name: name,
                  category: category,
                  supplierName: supplierName,
                  priceLabel: priceLabel,
                  unit: unit,
                  stockLabel: stockLabel,
                  minOrderLabel: minOrderLabel,
                ),
                const SizedBox(height: 20),
                _buildStoreSection(),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  ProductDescription(text: description),
                ],
                const SizedBox(height: 20),
                ProductInformation(rows: infoRows),
                const SizedBox(height: 20),
                ProductOrderSection(
                  quantity: _quantity,
                  minOrder: _minOrder,
                  stock: _stock,
                  isInStock: _canOrder,
                  unit: unit,
                  subtotalLabel: subtotalLabel,
                  onDecrease: () => _changeQuantity(-1),
                  onIncrease: () => _changeQuantity(1),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: BottomActionBar(
            subtotalLabel: subtotalLabel,
            quantityDisplay: NumberFormat.formatStock(_quantity),
            unit: unit,
            isInStock: _canShowOrderButton,
            isLoading: _isCreatingOrder,
            onOrder: _onOrder,
          ),
        ),
      ),
    );
  }
}
