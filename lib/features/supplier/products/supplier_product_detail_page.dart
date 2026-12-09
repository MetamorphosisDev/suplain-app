import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/navigation/app_bar.dart';
import 'package:suplain_application/core/widgets/feedback/toast_notification.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

import 'package:suplain_application/api/services/category_service.dart';
import 'package:suplain_application/api/services/product_units_service.dart';
import 'package:suplain_application/api/services/business_service.dart';
import 'package:suplain_application/api/services/product_service.dart';
import 'package:suplain_application/api/services/role_service.dart';

import 'package:suplain_application/shared/products/product_detail/product_header.dart';
import 'package:suplain_application/shared/products/product_detail/product_description.dart';
import 'package:suplain_application/shared/products/product_detail/product_information.dart';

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

  bool _parseAvailability(dynamic value) {
    if (value == true || value == 1) return true;

    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }

    return false;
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
      color: AppStyle.success,
    );
  }

  Future<void> _toggleAvailability() async {
    final code = _product['code']?.toString();

    if (code == null || code.isEmpty) {
      _showErrorToast('Product code not found');
      return;
    }

    final currentAvailability = _parseAvailability(_product['is_available']);

    final newAvailability = !currentAvailability;

    try {
      await ProductService.updateProduct(code, {
        'is_available': newAvailability,
      });

      if (!mounted) return;

      setState(() {
        _product['is_available'] = newAvailability;
      });

      _showSuccessToast(
        newAvailability ? 'Produk diaktifkan' : 'Produk dinonaktifkan',
      );
    } catch (e) {
      if (!mounted) return;

      _showErrorToast(friendlyErrorMessage(e));
    }
  }

  Future<void> _deleteProduct() async {
    final code = _product['code']?.toString();
    if (code == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Produk'),
        content: Text(
          'Are you sure you want to delete "${_product['name'] ?? 'this product'}"? '
          'Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          AppButtonBuilder(
            button: AppButtonBuilder.text(
              label: "Cancel",
              onPressed: () => Navigator.pop(context, false),
              size: AppButtonSize.sm,
            ),
          ),
          AppButtonBuilder(
            button: AppButtonBuilder.destructive(
              label: "Delete",
              onPressed: () => Navigator.pop(context, true),
              size: AppButtonSize.sm,
              width: 80,
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ProductService.deleteProduct(code);
      if (!mounted) return;

      _showSuccessToast('Produk dihapus');
      if (mounted) {
        context.pop(true);
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorToast(friendlyErrorMessage(e));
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

    final isAvailable = _parseAvailability(_product['is_available']);

    final infoRows = <(String, String)>[
      if (category.isNotEmpty) ('Category', category),
      if (unit.isNotEmpty) ('Unit', unit),
      ('Min. Order', minOrderLabel),
      ("Available Stock", stockLabel),
      ('Status', isAvailable ? "Available" : "Unavailable"),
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
                      child: AppButtonBuilder(
                        button: AppButton(
                          label: "Edit Product",
                          icon: Icons.edit_outlined,
                          onPressed: _navigateToEdit,
                          variant: AppButtonVariant.outline,
                          size: AppButtonSize.sm,
                          width: double.infinity,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButtonBuilder(
                        button: AppButton(
                          label: isAvailable ? "Deactivate" : "Activate",
                          icon: isAvailable
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          onPressed: _toggleAvailability,
                          variant: isAvailable
                              ? AppButtonVariant.destructiveOutline
                              : AppButtonVariant.outline,
                          size: AppButtonSize.sm,
                          width: double.infinity,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButtonBuilder(
                        button: AppButton(
                          label: "Delete",
                          icon: Icons.delete_outlined,
                          onPressed: _deleteProduct,
                          variant: AppButtonVariant.destructive,
                          size: AppButtonSize.sm,
                          width: double.infinity,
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
