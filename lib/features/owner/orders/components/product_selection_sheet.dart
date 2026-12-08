import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';
import 'package:suplain_application/api/services/product_service.dart';
import 'package:suplain_application/api/services/category_service.dart';

/// A bottom-sheet widget that lets the owner browse and select products from
/// the supplier's catalog, set a quantity, and return the selection to the
/// caller via [Navigator.pop].
///
/// The caller pops it with:
/// ```dart
/// final result = await showModalBottomSheet<Map<String, dynamic>>(
///   context: context,
///   isScrollControlled: true,
///   useSafeArea: true,
///   backgroundColor: Colors.transparent,
///   builder: (_) => ProductSelectionSheet(supplierId: supplierId),
/// );
/// ```
///
/// [result] will be `{ 'product_code': 'PR-000001', 'quantity': 5.0 }` on
/// success, or `null` if the user dismissed the sheet without selecting.
class ProductSelectionSheet extends StatefulWidget {
  final String supplierId;

  const ProductSelectionSheet({super.key, required this.supplierId});

  @override
  State<ProductSelectionSheet> createState() => _ProductSelectionSheetState();
}

class _ProductSelectionSheetState extends State<ProductSelectionSheet> {
  List<dynamic> _products = [];
  List<dynamic> _categories = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _search = '';
  String? _selectedCategoryId;
  dynamic _selectedProduct;
  double _quantity = 1;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        ProductService.getProductsBySupplier(widget.supplierId),
        CategoriesService.getAllCategories(),
      ]);

      if (!mounted) return;

      setState(() {
        _products = parseListResponse(results[0]);
        _categories = parseListResponse(results[1]);
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat produk supplier.';
      });
    }
  }

  List<dynamic> get _filteredProducts {
    var list = _products;

    if (_selectedCategoryId != null) {
      list = list.where((p) {
        final catId = p is Map ? p['category_id']?.toString() : null;
        return catId == _selectedCategoryId;
      }).toList();
    }

    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((p) {
        if (p is! Map) return false;
        final name = (p['name'] ?? '').toString().toLowerCase();
        final code = (p['code'] ?? '').toString().toLowerCase();
        return name.contains(q) || code.contains(q);
      }).toList();
    }

    return list;
  }

  void _selectProduct(dynamic product) {
    if (product is! Map) return;
    final minOrder = parseNum(product['minimum_order_quantity']);
    _quantity = minOrder > 0 ? minOrder : 1;
    setState(() => _selectedProduct = product);
  }

  void _changeQuantity(double delta) {
    final product = _selectedProduct;
    if (product is! Map) return;
    final stock = parseNum(product['stock']);
    final minOrder = parseNum(product['minimum_order_quantity']);
    final floor = minOrder > 0 ? minOrder : 1.0;
    final capped = stock > 0 ? stock : double.infinity;
    setState(() => _quantity = (_quantity + delta).clamp(floor, capped));
  }

  void _confirmAdd() {
    final product = _selectedProduct;
    if (product is! Map) return;
    final code = product['code']?.toString();
    if (code == null || code.isEmpty) return;
    // Pop the bottom sheet with the selection result.
    Navigator.pop(context, <String, dynamic>{
      'product_code': code,
      'quantity': _quantity,
    });
  }

  String _getCategoryName(dynamic categoryId) {
    final id = categoryId?.toString();
    if (id == null) return '';
    for (final c in _categories) {
      if (c is Map && c['id']?.toString() == id) {
        return c['name']?.toString() ?? '';
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppStyle.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          _buildSearchAndFilter(),
          const Divider(height: 1, color: AppStyle.border),
          Expanded(
            child: _selectedProduct != null
                ? _buildProductDetail()
                : _buildProductList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppStyle.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(bottom: BorderSide(color: AppStyle.border)),
      ),
      child: Column(
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppStyle.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Pilih Produk', style: AppStyle.title),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                color: AppStyle.textSecondary,
                visualDensity: VisualDensity.compact,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppStyle.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppStyle.border),
            ),
            child: Row(
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 12),
                  child: Icon(
                    Icons.search,
                    size: 18,
                    color: AppStyle.textSecondary,
                  ),
                ),
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: InputDecoration(
                      hintText: 'Cari produk…',
                      hintStyle: AppStyle.caption.copyWith(
                        color: AppStyle.textSecondary,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 13,
                      ),
                    ),
                  ),
                ),
                if (_search.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: IconButton(
                      icon: const Icon(Icons.clear, size: 16),
                      color: AppStyle.textSecondary,
                      visualDensity: VisualDensity.compact,
                      onPressed: () => setState(() => _search = ''),
                    ),
                  ),
              ],
            ),
          ),
          if (_categories.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 32,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _categoryChip('Semua', null),
                  ..._categories.map((c) {
                    if (c is! Map) return const SizedBox.shrink();
                    final id = c['id']?.toString() ?? '';
                    final name = c['name']?.toString() ?? '';
                    return _categoryChip(name, id.isEmpty ? null : id);
                  }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _categoryChip(String label, String? categoryId) {
    final isSelected = _selectedCategoryId == categoryId;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _selectedCategoryId = categoryId),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? AppStyle.primary : AppStyle.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppStyle.primary : AppStyle.border,
            ),
          ),
          child: Text(
            label,
            style: AppStyle.caption.copyWith(
              color: isSelected ? AppStyle.white : AppStyle.textPrimary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductList() {
    if (_isLoading) {
      return Shimmer.fromColors(
        baseColor: AppStyle.mint,
        highlightColor: Colors.white,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: 4,
          itemBuilder: (_, i) => _ProductSkeleton(),
          shrinkWrap: true,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 40,
                color: AppStyle.error.withAlpha(100),
              ),
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadProducts,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppStyle.primary,
                  elevation: 0,
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final products = _filteredProducts;
    if (products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off,
                size: 40,
                color: AppStyle.textSecondary.withAlpha(60),
              ),
              const SizedBox(height: 10),
              Text(
                _search.isNotEmpty
                    ? 'Tidak ada hasil untuk "$_search"'
                    : 'Belum ada produk tersedia',
                style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: products.length,
      itemBuilder: (_, index) {
        final product = products[index];
        if (product is! Map) return const SizedBox.shrink();
        return _ProductCard(
          product: product,
          categoryName: _getCategoryName(product['category_id']),
          onTap: () => _selectProduct(product),
        );
      },
    );
  }

  Widget _buildProductDetail() {
    final product = _selectedProduct as Map;
    final name = (product['name'] ?? 'Produk').toString();
    final category = _getCategoryName(product['category_id']);
    final price = parseNum(product['price']);
    final stock = parseNum(product['stock']);
    final minOrder = parseNum(product['minimum_order_quantity']);
    final floor = minOrder > 0 ? minOrder : 1;
    final unit = product['unit_name']?.toString() ?? '';
    final subtotal = price * _quantity;
    final canDecrease = _quantity > floor;
    final canIncrease = stock > 0 ? _quantity < stock : true;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back row
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _selectedProduct = null),
                child: Icon(
                  Icons.arrow_back,
                  size: 18,
                  color: AppStyle.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Kembali ke daftar',
                style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Product summary card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppStyle.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppStyle.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (category.isNotEmpty)
                  Text(
                    category.toUpperCase(),
                    style: AppStyle.caption.copyWith(
                      color: AppStyle.secondary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                const SizedBox(height: 3),
                Text(
                  name,
                  style: AppStyle.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        NumberFormat.rupiahFormat(price),
                        style: AppStyle.heading.copyWith(
                          color: AppStyle.primary,
                          fontSize: 19,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (unit.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4, left: 4),
                        child: Text(
                          '/ $unit',
                          style: AppStyle.caption.copyWith(
                            color: AppStyle.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _detailTile(
                        'Stok',
                        NumberFormat.formatStock(stock),
                        stock <= 0,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _detailTile(
                        'Min. order',
                        NumberFormat.formatStock(floor),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Quantity section
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppStyle.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppStyle.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Subtotal', style: AppStyle.caption),
                        const SizedBox(height: 2),
                        Text(
                          NumberFormat.rupiahFormat(subtotal),
                          style: AppStyle.title.copyWith(
                            color: AppStyle.primary,
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${NumberFormat.formatStock(_quantity)} $unit'.trim(),
                      style: AppStyle.caption.copyWith(
                        color: AppStyle.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _stepperButton(
                      Icons.remove,
                      canDecrease,
                      () => _changeQuantity(-1),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          NumberFormat.formatStock(_quantity),
                          style: AppStyle.heading.copyWith(fontSize: 20),
                        ),
                        if (unit.isNotEmpty)
                          Text(
                            unit,
                            style: AppStyle.caption.copyWith(
                              color: AppStyle.textSecondary,
                            ),
                          ),
                      ],
                    ),
                    _stepperButton(
                      Icons.add,
                      canIncrease,
                      () => _changeQuantity(1),
                    ),
                  ],
                ),
                if (stock > 0 && _quantity >= stock)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Maksimal stok: ${NumberFormat.formatStock(stock)} $unit'
                          .trim(),
                      style: AppStyle.caption.copyWith(
                        color: AppStyle.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Confirm button
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _confirmAdd,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppStyle.primary,
                foregroundColor: AppStyle.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Tambah ke Pesanan',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailTile(String label, String value, [bool isWarning = false]) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: isWarning
            ? AppStyle.error.withAlpha(20)
            : AppStyle.mint.withAlpha(40),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppStyle.caption.copyWith(
              color: AppStyle.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            value,
            style: AppStyle.body.copyWith(
              fontWeight: FontWeight.w700,
              color: isWarning ? AppStyle.error : AppStyle.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _stepperButton(IconData icon, bool enabled, VoidCallback onPressed) {
    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: enabled ? AppStyle.primary : AppStyle.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: enabled ? AppStyle.primary : AppStyle.border,
          ),
        ),
        child: Icon(
          icon,
          color: enabled ? AppStyle.white : AppStyle.textSecondary,
          size: 19,
        ),
      ),
    );
  }
}

// ── Product Card ──────────────────────────────────────────────────────────────

class _ProductCard extends StatelessWidget {
  final Map<dynamic, dynamic> product;
  final String categoryName;
  final VoidCallback onTap;

  const _ProductCard({
    required this.product,
    required this.categoryName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final name = (product['name'] ?? 'Produk').toString();
    final price = parseNum(product['price']);
    final stock = parseNum(product['stock']);
    final minOrder = parseNum(product['minimum_order_quantity']);
    final imageUrl = product['image_url']?.toString() ?? '';
    final unit = product['unit_name']?.toString() ?? '';
    final isAvailable = stock > 0 && stock >= minOrder;

    return GestureDetector(
      onTap: isAvailable ? onTap : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: AppStyle.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: isAvailable
                ? AppStyle.border
                : AppStyle.border.withAlpha(100),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppStyle.mint.withAlpha(80),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        width: 52,
                        height: 52,
                        placeholder: (context, url) => Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppStyle.primary,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Icon(
                          Icons.storefront_outlined,
                          color: isAvailable
                              ? AppStyle.primary
                              : AppStyle.textSecondary.withAlpha(100),
                          size: 22,
                        ),
                      )
                    : Icon(
                        Icons.storefront_outlined,
                        color: isAvailable
                            ? AppStyle.primary
                            : AppStyle.textSecondary.withAlpha(100),
                        size: 22,
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (categoryName.isNotEmpty)
                    Text(
                      categoryName,
                      style: AppStyle.caption.copyWith(
                        color: AppStyle.secondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 1),
                  Text(
                    name,
                    style: AppStyle.body.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isAvailable
                        ? 'Stok ${NumberFormat.formatStock(stock)}${unit.isNotEmpty ? ' $unit' : ''}'
                        : 'Stok habis',
                    style: AppStyle.caption.copyWith(
                      color: isAvailable
                          ? AppStyle.textSecondary
                          : AppStyle.error,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                NumberFormat.rupiahFormat(price),
                style: AppStyle.body.copyWith(
                  color: AppStyle.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Skeleton ──────────────────────────────────────────────────────────────────

class _ProductSkeleton extends StatelessWidget {
  const _ProductSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: AppStyle.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppStyle.border.withAlpha(100)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 11),
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppStyle.mint.withAlpha(80),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 11,
                    width: 110,
                    decoration: BoxDecoration(
                      color: AppStyle.border.withAlpha(80),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    height: 9,
                    width: 70,
                    decoration: BoxDecoration(
                      color: AppStyle.border.withAlpha(50),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 11),
        ],
      ),
    );
  }
}
