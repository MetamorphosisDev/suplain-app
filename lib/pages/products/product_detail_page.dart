import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../styles/style.dart';

import '../../components/app_bar.dart';
import '../../components/skeleton_loading.dart';
import '../../components/toast_notification.dart';

import '../../utils/formatter_number.dart';

import '../../api/services/category_service.dart';
import '../../api/services/product_units_service.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late dynamic _product;

  // Lookups
  List<dynamic> categories = [];
  List<dynamic> productUnits = [];
  bool isLoadingLookups = true;

  // Quantity
  int _quantity = 1;

  @override
  void initState() {
    super.initState();

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args.isNotEmpty) {
      _product = args;
    } else {
      // No product passed; fall back to the code/id in arguments.
      _product = <String, dynamic>{
        'code': args?.toString(),
        'id': args?.toString(),
      };
    }

    _quantity = _parseInt(_product['minimum_order_quantity']);

    loadLookups();
  }

  // Load category + unit lookups (for names).
  Future<void> loadLookups() async {
    try {
      final categoryResponse = await CategoriesService.getAllCategories();
      final unitResponse = await ProductunitsService.getAllProductUnits();

      if (!mounted) return;

      setState(() {
        categories = _asList(categoryResponse);
        productUnits = _asList(unitResponse);
      });
    } catch (error) {
      // Ignore; lookups simply stay empty.
    } finally {
      if (mounted) {
        setState(() => isLoadingLookups = false);
      }
    }
  }

  // Helper: unwrap API response into a list.
  List<dynamic> _asList(dynamic response) {
    if (response is List) return response;
    if (response is Map) return (response['data'] ?? []) as List<dynamic>;
    return <dynamic>[];
  }

  int _parseInt(dynamic value) {
    final parsed = int.tryParse(value.toString());
    return parsed ?? 1;
  }

  // Look up category name.
  String _getCategoryName() {
    final categoryId = _product['category_id'];
    for (final category in categories) {
      if (category['id'].toString() == categoryId.toString()) {
        return category['name'] ?? 'Unknown category';
      }
    }
    return categoryId?.toString().isNotEmpty == true
        ? 'Unknown category'
        : 'Uncategorized';
  }

  // Look up unit abbreviation.
  String _getUnitName() {
    final unitId = _product['unit_id'];
    for (final unit in productUnits) {
      if (unit['id'].toString() == unitId.toString()) {
        return unit['abbreviation'].toString();
      }
    }
    return '';
  }

  // Compute the subtotal for the selected quantity.
  double _subtotal() {
    final price = double.tryParse((_product['price'] ?? 0).toString()) ?? 0;
    return price * _quantity;
  }

  // Change quantity within minimum order and stock limits.
  void _changeQuantity(int delta) {
    final stock = _parseInt(_product['stock']);
    final minOrder = _parseInt(_product['minimum_order_quantity']);
    final maxQuantity = stock > 0 ? stock : 9999;
    final minQuantity = minOrder > 0 ? minOrder : 1;

    int next = _quantity + delta;
    next = next.clamp(minQuantity, maxQuantity);

    if (next != _quantity) {
      setState(() {
        _quantity = next;
      });
    } else if (delta > 0 && next == _quantity) {
      CustomToast.show(
        context,
        message: 'Only $maxQuantity available in stock.',
        icon: Icons.info_outline,
        color: AppStyle.accent,
      );
    } else if (delta < 0 && next == _quantity) {
      CustomToast.show(
        context,
        message: 'Minimum order is $minQuantity.',
        icon: Icons.info_outline,
        color: AppStyle.accent,
      );
    }
  }

  // Product image widget
  Widget _buildImage() {
    final image = _product['image_url'];

    if (image != null && image.toString().isNotEmpty) {
      return AspectRatio(
        aspectRatio: 4 / 3,
        child: CachedNetworkImage(
          imageUrl: image.toString(),
          fit: BoxFit.cover,
          width: double.infinity,
          placeholder: (context, url) =>
              SkeletonLoading(height: 300, width: double.infinity),
          errorWidget: (context, url, error) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.image_not_supported_outlined,
                  size: 48,
                  color: AppStyle.textSecondary,
                ),
                SizedBox(height: 8),
                Text(
                  'Image unavailable',
                  style: AppStyle.caption.copyWith(
                    color: AppStyle.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: AppStyle.textSecondary,
            ),
            const SizedBox(height: 8),
            Text(
              'No image',
              style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  // An information row (label + value)
  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppStyle.body.copyWith(color: AppStyle.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  // Quantity stepper
  Widget _buildQuantityStepper() {
    final minOrder = _parseInt(_product['minimum_order_quantity']);
    final stockInt = _parseInt(_product['stock']);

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
              Text('Quantity', style: AppStyle.title),
              Text(
                NumberFormat.rupiahFormat(_subtotal()),
                style: AppStyle.body.copyWith(
                  color: AppStyle.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Minus
              _quantityButton(
                icon: Icons.remove,
                enabled: _quantity > 1,
                onPressed: () => _changeQuantity(-1),
              ),

              // Value
              Text(
                '$_quantity',
                style: AppStyle.title.copyWith(color: AppStyle.primary),
              ),

              // Plus
              _quantityButton(
                icon: Icons.add,
                enabled: stockInt > 0 ? _quantity < stockInt : false,
                onPressed: () => _changeQuantity(1),
              ),
            ],
          ),

          if (minOrder > 1 || stockInt > 0) ...[
            const SizedBox(height: 10),
            Text(
              minOrder > 1 ? 'Minimum order: $minOrder' : 'No minimum order',
              style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
            ),
            const SizedBox(height: 4),
            if (stockInt > 0)
              Text(
                'Available stock: '
                '${NumberFormat.formatStock(_product['stock'])} '
                '${_getUnitName()}',
                style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
              ),
          ],
        ],
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: enabled ? AppStyle.primary : AppStyle.border,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: enabled ? Colors.white : AppStyle.textSecondary,
          size: 20,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = _product['name'] ?? 'Product';
    final price = _product['price'] ?? 0;
    final stock = _product['stock'] ?? 0;
    final description = _product['description'] ?? '';
    final supplier =
        _product['supplier_name'] ??
        _product['business_name'] ??
        _product['owner_name'];
    final unit = _getUnitName();

    return Scaffold(
      backgroundColor: AppStyle.background,

      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(56),
        child: Appbar(showBack: true),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product image
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: _buildImage(),
              ),

              const SizedBox(height: 20),

              // Category + name
              Text(
                _getCategoryName(),
                style: AppStyle.caption.copyWith(
                  color: AppStyle.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(name.toString(), style: AppStyle.heading),

              const SizedBox(height: 16),

              // Price + unit
              Row(
                children: [
                  Text(
                    NumberFormat.rupiahFormat(price),
                    style: AppStyle.title.copyWith(color: AppStyle.primary),
                  ),
                  if (unit.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      '/ $unit',
                      style: AppStyle.body.copyWith(
                        color: AppStyle.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 20),

              // Description
              if (description.toString().isNotEmpty) ...[
                Text('Description', style: AppStyle.title),
                const SizedBox(height: 8),
                Text(
                  description.toString(),
                  style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
                ),
                const SizedBox(height: 20),
              ],

              // Details
              Text('Details', style: AppStyle.title),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppStyle.border),
                ),
                child: Column(
                  children: [
                    _infoRow(
                      'Available stock',
                      NumberFormat.formatStock(stock) +
                          (unit.isNotEmpty ? ' $unit' : ''),
                    ),
                    _infoRow(
                      'Minimum order',
                      _parseInt(_product['minimum_order_quantity']).toString(),
                    ),
                    if (supplier != null)
                      _infoRow('Supplier', supplier.toString()),
                    if (_product['supplier_rating'] != null)
                      _infoRow(
                        'Supplier rating',
                        '${_product['supplier_rating']}/5',
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Quantity selection
              Text('Order quantity', style: AppStyle.title),
              const SizedBox(height: 8),
              _buildQuantityStepper(),

              const SizedBox(height: 24),

              // Purchase button — prepared as a future entry point.
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    CustomToast.show(
                      context,
                      message: 'Ordering is coming soon. This is a preview.',
                      icon: Icons.hourglass_empty,
                      color: AppStyle.accent,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppStyle.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Proceed to Order — ${NumberFormat.rupiahFormat(_subtotal())}',
                    style: AppStyle.body.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
