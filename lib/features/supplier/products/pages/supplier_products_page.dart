import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/widgets/status/state_views.dart';
import 'package:suplain_application/api/services/product_service.dart';
import 'package:suplain_application/api/services/category_service.dart';
import 'package:suplain_application/api/services/product_units_service.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/routing/app_routes.dart';

class SupplierProductsPage extends StatefulWidget {
  const SupplierProductsPage({super.key});

  @override
  State<SupplierProductsPage> createState() => _SupplierProductsPageState();
}

class _SupplierProductsPageState extends State<SupplierProductsPage> {
  List<dynamic> myProducts = [];
  List<dynamic> categories = [];
  List<dynamic> productUnits = [];

  String? selectedCategoryId;
  String searchQuery = '';

  bool isLoading = true;
  String? errorMessage;

  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await Future.wait([
        _loadCategories(),
        _loadProductUnits(),
        _loadMyProducts(),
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

  Future<void> _loadCategories() async {
    try {
      final response = await CategoriesService.getAllCategories();

      if (!mounted) return;

      categories = parseListResponse(response);
    } catch (_) {
      categories = [];
    }
  }

  Future<void> _loadProductUnits() async {
    try {
      final response = await ProductunitsService.getAllProductUnits();

      if (!mounted) return;

      productUnits = parseListResponse(response);
    } catch (_) {
      productUnits = [];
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

  void _onCategorySelected(String? categoryId) {
    if (selectedCategoryId == categoryId) return;

    setState(() {
      selectedCategoryId = categoryId;
    });
  }

  void _onSearchChanged(String value) {
    setState(() {
      searchQuery = value;
    });
  }

  List<dynamic> _filteredProducts() {
    var products = myProducts;

    if (selectedCategoryId != null) {
      products = products
          .where(
            (product) =>
                product['category_id']?.toString() == selectedCategoryId,
          )
          .toList();
    }

    final query = searchQuery.trim().toLowerCase();

    if (query.isNotEmpty) {
      products = products.where((product) {
        final name = (product['name'] ?? '').toString().toLowerCase();
        final sku = (product['sku'] ?? '').toString().toLowerCase();

        return name.contains(query) || sku.contains(query);
      }).toList();
    }

    return products;
  }

  String _getCategoryName(dynamic categoryId) {
    for (final category in categories) {
      if (category['id']?.toString() == categoryId?.toString()) {
        return category['name']?.toString() ?? 'Tidak diketahui';
      }
    }

    return 'Tidak diketahui';
  }

  String _getUnitName(dynamic unitId) {
    for (final unit in productUnits) {
      if (unit['id']?.toString() == unitId?.toString()) {
        return unit['abbreviation']?.toString() ?? '';
      }
    }

    return '';
  }

  num _parseStock(dynamic value) {
    return num.tryParse(value?.toString() ?? '') ?? 0;
  }

  String _formatStock(num value) {
    return value % 1 == 0 ? value.toInt().toString() : value.toString();
  }

  Future<void> _navigateToCreateProduct() async {
    final result = await context.push<bool>('/products/create');

    if (result == true && mounted) {
      await _loadInitialData();
    }
  }

  Future<void> _navigateToEditProduct(dynamic product) async {
    final result = await context.push<bool>('/products/edit', extra: product);

    if (result == true && mounted) {
      await _loadInitialData();
    }
  }

  void _openProductDetail(dynamic product) {
    context.push(AppRoutes.productDetail, extra: product);
  }

  Future<void> _toggleAvailability(dynamic product) async {
    final code = product['code']?.toString();

    if (code == null) return;

    final currentAvailability = product['is_available'] ?? false;
    final newAvailability = !currentAvailability;

    try {
      await ProductService.updateProduct(code, {
        'is_available': newAvailability,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newAvailability ? 'Produk diaktifkan' : 'Produk dinonaktifkan',
          ),
          backgroundColor: AppStyle.success,
          behavior: SnackBarBehavior.floating,
        ),
      );

      await _loadInitialData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui: ${e.toString()}'),
          backgroundColor: AppStyle.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _deleteProduct(dynamic product) async {
    final code = product['code']?.toString();
    final name = product['name']?.toString() ?? 'this product';

    if (code == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text(
          'Produk "$name" akan dihapus dari katalog. '
          'Tindakan ini tidak dapat dibatalkan. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppStyle.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ProductService.deleteProduct(code);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$name deleted successfully'),
          backgroundColor: AppStyle.success,
          behavior: SnackBarBehavior.floating,
        ),
      );

      await _loadInitialData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus: ${e.toString()}'),
          backgroundColor: AppStyle.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildPageHeader() {
    final totalProducts = myProducts.length;

    final totalStock = myProducts.fold<num>(
      0,
      (total, product) => total + _parseStock(product['stock']),
    );

    final activeProducts = myProducts
        .where((product) => product['is_available'] == true)
        .length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppStyle.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppStyle.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kelola Katalog',
                      style: AppStyle.heading.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kelola produk dan ketersediaan stok.',
                      style: AppStyle.caption,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.inventory_2_outlined,
                color: AppStyle.primary,
                size: 25,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  icon: Icons.inventory_2_outlined,
                  label: 'Produk',
                  value: totalProducts.toString(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryItem(
                  icon: Icons.warehouse_outlined,
                  label: 'Total Stok',
                  value: _formatStock(totalStock),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryItem(
                  icon: Icons.check_circle_outline,
                  label: 'Aktif',
                  value: activeProducts.toString(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _navigateToCreateProduct,
              icon: const Icon(Icons.add, size: 19),
              label: const Text('Tambah Produk'),
              style: FilledButton.styleFrom(
                backgroundColor: AppStyle.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: AppStyle.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: AppStyle.primary),
          const SizedBox(height: 10),
          Text(
            value,
            style: AppStyle.heading.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppStyle.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: _onSearchChanged,
      style: AppStyle.body.copyWith(color: AppStyle.textPrimary),
      decoration: InputDecoration(
        hintText: 'Cari produk berdasarkan nama atau SKU...',
        hintStyle: AppStyle.caption,
        prefixIcon: const Icon(Icons.search, color: AppStyle.textSecondary),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  _onSearchChanged('');
                },
                icon: const Icon(Icons.clear, color: AppStyle.textSecondary),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppStyle.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppStyle.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppStyle.secondary),
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          String? id;
          String name;

          if (index == 0) {
            id = null;
            name = 'Semua';
          } else {
            id = categories[index - 1]['id'].toString();
            name = categories[index - 1]['name'].toString();
          }

          final isSelected = selectedCategoryId == id;

          return GestureDetector(
            onTap: () => _onCategorySelected(id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppStyle.primary : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppStyle.primary : AppStyle.border,
                ),
              ),
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : Colors.black87,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductGrid() {
    final displayedProducts = _filteredProducts();

    if (displayedProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: AppStyle.textSecondary.withAlpha(120),
            ),
            const SizedBox(height: 12),
            Text(
              searchQuery.isNotEmpty || selectedCategoryId != null
                  ? 'Tidak ada produk yang cocok dengan filter.'
                  : 'Belum ada produk. Tambahkan produk pertama Anda!',
              style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (searchQuery.isEmpty && selectedCategoryId == null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _navigateToCreateProduct,
                icon: const Icon(Icons.add),
                label: const Text('Tambah Produk'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppStyle.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: displayedProducts.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (context, index) {
            final product = displayedProducts[index];
            return _buildSupplierProductCard(product);
          },
        );
      },
    );
  }

  Widget _buildSupplierProductCard(dynamic product) {
    final name = (product['name'] ?? 'Produk tanpa nama').toString();
    final price = product['price'] ?? 0;
    final stock = _parseStock(product['stock']);
    final image = product['image_url'];

    final unit = _getUnitName(product['unit_id']);
    final category = _getCategoryName(product['category_id']);

    final isAvailable = product['is_available'] ?? false;
    final outOfStock = stock <= 0;

    return GestureDetector(
      onTap: () => _openProductDetail(product),
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppStyle.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (image != null && image.toString().isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: image.toString(),
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const SkeletonLoading(
                        height: double.infinity,
                        width: double.infinity,
                        borderRadius: 0,
                      ),
                      errorWidget: (context, url, error) =>
                          const _ImagePlaceholder(),
                    )
                  else
                    const _ImagePlaceholder(),

                  if (!isAvailable)
                    Container(
                      color: Colors.black.withAlpha(100),
                      alignment: Alignment.center,
                      child: const Text(
                        'UNAVAILABLE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (category.isNotEmpty) ...[
                    Text(
                      category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyle.caption.copyWith(
                        color: AppStyle.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],

                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyle.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isAvailable
                          ? AppStyle.textPrimary
                          : AppStyle.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    NumberFormat.rupiahFormat(price),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyle.body.copyWith(
                      color: AppStyle.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          outOfStock
                              ? 'Stok habis'
                              : 'Stok: ${_formatStock(stock)}${unit.isNotEmpty ? ' $unit' : ''}',
                          style: AppStyle.caption.copyWith(
                            color: outOfStock
                                ? AppStyle.error
                                : AppStyle.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      _buildActionMenu(product),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionMenu(dynamic product) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      tooltip: 'Aksi produk',
      iconSize: 20,
      child: const SizedBox(
        width: 28,
        height: 32,
        child: Icon(Icons.more_vert, color: AppStyle.textSecondary, size: 20),
      ),
      onSelected: (value) {
        switch (value) {
          case 'edit':
            _navigateToEditProduct(product);
            break;
          case 'toggle':
            _toggleAvailability(product);
            break;
          case 'delete':
            _deleteProduct(product);
            break;
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit_outlined, size: 20),
              SizedBox(width: 8),
              Text('Edit'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'toggle',
          child: Row(
            children: [
              Icon(
                product['is_available'] == true
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                product['is_available'] == true ? 'Nonaktifkan' : 'Aktifkan',
              ),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, size: 20, color: Colors.red),
              SizedBox(width: 8),
              Text('Hapus', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SkeletonLoading(
            height: 210,
            width: double.infinity,
            borderRadius: 20,
          ),
          const SizedBox(height: 20),
          const SkeletonLoading(
            height: 50,
            width: double.infinity,
            borderRadius: 14,
          ),
          const SizedBox(height: 16),
          const SkeletonLoading(
            height: 44,
            width: double.infinity,
            borderRadius: 12,
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              childAspectRatio: 0.62,
            ),
            itemBuilder: (context, index) {
              return const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SkeletonLoading(
                      height: double.infinity,
                      width: double.infinity,
                      borderRadius: 16,
                    ),
                  ),
                  SizedBox(height: 12),
                  SkeletonLoading(height: 14, width: double.infinity),
                  SizedBox(height: 8),
                  SkeletonLoading(height: 14, width: 100),
                  SizedBox(height: 10),
                  SkeletonLoading(height: 16, width: 80),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      body: RefreshIndicator(
        color: AppStyle.primary,
        onRefresh: _loadInitialData,
        child: isLoading
            ? _buildLoadingState()
            : errorMessage != null
            ? ErrorState(message: errorMessage!, onAction: _loadInitialData)
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPageHeader(),

                    const SizedBox(height: 22),

                    _buildSearchBar(),

                    const SizedBox(height: 16),

                    if (categories.isEmpty)
                      const SkeletonLoading(height: 44, borderRadius: 12)
                    else
                      _buildCategoryChips(),

                    const SizedBox(height: 20),

                    _buildProductGrid(),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(Icons.inventory_2_outlined, color: AppStyle.textSecondary),
    );
  }
}
