import 'package:flutter/material.dart';

import '../../styles/style.dart';
import '../../components/skeleton_loading.dart';
import '../../components/toast_notification.dart';
import '../../api/services/order_service.dart';
import '../../api/services/role_service.dart';
import '../../api/client/api_client.dart';
import '../../utils/formatter_number.dart';

class OrderDetailPage extends StatefulWidget {
  final String orderId;

  const OrderDetailPage({super.key, required this.orderId});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  Map<String, dynamic>? order;
  List<dynamic> orderItems = [];
  List<dynamic> statusHistories = [];
  bool isLoading = true;
  String? errorMessage;
  String? currentUserRole;
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await _loadUserRole();
    await _loadOrderDetail();
  }

  Future<void> _loadUserRole() async {
    final role = await RoleService.getCurrentUserRole();
    if (mounted) {
      setState(() => currentUserRole = role);
    }
  }

  Future<void> _loadOrderDetail() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await APIClient.clearCache();

      final results = await Future.wait([
        OrderService.getOrderById(widget.orderId),
        OrderService.getOrderItems(widget.orderId),
        OrderService.getOrderStatusHistories(widget.orderId),
      ]);

      if (!mounted) return;

      // Parse order: backend returns { success: true, message: "...", data: { ... } }
      if (results[0] is Map && results[0]['success'] == true && results[0]['data'] != null) {
        order = Map<String, dynamic>.from(results[0]['data']);
      } else if (results[0] is Map) {
        order = Map<String, dynamic>.from(results[0]);
      }

      // Parse order items: backend returns { success: true, message: "...", data: [...] }
      if (results[1] is Map && results[1]['success'] == true && results[1]['data'] is List) {
        orderItems = results[1]['data'];
      } else if (results[1] is List) {
        orderItems = results[1];
      } else if (results[1] is Map && results[1]['data'] is List) {
        orderItems = results[1]['data'];
      } else if (results[1] is Map) {
        orderItems = [results[1]];
      }

      // Parse status histories: backend returns { success: true, message: "...", data: [...] }
      if (results[2] is Map && results[2]['success'] == true && results[2]['data'] is List) {
        statusHistories = results[2]['data'];
      } else if (results[2] is List) {
        statusHistories = results[2];
      } else if (results[2] is Map && results[2]['data'] is List) {
        statusHistories = results[2]['data'];
      } else if (results[2] is Map) {
        statusHistories = [results[2]];
      }

      setState(() => isLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  String _getStatusLabel(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return 'Menunggu Konfirmasi';
      case 'confirmed':
        return 'Dikonfirmasi';
      case 'rejected':
        return 'Ditolak';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status ?? 'Unknown';
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return AppStyle.accent;
      case 'confirmed':
        return AppStyle.secondary;
      case 'rejected':
        return AppStyle.error;
      case 'completed':
        return AppStyle.primary;
      case 'cancelled':
        return AppStyle.textSecondary;
      default:
        return AppStyle.textSecondary;
    }
  }

  String _formatDate(dynamic dateValue) {
    if (dateValue == null) return '-';
    try {
      final date = DateTime.parse(dateValue.toString());
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return dateValue.toString();
    }
  }

  bool get _isPending => (order?['status'] ?? '').toLowerCase() == 'pending';
  bool get _isConfirmed => (order?['status'] ?? '').toLowerCase() == 'confirmed';
  bool get _isOwner => RoleService.isOwner(currentUserRole);
  bool get _isSupplier => RoleService.isSupplier(currentUserRole);

  // Owner actions
  Future<void> _showEditNotesDialog() async {
    if (!_isPending) return;

    final notesController = TextEditingController(text: order?['notes']?.toString() ?? '');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Catatan Pesanan'),
        content: TextField(
          controller: notesController,
          decoration: const InputDecoration(
            hintText: 'Masukkan catatan pesanan',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppStyle.primary),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await _updateOrderNotes(notesController.text.trim());
  }

  Future<void> _updateOrderNotes(String notes) async {
    setState(() => isProcessing = true);

    try {
      final response = await OrderService.updateOrderNotes(widget.orderId, {'notes': notes});

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        CustomToast.show(
          context,
          message: 'Catatan pesanan berhasil diperbarui',
          icon: Icons.check_circle,
          color: Colors.green,
        );
        await _loadOrderDetail();
      } else {
        throw Exception(response['message'] ?? 'Gagal memperbarui catatan');
      }
    } catch (e) {
      if (!mounted) return;
      CustomToast.show(
        context,
        message: e.toString().replaceFirst('Exception: ', ''),
        icon: Icons.error,
        color: Colors.red,
      );
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  Future<void> _cancelOrder() async {
    if (!_isPending) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan Pesanan'),
        content: const Text('Apakah Anda yakin ingin membatalkan pesanan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppStyle.error),
            child: const Text('Batalkan Pesanan'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => isProcessing = true);

    try {
      final response = await OrderService.cancelOrder(widget.orderId);

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        CustomToast.show(
          context,
          message: 'Pesanan berhasil dibatalkan',
          icon: Icons.check_circle,
          color: Colors.green,
        );
        await _loadOrderDetail();
      } else {
        throw Exception(response['message'] ?? 'Gagal membatalkan pesanan');
      }
    } catch (e) {
      if (!mounted) return;
      CustomToast.show(
        context,
        message: e.toString().replaceFirst('Exception: ', ''),
        icon: Icons.error,
        color: Colors.red,
      );
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  Future<void> _showAddItemDialog() async {
    if (!_isPending || !_isOwner) return;

    final codeController = TextEditingController();
    final qtyController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Item Pesanan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: codeController,
              decoration: const InputDecoration(
                hintText: 'Kode produk (PR-XXXXXX)',
                labelText: 'Kode Produk',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: qtyController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                hintText: 'Contoh: 5 atau 5.500',
                labelText: 'Jumlah',
                border: OutlineInputBorder(),
              ),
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
            child: const Text('Tambah'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final productCode = codeController.text.trim();
    final quantity = double.tryParse(qtyController.text.trim());

    if (productCode.isEmpty || quantity == null || quantity <= 0) {
      CustomToast.show(
        context,
        message: 'Kode produk dan jumlah wajib diisi dengan benar',
        icon: Icons.error_outline,
        color: AppStyle.error,
      );
      return;
    }

    await _addOrderItem(productCode, quantity);
  }

  Future<void> _addOrderItem(String productCode, double quantity) async {
    setState(() => isProcessing = true);

    try {
      final response = await OrderService.createOrderItems(widget.orderId, {
        'items': [
          {'product_code': productCode, 'quantity': quantity}
        ]
      });

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        CustomToast.show(
          context,
          message: 'Item berhasil ditambahkan',
          icon: Icons.check_circle,
          color: Colors.green,
        );
        await _loadOrderDetail();
      } else {
        throw Exception(response['message'] ?? 'Gagal menambahkan item');
      }
    } catch (e) {
      if (!mounted) return;
      CustomToast.show(
        context,
        message: e.toString().replaceFirst('Exception: ', ''),
        icon: Icons.error,
        color: Colors.red,
      );
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  Future<void> _showUpdateItemQuantityDialog(dynamic item) async {
    if (!_isPending || !_isOwner) return;

    final itemId = item['id']?.toString();
    if (itemId == null) return;

    final qtyController = TextEditingController(text: item['quantity']?.toString() ?? '');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah Jumlah Item'),
        content: TextField(
          controller: qtyController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            hintText: 'Contoh: 10 atau 10.500',
            labelText: 'Jumlah Baru',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppStyle.primary),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final quantity = double.tryParse(qtyController.text.trim());
    if (quantity == null || quantity <= 0) {
      CustomToast.show(
        context,
        message: 'Jumlah harus berupa angka positif',
        icon: Icons.error_outline,
        color: AppStyle.error,
      );
      return;
    }

    await _updateOrderItemQuantity(itemId, quantity);
  }

  Future<void> _updateOrderItemQuantity(String itemId, double quantity) async {
    setState(() => isProcessing = true);

    try {
      final response = await OrderService.updateOrderItem(itemId, {'quantity': quantity});

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        CustomToast.show(
          context,
          message: 'Jumlah item diperbarui',
          icon: Icons.check_circle,
          color: Colors.green,
        );
        await _loadOrderDetail();
      } else {
        throw Exception(response['message'] ?? 'Gagal memperbarui item');
      }
    } catch (e) {
      if (!mounted) return;
      CustomToast.show(
        context,
        message: e.toString().replaceFirst('Exception: ', ''),
        icon: Icons.error,
        color: Colors.red,
      );
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  Future<void> _deleteOrderItem(dynamic item) async {
    if (!_isPending || !_isOwner) return;

    final itemId = item['id']?.toString();
    if (itemId == null) return;

    final productName = item['product_name'] ?? item['product']?['name'] ?? 'item ini';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Item'),
        content: Text('Hapus "$productName" dari pesanan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppStyle.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => isProcessing = true);

    try {
      final response = await OrderService.deleteOrderItem(itemId);

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        CustomToast.show(
          context,
          message: 'Item berhasil dihapus',
          icon: Icons.check_circle,
          color: Colors.green,
        );
        await _loadOrderDetail();
      } else {
        throw Exception(response['message'] ?? 'Gagal menghapus item');
      }
    } catch (e) {
      if (!mounted) return;
      CustomToast.show(
        context,
        message: e.toString().replaceFirst('Exception: ', ''),
        icon: Icons.error,
        color: Colors.red,
      );
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  // Supplier actions
  Future<void> _updateOrderStatus(String newStatus) async {
    String confirmMessage;
    String buttonText;

    switch (newStatus) {
      case 'confirmed':
        confirmMessage = 'Konfirmasi pesanan ini?';
        buttonText = 'Konfirmasi';
        break;
      case 'rejected':
        confirmMessage = 'Tolak pesanan ini?';
        buttonText = 'Tolak';
        break;
      case 'completed':
        confirmMessage = 'Tandai pesanan sebagai selesai?';
        buttonText = 'Selesai';
        break;
      default:
        return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$buttonText Pesanan'),
        content: Text(confirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: newStatus == 'rejected' ? AppStyle.error : AppStyle.primary,
            ),
            child: Text(buttonText),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => isProcessing = true);

    try {
      final response = await OrderService.updateOrderStatus(widget.orderId, {'status': newStatus});

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        String successMessage;
        switch (newStatus) {
          case 'confirmed':
            successMessage = 'Pesanan dikonfirmasi';
            break;
          case 'rejected':
            successMessage = 'Pesanan ditolak';
            break;
          case 'completed':
            successMessage = 'Pesanan selesai';
            break;
          default:
            successMessage = 'Status diperbarui';
        }

        CustomToast.show(
          context,
          message: successMessage,
          icon: Icons.check_circle,
          color: Colors.green,
        );
        await _loadOrderDetail();
      } else {
        throw Exception(response['message'] ?? 'Gagal memperbarui status');
      }
    } catch (e) {
      if (!mounted) return;
      CustomToast.show(
        context,
        message: e.toString().replaceFirst('Exception: ', ''),
        icon: Icons.error,
        color: Colors.red,
      );
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = order?['status']?.toString() ?? 'pending';
    final statusLabel = _getStatusLabel(status);
    final statusColor = _getStatusColor(status);

    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: AppBar(
        title: Text('Detail Pesanan', style: AppStyle.title),
        backgroundColor: AppStyle.background,
        elevation: 0,
        foregroundColor: AppStyle.textPrimary,
        centerTitle: true,
      ),
      body: _buildBody(statusLabel, statusColor),
      bottomNavigationBar: _buildBottomActions(statusLabel, statusColor),
    );
  }

  Widget _buildBody(String statusLabel, Color statusColor) {
    if (isLoading) {
      return _buildSkeleton();
    }

    if (errorMessage != null) {
      return RefreshIndicator(
        color: AppStyle.primary,
        onRefresh: _loadOrderDetail,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height - 200,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: AppStyle.error.withAlpha(120)),
                    const SizedBox(height: 12),
                    Text('Gagal memuat detail pesanan', style: AppStyle.title.copyWith(color: AppStyle.error)),
                    const SizedBox(height: 8),
                    Text(errorMessage!, style: AppStyle.body.copyWith(color: AppStyle.textSecondary), textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: _loadOrderDetail, style: ElevatedButton.styleFrom(backgroundColor: AppStyle.primary), child: const Text('Coba Lagi')),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (order == null) {
      return const Center(child: Text('Pesanan tidak ditemukan'));
    }

    return RefreshIndicator(
      color: AppStyle.primary,
      onRefresh: _loadOrderDetail,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOrderInfoCard(statusLabel, statusColor),
            const SizedBox(height: 16),
            _buildOrderItemsCard(),
            const SizedBox(height: 16),
            if (statusHistories.isNotEmpty) _buildStatusHistoryCard(),
            const SizedBox(height: 100), // Space for bottom bar
          ],
        ),
      ),
    );
  }

  Widget _buildOrderInfoCard(String statusLabel, Color statusColor) {
    final orderNumber = order!['order_number'] ?? order!['id'] ?? '-';
    final orderDate = order!['created_at'] ?? order!['ordered_at'] ?? order!['order_date'];
    final notes = order!['notes']?.toString() ?? '';
    final totalPrice = order!['total_price'] ?? order!['total'] ?? 0;

    // Owner/Supplier info - backend returns buyer_id/supplier_id UUIDs
    // May include nested buyer/supplier objects with business_name in some responses
    final ownerName = order!['buyer']?['business_name'] ?? order!['buyer']?['name'] ?? order!['buyer_id']?.toString() ?? '-';
    final supplierName = order!['supplier']?['business_name'] ?? order!['supplier']?['name'] ?? order!['supplier_id']?.toString() ?? '-';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: AppStyle.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Informasi Pesanan', style: AppStyle.title),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusColor.withAlpha(50)),
                  ),
                  child: Text(statusLabel, style: AppStyle.caption.copyWith(color: statusColor, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _infoRow('Nomor Pesanan', orderNumber.toString()),
            _infoRow('Tanggal Pesanan', _formatDate(orderDate)),
            if (_isOwner) _infoRow('Supplier', supplierName),
            if (_isSupplier) _infoRow('Owner', ownerName),
            if (notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              _infoRow('Catatan', notes, isMultiline: true),
            ],
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Harga', style: AppStyle.body.copyWith(fontWeight: FontWeight.w600)),
                Text(NumberFormat.rupiahFormat(totalPrice), style: AppStyle.title.copyWith(color: AppStyle.primary)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool isMultiline = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppStyle.caption.copyWith(color: AppStyle.textSecondary)),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppStyle.body.copyWith(fontWeight: FontWeight.w500),
            maxLines: isMultiline ? 3 : 1,
            overflow: isMultiline ? TextOverflow.ellipsis : TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItemsCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: AppStyle.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Item Pesanan', style: AppStyle.title),
            const SizedBox(height: 12),
            if (orderItems.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Tidak ada item pesanan', style: AppStyle.body.copyWith(color: AppStyle.textSecondary)),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: orderItems.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) => _buildOrderItemCard(orderItems[index]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItemCard(dynamic item) {
    final productName = item['product']?['name'] ?? item['product_name'] ?? '-';
    final productCode = item['product']?['code'] ?? item['product_code'] ?? '-';
    final quantity = item['quantity'] ?? 0;
    final unit = item['product']?['unit']?['abbreviation'] ?? item['unit'] ?? '';
    final unitPrice = item['unit_price'] ?? item['price'] ?? 0;
    final subtotal = item['subtotal'] ?? item['total'] ?? (unitPrice * quantity);

    final canEditItem = _isOwner && _isPending;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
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
                    Text(productName.toString(), style: AppStyle.body.copyWith(fontWeight: FontWeight.w600)),
                    if (productCode.toString().isNotEmpty && productCode != '-')
                      Text('Kode: $productCode', style: AppStyle.caption.copyWith(color: AppStyle.textSecondary)),
                  ],
                ),
              ),
              Text(NumberFormat.rupiahFormat(subtotal), style: AppStyle.body.copyWith(color: AppStyle.primary, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(NumberFormat.formatStock(quantity), style: AppStyle.body),
              if (unit.isNotEmpty) Text(' $unit', style: AppStyle.body.copyWith(color: AppStyle.textSecondary)),
              const SizedBox(width: 12),
              Text('@ ${NumberFormat.rupiahFormat(unitPrice)}', style: AppStyle.caption.copyWith(color: AppStyle.textSecondary)),
              if (canEditItem) ...[
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  onPressed: () => _showUpdateItemQuantityDialog(item),
                  tooltip: 'Ubah jumlah',
                  color: AppStyle.primary,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18),
                  onPressed: () => _deleteOrderItem(item),
                  tooltip: 'Hapus item',
                  color: AppStyle.error,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusHistoryCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: AppStyle.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Riwayat Status', style: AppStyle.title),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: statusHistories.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _buildStatusHistoryItem(statusHistories[index], index == 0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHistoryItem(dynamic history, bool isFirst) {
    final status = history['status']?.toString() ?? '';
    final statusLabel = _getStatusLabel(status);
    final statusColor = _getStatusColor(status);
    final changedAt = history['changed_at'] ?? history['created_at'];
    // Backend returns changed_by as UUID string, not object
    final changedBy = history['changed_by']?.toString() ?? 'System';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
                border: Border.all(color: AppStyle.white, width: 3),
              ),
            ),
            if (!isFirst)
              Expanded(
                child: Container(
                  width: 2,
                  color: AppStyle.border,
                  margin: const EdgeInsets.only(left: 9),
                ),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(statusLabel, style: AppStyle.body.copyWith(fontWeight: FontWeight.w600, color: statusColor)),
                  const SizedBox(width: 8),
                  Text(_formatDate(changedAt), style: AppStyle.caption.copyWith(color: AppStyle.textSecondary)),
                ],
              ),
              Text('Oleh: $changedBy', style: AppStyle.caption.copyWith(color: AppStyle.textSecondary)),
              if (history['notes'] != null && history['notes'].toString().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('Catatan: ${history['notes']}', style: AppStyle.caption.copyWith(color: AppStyle.textSecondary)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions(String statusLabel, Color statusColor) {
    final isPending = _isPending;
    final isConfirmed = _isConfirmed;
    final isOwner = _isOwner;
    final isSupplier = _isSupplier;

    if (isProcessing) {
      return SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppStyle.white,
            border: Border(top: BorderSide(color: AppStyle.border)),
          ),
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    List<Widget> actions = [];

    if (isOwner && isPending) {
      actions.addAll([
        _buildActionButton(
          icon: Icons.edit_outlined,
          label: 'Edit Catatan',
          onPressed: _showEditNotesDialog,
          isPrimary: false,
        ),
        const SizedBox(width: 12),
        _buildActionButton(
          icon: Icons.add_shopping_cart_outlined,
          label: 'Tambah Item',
          onPressed: _showAddItemDialog,
          isPrimary: false,
        ),
        const SizedBox(width: 12),
        _buildActionButton(
          icon: Icons.cancel_outlined,
          label: 'Batalkan',
          onPressed: _cancelOrder,
          isPrimary: false,
          isDestructive: true,
        ),
      ]);
    } else if (isSupplier) {
      if (isPending) {
        actions.addAll([
          _buildActionButton(
            icon: Icons.close_outlined,
            label: 'Tolak',
            onPressed: () => _updateOrderStatus('rejected'),
            isPrimary: false,
            isDestructive: true,
          ),
          const SizedBox(width: 12),
          _buildActionButton(
            icon: Icons.check_outlined,
            label: 'Konfirmasi',
            onPressed: () => _updateOrderStatus('confirmed'),
            isPrimary: true,
          ),
        ]);
      } else if (isConfirmed) {
        actions.add(
          _buildActionButton(
            icon: Icons.done_all_outlined,
            label: 'Selesai',
            onPressed: () => _updateOrderStatus('completed'),
            isPrimary: true,
          ),
        );
      }
    }

    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppStyle.white,
          border: Border(top: BorderSide(color: AppStyle.border)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: actions,
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool isPrimary = false,
    bool isDestructive = false,
  }) {
    return SizedBox(
      height: 44,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label, style: AppStyle.body.copyWith(fontWeight: FontWeight.w600)),
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary
              ? AppStyle.primary
              : isDestructive
                  ? AppStyle.error
                  : AppStyle.white,
          foregroundColor: isPrimary || isDestructive ? AppStyle.white : AppStyle.primary,
          side: (!isPrimary && !isDestructive) ? BorderSide(color: AppStyle.primary) : BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildCardSkeleton(),
        const SizedBox(height: 16),
        _buildCardSkeleton(),
        const SizedBox(height: 16),
        _buildCardSkeleton(),
      ],
    );
  }

  Widget _buildCardSkeleton() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppStyle.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SkeletonLoading(height: 24, width: 150),
                SkeletonLoading(height: 28, width: 120, borderRadius: 8),
              ],
            ),
            const SizedBox(height: 16),
            const SkeletonLoading(height: 16, width: 100),
            const SizedBox(height: 8),
            const SkeletonLoading(height: 16, width: 200),
            const SizedBox(height: 8),
            const SkeletonLoading(height: 16, width: 150),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SkeletonLoading(height: 16, width: 80),
                const SkeletonLoading(height: 20, width: 100),
              ],
            ),
          ],
        ),
      ),
    );
  }
}