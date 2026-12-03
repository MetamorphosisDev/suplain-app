import 'package:flutter/material.dart';

import '../../../styles/style.dart';
import '../../../components/app_bar.dart';
import '../../../components/toast_notification.dart'
    show CustomToast;
import '../../../utils/formatter_number.dart';

import '../../../api/services/category_service.dart';
import '../../../api/services/product_units_service.dart';
import '../../../api/services/business_service.dart';
import '../../../api/services/order_service.dart';
import '../../../api/services/role_service.dart';

import '../../components/products/product_detail/product_header.dart';
import '../../components/products/product_detail/product_description.dart';
import '../../components/products/product_detail/product_information.dart';
import '../../components/products/product_detail/product_order_section.dart';
import '../../components/products/product_detail/bottom_action_bar.dart';

class ProductDetailPage extends StatefulWidget {
  final dynamic product;

  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  List<dynamic> categories = [];
  List<dynamic> productUnits = [];

  String supplierName = '';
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
    await Future.wait([
      _loadUserRole(),
      loadLookups(),
    ]);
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

  Future<void> loadLookups() async {
    try {
      final categoryResponse = await CategoriesService.getAllCategories();

      final unitResponse = await ProductunitsService.getAllProductUnits();

      final businessResponse = await ApiBusiness.getBusinessProfileInHome();

      if (!mounted) return;

      setState(() {
        categories = _asList(categoryResponse);
        productUnits = _asList(unitResponse);
        supplierName = _getBusinessName(businessResponse);
      });
    } catch (error) {
      // Ignore lookup failure.
    }
  }

  List<dynamic> _asList(dynamic response) {
    if (response is List) return response;

    if (response is Map) {
      final data = response['data'];

      if (data is List) return data;
      if (data is Map) return [data];
    }

    return [];
  }

  String _getBusinessName(dynamic response) {
    if (response is Map) {
      if (response['business_name'] != null) {
        return response['business_name'].toString();
      }

      final data = response['data'];

      if (data is Map) {
        return data['business_name']?.toString() ?? '';
      }

      if (data is List && data.isNotEmpty) {
        return data.first['business_name']?.toString() ?? '';
      }
    }

    if (response is List && response.isNotEmpty) {
      return response.first['business_name']?.toString() ?? '';
    }

    return '';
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
      color: Colors.green,
    );
  }

  Future<void> _onOrder() async {
    if (!_canShowOrderButton || _isCreatingOrder) return;

    // Show notes input dialog
    final notesController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buat Pesanan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pesan ${NumberFormat.formatStock(_quantity)} ${_getUnitName().isNotEmpty ? _getUnitName() : ''} ${(_product['name'] ?? '').toString()}',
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
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppStyle.primary),
            child: const Text('Pesan'),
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
      // Extract supplier_id (UUID) and product_code (PR-XXXXXX) from product data
      // Backend expects: supplier_id (UUID), items[].product_code (PR-XXXXXX)
      final supplierId = _product['supplier_id']?.toString();
      final productCode = _product['code']?.toString();

      if (supplierId == null || supplierId.isEmpty) {
        throw Exception('Supplier ID tidak ditemukan untuk produk ini');
      }

      if (productCode == null || productCode.isEmpty) {
        throw Exception('Kode produk tidak ditemukan');
      }

      // Validate quantity: >= MOQ, <= stock, max 3 decimals (backend constraint)
      final qty = double.parse(_quantity.toStringAsFixed(3));
      if (qty < _minOrder) {
        throw Exception('Jumlah pesanan tidak boleh kurang dari minimum order (${NumberFormat.formatStock(_minOrder)} ${_getUnitName()})');
      }
      if (qty > _stock) {
        throw Exception('Jumlah pesanan melebihi stok tersedia (${NumberFormat.formatStock(_stock)} ${_getUnitName()})');
      }

      final orderData = {
        'supplier_id': supplierId,
        'notes': notes.isEmpty ? null : notes,
        'items': [
          {
            'product_code': productCode,
            'quantity': qty,
          }
        ],
      };

      // Remove null notes (backend treats omitted as optional)
      if (orderData['notes'] == null) {
        orderData.remove('notes');
      }

      final response = await OrderService.createOrder(orderData);

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        _showSuccessToast('Pesanan berhasil dibuat');
        // Keep user on ProductDetailPage per requirement
      } else {
        throw Exception(response['message'] ?? 'Gagal membuat pesanan');
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorToast(e.toString().replaceFirst('Exception: ', ''));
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
      if (unit.isNotEmpty) ('Unit', unit),
      ('Minimum order', minOrderLabel),
      ('Available stock', stockLabel),
      ('Status', _canOrder ? 'Available' : 'Unavailable'),
    ];

    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: const Appbar(showBack: true),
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
    );
  }
}
