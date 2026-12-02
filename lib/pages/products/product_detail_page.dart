import 'package:flutter/material.dart';

import '../../../styles/style.dart';
import '../../../components/app_bar.dart';
import '../../../components/toast_notification.dart';
import '../../../utils/formatter_number.dart';

import '../../../api/services/category_service.dart';
import '../../../api/services/product_units_service.dart';
import '../../../api/services/business_service.dart';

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

  double _quantity = 1;

  @override
  void initState() {
    super.initState();
    _quantity = _minOrder;
    loadLookups();
  }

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

  void _onOrder() {
    CustomToast.show(
      context,
      message: 'Ordering is coming soon. This is a preview.',
      icon: Icons.hourglass_empty,
      color: AppStyle.accent,
    );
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
          isInStock: _canOrder,
          onOrder: _onOrder,
        ),
      ),
    );
  }
}
