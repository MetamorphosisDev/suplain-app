import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/navigation/app_bar.dart';
import 'package:suplain_application/core/widgets/feedback/toast_notification.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

import 'package:suplain_application/api/services/category_service.dart';
import 'package:suplain_application/api/services/product_units_service.dart';
import 'package:suplain_application/api/services/business_service.dart';
import 'package:suplain_application/api/services/product_service.dart';
import 'package:suplain_application/api/services/role_service.dart';

import '../../../../shared/products/components/product_detail/product_header.dart';
import '../../../../shared/products/components/product_detail/product_description.dart';
import '../../../../shared/products/components/product_detail/product_information.dart';

class SupplierProductDetailPage extends StatefulWidget {
  final dynamic product;

  const SupplierProductDetailPage({super.key, required this.product});

  @override
  State<SupplierProductDetailPage> createState() =>
      _SupplierProductDetailPageState();
}

class _SupplierProductDetailPageState extends State<SupplierProductDetailPage> {
  List<dynamic> categories = [];
  List<dynamic> productUnits = [];

  String supplierName = '';
  String? currentUserRole;
  bool _isLoadingRole = true;

  @override
  void initState() {
    super.initState();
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

  bool get _isSupplier => RoleService.isSupplier(currentUserRole);

  Future<void> loadLookups() async {
    try {
      final categoryResponse = await CategoriesService.getAllCategories();

      final unitResponse = await ProductunitsService.getAllProductUnits();

      final businessResponse = await ApiBusiness.getBusinessProfileInHome();

      if (!mounted) return;

      setState(() {
        categories = parseListResponse(categoryResponse);
        productUnits = parseListResponse(unitResponse);
        supplierName = _getBusinessName(businessResponse);
      });
    } catch (error) {
      // Ignore lookup failure.
    }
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

  double get _stock => _parseDouble(_product['stock']);

  bool get _isInStock => _stock > 0;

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

  Future<void> _toggleAvailability() async {
    final code = _product['code']?.toString();
    if (code == null) return;

    final currentAvailability = _product['is_available'] ?? false;
    final newAvailability = !currentAvailability;

    try {
      await ProductService.updateProduct(code, {
        'is_available': newAvailability,
      });
      if (!mounted) return;

      _showSuccessToast(
        newAvailability ? 'Product activated' : 'Product deactivated',
      );
      if (mounted) {
        setState(() {
          _product['is_available'] = newAvailability;
        });
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorToast('Failed to update: ${e.toString()}');
    }
  }

  Future<void> _deleteProduct() async {
    final code = _product['code']?.toString();
    if (code == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Product'),
        content: Text(
          'Are you sure you want to delete "${_product['name'] ?? 'this product'}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppStyle.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ProductService.deleteProduct(code);
      if (!mounted) return;

      _showSuccessToast('Product deleted successfully');
      if (mounted) {
        context.pop(true);
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorToast('Failed to delete: ${e.toString()}');
    }
  }

  void _navigateToEdit() {
    context.push<bool>('/products/edit', extra: _product).then((result) {
      if (result == true && mounted) {
        // Reload would need a callback, but for now just pop back
      }
    });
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

    final stockLabel = stockValue + (unit.isNotEmpty ? ' $unit' : '');

    final minOrderLabel = minOrderValue + (unit.isNotEmpty ? ' $unit' : '');

    final isAvailable = _product['is_available'] == true;

    final infoRows = <(String, String)>[
      if (category.isNotEmpty) ('Category', category),
      if (unit.isNotEmpty) ('Unit', unit),
      ('Min. Order', minOrderLabel),
      ('Available Stock', stockLabel),
      ('Status', isAvailable ? 'Available' : 'Not Available'),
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
              const SizedBox(height: 24),
              if (_isSupplier && !_isLoadingRole) ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _navigateToEdit,
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        label: const Text('Edit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppStyle.primary,
                          side: BorderSide(color: AppStyle.primary, width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _toggleAvailability,
                        icon: Icon(
                          isAvailable
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 20,
                        ),
                        label: Text(isAvailable ? 'Deactivate' : 'Activate'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isAvailable
                              ? AppStyle.error
                              : AppStyle.primary,
                          side: BorderSide(
                            color: isAvailable
                                ? AppStyle.error
                                : AppStyle.primary,
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _deleteProduct,
                        icon: const Icon(Icons.delete_outlined, size: 20),
                        label: const Text('Delete'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppStyle.error,
                          side: BorderSide(color: AppStyle.error, width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
