import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/widgets/navigation/app_bar.dart';
import 'package:suplain_application/core/widgets/inputs/app_text_field.dart';
import 'package:suplain_application/core/widgets/inputs/section_widgets.dart';
import 'package:suplain_application/core/widgets/status/state_views.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart';
import 'package:suplain_application/api/services/product_service.dart';
import 'package:suplain_application/api/services/product_stock_movement_service.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';

class SupplierInventoryPage extends StatefulWidget {
  const SupplierInventoryPage({super.key});

  @override
  State<SupplierInventoryPage> createState() => _SupplierInventoryPageState();
}

class _SupplierInventoryPageState extends State<SupplierInventoryPage> {
  List<dynamic> myProducts = [];
  List<dynamic> stockMovements = [];
  String? selectedProductCode;
  bool isLoading = true;
  bool isLoadingMovements = false;
  String? errorMessage;

  final _stockController = TextEditingController();
  String? _editingProductName;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await Future.wait([_loadMyProducts(), _loadStockMovements()]);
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

  Future<void> _loadMyProducts() async {
    try {
      final response = await ProductService.getMyProducts();
      if (!mounted) return;
      myProducts = parseListResponse(response);
    } catch (_) {
      myProducts = [];
    }
  }

  Future<void> _loadStockMovements() async {
    try {
      final response = await ProductStockMovementService.getStockMovements();
      if (!mounted) return;

      if (response is Map &&
          response['success'] == true &&
          response['data'] is List) {
        stockMovements = response['data'];
      } else if (response is List) {
        stockMovements = response;
      }
    } catch (_) {
      stockMovements = [];
    }
  }

  List<dynamic> _getFilteredMovements() {
    if (selectedProductCode == null) return stockMovements;
    return stockMovements
        .where((m) => m['product_code']?.toString() == selectedProductCode)
        .toList();
  }

  int _getTotalStock() {
    return myProducts.fold<int>(0, (sum, p) => sum + parseInt(p['stock']));
  }

  int _getLowStockCount() {
    return myProducts.where((p) {
      final stock = parseNum(p['stock']);
      final moq = parseNum(p['minimum_order_quantity']);
      return stock > 0 && stock <= moq * 2;
    }).length;
  }

  int _getOutOfStockCount() {
    return myProducts.where((p) => parseInt(p['stock']) == 0).length;
  }

  void _showUpdateStockDialog(dynamic product) {
    final code = product['code']?.toString();
    final name = product['name']?.toString() ?? 'Tidak diketahui';
    final currentStock = parseInt(product['stock']);

    if (code == null) return;

    _stockController.text = currentStock.toString();
    _editingProductName = name;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update Stok: $name'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Stok Saat Ini: ${NumberFormat.formatStock(currentStock)}'),
            const SizedBox(height: 16),
            AppTextField(
              controller: _stockController,
              label: 'Stok Baru',
              hintText: 'Masukkan jumlah stok',
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                final n = int.tryParse(v);
                if (n == null || n < 0) return 'Angka tidak valid';
                return null;
              },
            ),
          ],
        ),
        actions: [
          AppButtonBuilder(
            button: AppButtonBuilder.text(
              label: 'Batal',
              onPressed: () {
                _editingProductName = null;
                Navigator.pop(context);
              },
              size: AppButtonSize.sm,
            ),
          ),
          AppButtonBuilder(
            button: AppButtonBuilder.primary(
              label: 'Update',
              onPressed: () => _updateStock(code),
              size: AppButtonSize.sm,
              width: 100,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateStock(String code) async {
    final newStock = parseInt(_stockController.text);

    Navigator.pop(context);

    try {
      await ProductService.updateProductStock(code, {'stock': newStock});

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Stok untuk $_editingProductName diperbarui menjadi ${NumberFormat.formatStock(newStock)}',
          ),
          backgroundColor: AppStyle.success,
          behavior: SnackBarBehavior.floating,
        ),
      );

      _loadInitialData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui stok: ${e.toString()}'),
          backgroundColor: AppStyle.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      _editingProductName = null;
    }
  }

  String _getMovementTypeLabel(dynamic type) {
    switch (type?.toString()) {
      case 'in':
        return 'Masuk';
      case 'out':
        return 'Keluar';
      case 'adjustment':
        return 'Penyesuaian';
      default:
        return type?.toString() ?? '-';
    }
  }

  Color _getMovementTypeColor(dynamic type) {
    switch (type?.toString()) {
      case 'in':
        return AppStyle.statusAvailable;
      case 'out':
        return AppStyle.statusOutOfStock;
      case 'adjustment':
        return AppStyle.statusLowStock;
      default:
        return AppStyle.textSecondary;
    }
  }

  String _formatDate(dynamic dateStr) {
    if (dateStr == null) return '-';
    try {
      final date = DateTime.parse(dateStr.toString());
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return dateStr.toString();
    }
  }

  Widget _buildStatCards() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildStatCard(
          'Total Stok',
          NumberFormat.formatStock(_getTotalStock()),
          Icons.inventory_2_outlined,
          AppStyle.primary,
        ),
        _buildStatCard(
          'Produk Aktif',
          myProducts.where((p) => p['is_available'] == true).length.toString(),
          Icons.check_circle_outline,
          AppStyle.statusCompleted,
        ),
        _buildStatCard(
          'Stok Menipis',
          _getLowStockCount().toString(),
          Icons.warning_amber_rounded,
          AppStyle.statusLowStock,
        ),
        _buildStatCard(
          'Stok Habis',
          _getOutOfStockCount().toString(),
          Icons.remove_circle_outline,
          AppStyle.statusOutOfStock,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 140, maxWidth: 180),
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
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withAlpha(15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    value,
                    style: AppStyle.title.copyWith(
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductStockList() {
    if (myProducts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text('Belum ada produk', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: myProducts.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final product = myProducts[index];
        final stock = parseNum(product['stock']);
        final moq = parseNum(product['minimum_order_quantity']);
        final isAvailable = product['is_available'] ?? false;
        final isLowStock = stock > 0 && stock <= moq * 2;
        final isOutOfStock = stock == 0;

        Color statusColor;
        String statusLabel;
        if (isOutOfStock) {
          statusColor = AppStyle.statusOutOfStock;
          statusLabel = 'Stok Habis';
        } else if (isLowStock) {
          statusColor = AppStyle.statusLowStock;
          statusLabel = 'Stok Menipis';
        } else {
          statusColor = AppStyle.statusAvailable;
          statusLabel = 'Normal';
        }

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
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product['name']?.toString() ?? 'Tidak diketahui',
                          style: AppStyle.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (product['sku']?.toString().isNotEmpty == true)
                          Text(
                            'SKU: ${product['sku']}',
                            style: AppStyle.caption.copyWith(
                              color: AppStyle.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(15),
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
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildStockInfo(
                      'Stok Tersedia',
                      NumberFormat.formatStock(stock),
                      Icons.inventory_outlined,
                    ),
                  ),
                  Expanded(
                    child: _buildStockInfo(
                      'MOQ',
                      NumberFormat.formatStock(moq),
                      Icons.shopping_cart_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (isAvailable)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppStyle.statusAvailableBg,
                        borderRadius: BorderRadius.circular(AppStyle.radiusXs),
                        border: Border.all(color: AppStyle.statusAvailable.withAlpha(50)),
                      ),
                      child: Text(
                        'Tersedia',
                        style: AppStyle.caption.copyWith(
                          color: AppStyle.statusAvailable,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppStyle.statusCancelledBg,
                        borderRadius: BorderRadius.circular(AppStyle.radiusXs),
                        border: Border.all(color: AppStyle.statusCancelled.withAlpha(50)),
                      ),
                      child: Text(
                        'Tidak Tersedia',
                        style: AppStyle.caption.copyWith(
                          color: AppStyle.statusCancelled,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const Spacer(),
                  AppButtonBuilder(
                    button: AppButtonBuilder.outline(
                      label: 'Update Stok',
                      onPressed: () => _showUpdateStockDialog(product),
                      icon: Icons.edit_outlined,
                      size: AppButtonSize.sm,
                      width: 130,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStockInfo(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: AppStyle.textSecondary),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(value, style: AppStyle.body.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildStockMovementsSection() {
    final movements = _getFilteredMovements();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Riwayat Stok', style: AppStyle.title),
            if (myProducts.isNotEmpty)
              DropdownButton<String>(
                value: selectedProductCode,
                hint: const Text('Semua Produk'),
                items: [
                  const DropdownMenuItem(
                    value: '',
                    child: Text('Semua Produk'),
                  ),
                  ...myProducts.map(
                    (p) => DropdownMenuItem(
                      value: p['code']?.toString(),
                      child: Text(p['name']?.toString() ?? ''),
                    ),
                  ),
                ],
                onChanged: (value) => setState(
                  () => selectedProductCode = value?.isEmpty == true
                      ? null
                      : value,
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (isLoadingMovements)
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _buildMovementSkeleton(),
          )
        else if (movements.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppStyle.border),
            ),
            child: const Center(
              child: Column(
                children: [
                  Icon(Icons.history, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada riwayat stok',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: movements.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final m = movements[index];
              return _buildMovementCard(m);
            },
          ),
      ],
    );
  }

  Widget _buildMovementSkeleton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppStyle.border),
      ),
      child: Row(
        children: [
          const SkeletonLoading(width: 40, height: 40, borderRadius: 8),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLoading(width: 150, height: 14),
                const SizedBox(height: 8),
                const SkeletonLoading(width: 200, height: 12),
              ],
            ),
          ),
          const SkeletonLoading(width: 80, height: 24, borderRadius: 8),
        ],
      ),
    );
  }

  Widget _buildMovementCard(dynamic m) {
    final productName =
        m['product_name']?.toString() ??
        m['product_code']?.toString() ??
        'Tidak diketahui';
    final type = _getMovementTypeLabel(m['movement_type']);
    final typeColor = _getMovementTypeColor(m['movement_type']);
    final quantity = parseNum(m['quantity']);
    final date = _formatDate(m['created_at']);
    final reference =
        m['reference_type']?.toString() ?? m['notes']?.toString() ?? '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppStyle.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: typeColor.withAlpha(15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: typeColor.withAlpha(50)),
                ),
                child: Text(
                  type,
                  style: AppStyle.caption.copyWith(
                    color: typeColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  productName,
                  style: AppStyle.body.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${quantity > 0 ? '+' : ''}${NumberFormat.formatStock(quantity)}',
                style: AppStyle.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: quantity > 0 ? AppStyle.statusAvailable : AppStyle.statusOutOfStock,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: AppStyle.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                date,
                style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
              ),
              if (reference.isNotEmpty) ...[
                const SizedBox(width: 16),
                Icon(
                  Icons.receipt_outlined,
                  size: 14,
                  color: AppStyle.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    reference,
                    style: AppStyle.caption.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(
              4,
              (index) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index < 3 ? 12 : 0),
                  child: const SkeletonLoading(height: 100, borderRadius: 16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildProductStockSkeleton(),
          const SizedBox(height: 24),
          _buildMovementSkeleton(),
          const SizedBox(height: 12),
          _buildMovementSkeleton(),
          const SizedBox(height: 12),
          _buildMovementSkeleton(),
        ],
      ),
    );
  }

  Widget _buildProductStockSkeleton() {
    return ListView.separated(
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
                children: [
                  const SkeletonLoading(width: 150, height: 20),
                  const Spacer(),
                  SkeletonLoading(width: 80, height: 24, borderRadius: 8),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildStockInfoSkeleton()),
                  Expanded(child: _buildStockInfoSkeleton()),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SkeletonLoading(width: 80, height: 24, borderRadius: 6),
                  const Spacer(),
                  SkeletonLoading(width: 120, height: 36, borderRadius: 8),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStockInfoSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SkeletonLoading(width: 14, height: 14, borderRadius: 7),
            const SizedBox(width: 4),
            SkeletonLoading(width: 80, height: 12),
          ],
        ),
        const SizedBox(height: 2),
        SkeletonLoading(width: 60, height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: const Appbar(logout: false, title: 'Inventaris'),
      body: RefreshIndicator(
        color: AppStyle.primary,
        onRefresh: _loadInitialData,
        child: isLoading
            ? _buildLoadingState()
            : errorMessage != null
            ? ErrorState(message: errorMessage!, onAction: _loadInitialData)
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Inventaris', style: AppStyle.heading),
                    const SizedBox(height: 8),
                    Text(
                      'Kelola stok dan riwayat pergerakan produk.',
                      style: AppStyle.caption,
                    ),
                    const SizedBox(height: 24),

                    _buildStatCards(),
                    const SizedBox(height: 24),

                    AppSectionHeader(title: 'Daftar Stok Produk'),
                    const SizedBox(height: 16),

                    _buildProductStockList(),
                    const SizedBox(height: 24),

                    AppSectionHeader(title: 'Riwayat Pergerakan Stok'),
                    const SizedBox(height: 16),

                    _buildStockMovementsSection(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
      ),
    );
  }
}
