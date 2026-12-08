import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/widgets/navigation/app_bar.dart';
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
  String? errorMessage;
  String? _editingProductName;

  bool isLoading = true;
  bool isLoadingMovements = false;
  bool _isUpdatingStock = false;

  final TextEditingController _stockController = TextEditingController();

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

  // ============================================================
  // DATA
  // ============================================================

  Future<void> _loadInitialData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await Future.wait([_loadMyProducts(), _loadStockMovements()]);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = friendlyErrorMessage(e);
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  double _getProductStock(dynamic product) {
    final rawStock = product['stock'];

    if (rawStock == null) return 0;
    if (rawStock is num) return rawStock.toDouble();

    final normalized = rawStock.toString().trim().replaceAll(',', '.');

    return double.tryParse(normalized) ?? 0;
  }

  double _parseStockInput(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    return double.tryParse(normalized) ?? double.nan;
  }

  Future<void> _loadMyProducts() async {
    try {
      final response = await ProductService.getMyProducts();

      if (!mounted) return;

      myProducts = parseListResponse(response);

      if (selectedProductCode != null &&
          !myProducts.any(
            (p) => p['code']?.toString() == selectedProductCode,
          )) {
        selectedProductCode = null;
      }
    } catch (_) {
      myProducts = [];
    }
  }

  Future<void> _loadStockMovements() async {
    if (mounted) {
      setState(() => isLoadingMovements = true);
    }

    try {
      final response = await ProductStockMovementService.getStockMovements();

      if (!mounted) return;

      if (response is Map &&
          response['success'] == true &&
          response['data'] is List) {
        stockMovements = response['data'];
      } else if (response is List) {
        stockMovements = response;
      } else {
        stockMovements = [];
      }
    } catch (_) {
      stockMovements = [];
    } finally {
      if (mounted) {
        setState(() => isLoadingMovements = false);
      }
    }
  }

  List<dynamic> _getFilteredMovements() {
    if (selectedProductCode == null) {
      return stockMovements;
    }

    return stockMovements
        .where((m) => m['product_code']?.toString() == selectedProductCode)
        .toList();
  }

  // ============================================================
  // STOCK STATISTICS
  // ============================================================

  double _getTotalStock() {
    return myProducts.fold<double>(
      0,
      (sum, product) => sum + _getProductStock(product),
    );
  }

  int _getLowStockCount() {
    return myProducts.where((product) {
      final stock = _getProductStock(product);
      final moq = parseNum(product['minimum_order_quantity']);

      return stock > 0 && stock <= moq * 2;
    }).length;
  }

  int _getOutOfStockCount() {
    return myProducts.where((product) => _getProductStock(product) <= 0).length;
  }

  int _getActiveProductCount() {
    return myProducts.where((product) {
      return product['is_available'] == true;
    }).length;
  }

  // ============================================================
  // UPDATE STOCK DIALOG
  // ============================================================

  void _showUpdateStockDialog(dynamic product) {
    final code = product['code']?.toString();
    final name = product['name']?.toString() ?? 'Tidak diketahui';
    final currentStock = _getProductStock(product);

    if (code == null || code.isEmpty) return;

    _stockController.text = NumberFormat.formatStock(currentStock);
    _editingProductName = name;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Update Stok', style: AppStyle.title),
                  const SizedBox(height: 6),
                  Text(
                    name,
                    style: AppStyle.body.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Stok Saat Ini',
                    style: AppStyle.caption.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    NumberFormat.formatStock(currentStock),
                    style: AppStyle.title.copyWith(fontWeight: FontWeight.w700),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'Stok Baru',
                    style: AppStyle.caption.copyWith(
                      color: AppStyle.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),

                  TextFormField(
                    controller: _stockController,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Masukkan jumlah stok',
                      filled: true,
                      fillColor: AppStyle.background,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppStyle.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppStyle.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppStyle.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: AppButtonBuilder(
                          button: AppButtonBuilder.text(
                            label: 'Batal',
                            onPressed: _isUpdatingStock
                                ? null
                                : () {
                                    _editingProductName = null;
                                    Navigator.of(dialogContext).pop();
                                  },
                            size: AppButtonSize.sm,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButtonBuilder(
                          button: AppButtonBuilder.primary(
                            label: 'Update',
                            onPressed: _isUpdatingStock
                                ? null
                                : () => _updateStock(code, dialogContext),
                            size: AppButtonSize.sm,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).then((_) {
      _editingProductName = null;
    });
  }

  Future<void> _updateStock(String code, BuildContext dialogContext) async {
    final input = _stockController.text.trim();
    final newStock = _parseStockInput(input);

    if (input.isEmpty || !newStock.isFinite || newStock < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan jumlah stok yang valid.')),
      );
      return;
    }

    final productName = _editingProductName ?? 'Produk';

    setState(() => _isUpdatingStock = true);

    try {
      await ProductService.updateProductStock(code, {'stock': newStock});

      if (!mounted) return;

      _isUpdatingStock = false;

      if (dialogContext.mounted) {
        Navigator.of(dialogContext).pop();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Stok $productName diperbarui menjadi '
            '${NumberFormat.formatStock(newStock)}',
          ),
          backgroundColor: AppStyle.success,
          behavior: SnackBarBehavior.floating,
        ),
      );

      await _loadInitialData();
    } catch (e) {
      if (!mounted) return;

      setState(() => _isUpdatingStock = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(friendlyErrorMessage(e)),
          backgroundColor: AppStyle.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ============================================================
  // MOVEMENT HELPERS
  // ============================================================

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
      final date = DateTime.parse(dateStr.toString()).toLocal();

      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year} '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return dateStr.toString();
    }
  }

  // ============================================================
  // STAT CARDS
  // ============================================================

  Widget _buildStatCards() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 760 ? 4 : 2;

        final cardWidth =
            (constraints.maxWidth - (12 * (columns - 1))) / columns;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: cardWidth,
              child: _buildStatCard(
                'Total Stok',
                NumberFormat.formatStock(_getTotalStock()),
                Icons.inventory_2_outlined,
                AppStyle.primary,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildStatCard(
                'Produk Aktif',
                _getActiveProductCount().toString(),
                Icons.check_circle_outline,
                AppStyle.statusCompleted,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildStatCard(
                'Stok Menipis',
                _getLowStockCount().toString(),
                Icons.warning_amber_rounded,
                AppStyle.statusLowStock,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildStatCard(
                'Stok Habis',
                _getOutOfStockCount().toString(),
                Icons.remove_circle_outline,
                AppStyle.statusOutOfStock,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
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
          const SizedBox(height: 10),
          Text(
            label,
            style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PRODUCT STOCK LIST
  // ============================================================

  Widget _buildProductStockList() {
    if (myProducts.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppStyle.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: AppStyle.textTertiary,
            ),
            const SizedBox(height: 12),
            Text(
              'Belum ada produk',
              style: AppStyle.bodyMd.copyWith(color: AppStyle.textTertiary),
            ),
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

        final stock = _getProductStock(product);
        final moq = parseNum(product['minimum_order_quantity']);

        final isAvailable = product['is_available'] == true;
        final isLowStock = stock > 0 && stock <= moq * 2;
        final isOutOfStock = stock <= 0;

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
                crossAxisAlignment: CrossAxisAlignment.start,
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
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (product['sku']?.toString().isNotEmpty == true)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'SKU: ${product['sku']}',
                              style: AppStyle.caption.copyWith(
                                color: AppStyle.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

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

              const SizedBox(height: 16),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  _buildAvailabilityBadge(isAvailable),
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

  Widget _buildAvailabilityBadge(bool isAvailable) {
    final color = isAvailable
        ? AppStyle.statusAvailable
        : AppStyle.statusCancelled;

    final background = isAvailable
        ? AppStyle.statusAvailableBg
        : AppStyle.statusCancelledBg;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppStyle.radiusXs),
        border: Border.all(color: color.withAlpha(50)),
      ),
      child: Text(
        isAvailable ? 'Tersedia' : 'Tidak Tersedia',
        style: AppStyle.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildStockInfo(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: AppStyle.textSecondary),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: AppStyle.body.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }

  // ============================================================
  // STOCK MOVEMENTS
  // ============================================================

  Widget _buildStockMovementsSection() {
    final movements = _getFilteredMovements();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Riwayat Stok', style: AppStyle.title)),
            if (myProducts.isNotEmpty)
              SizedBox(
                width: 155,
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: selectedProductCode ?? '',
                  hint: const Text(
                    'Semua Produk',
                    overflow: TextOverflow.ellipsis,
                  ),
                  items: [
                    const DropdownMenuItem<String>(
                      value: '',
                      child: Text('Semua Produk'),
                    ),
                    ...myProducts.map(
                      (product) => DropdownMenuItem<String>(
                        value: product['code']?.toString() ?? '',
                        child: Text(
                          product['name']?.toString() ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedProductCode = value == null || value.isEmpty
                          ? null
                          : value;
                    });
                  },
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
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppStyle.border),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.history,
                  size: 44,
                  color: AppStyle.textTertiary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Belum ada riwayat stok',
                  style: AppStyle.bodyMd.copyWith(color: AppStyle.textTertiary),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: movements.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _buildMovementCard(movements[index]);
            },
          ),
      ],
    );
  }

  Widget _buildMovementCard(dynamic movement) {
    final productName =
        movement['product_name']?.toString() ??
        movement['product_code']?.toString() ??
        'Tidak diketahui';

    final movementType = movement['movement_type'];
    final type = _getMovementTypeLabel(movementType);
    final typeColor = _getMovementTypeColor(movementType);

    final quantity = parseNum(movement['quantity_change']);
    final date = _formatDate(movement['created_at']);

    final reference =
        movement['reference_type']?.toString() ??
        movement['notes']?.toString() ??
        '';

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
                  vertical: 5,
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
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  productName,
                  style: AppStyle.body.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${quantity > 0 ? '+' : ''}'
                '${NumberFormat.formatStock(quantity)}',
                style: AppStyle.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: quantity > 0
                      ? AppStyle.statusAvailable
                      : AppStyle.statusOutOfStock,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: AppStyle.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    date,
                    style: AppStyle.caption.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                  ),
                ],
              ),
              if (reference.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.receipt_outlined,
                      size: 14,
                      color: AppStyle.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 180),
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
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SKELETONS
  // ============================================================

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
                const SkeletonLoading(width: 120, height: 12),
              ],
            ),
          ),
          const SkeletonLoading(width: 65, height: 24, borderRadius: 8),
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
                  const Expanded(
                    child: SkeletonLoading(width: 150, height: 20),
                  ),
                  const SizedBox(width: 12),
                  const SkeletonLoading(width: 80, height: 24, borderRadius: 8),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildStockInfoSkeleton()),
                  Expanded(child: _buildStockInfoSkeleton()),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const SkeletonLoading(width: 80, height: 24, borderRadius: 6),
                  const Spacer(),
                  const SkeletonLoading(
                    width: 120,
                    height: 36,
                    borderRadius: 8,
                  ),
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
            const SkeletonLoading(width: 80, height: 12),
          ],
        ),
        const SizedBox(height: 4),
        const SkeletonLoading(width: 60, height: 16),
      ],
    );
  }

  Widget _buildLoadingState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 760 ? 4 : 2;

              final width =
                  (constraints.maxWidth - (12 * (columns - 1))) / columns;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: List.generate(
                  4,
                  (index) => SizedBox(
                    width: width,
                    child: const SkeletonLoading(height: 100, borderRadius: 16),
                  ),
                ),
              );
            },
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

  // ============================================================
  // BUILD
  // ============================================================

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
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Inventaris', style: AppStyle.heading),
                    const SizedBox(height: 8),
                    Text(
                      'Kelola stok dan riwayat pergerakan produk.',
                      style: AppStyle.caption.copyWith(
                        color: AppStyle.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    _buildStatCards(),

                    const SizedBox(height: 28),

                    AppSectionHeader(title: 'Daftar Stok Produk'),
                    const SizedBox(height: 16),

                    _buildProductStockList(),

                    const SizedBox(height: 28),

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
