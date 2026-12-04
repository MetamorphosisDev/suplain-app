import 'package:flutter/material.dart';

import '../../styles/style.dart';
import '../../components/app_bar.dart';
import '../../components/skeleton_loading.dart';
import '../../components/toast_notification.dart';
import '../../components/orders/product_selection_sheet.dart';
import '../../api/services/order_service.dart';
import '../../api/services/business_service.dart';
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
  List<dynamic> businessProfiles = [];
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
    await _loadBusinessProfiles();
  }

  Future<void> _loadUserRole() async {
    final role = await RoleService.getCurrentUserRole();
    if (mounted) {
      setState(() => currentUserRole = role);
    }
  }

  // Loads business profiles so the supplier name can be resolved from the
  // order's supplier_id (a users.id) via the profile's user_id. Reuses the
  // shared Dio cache, so this is typically a no-op when the home screen
  // already fetched the profiles.
  Future<void> _loadBusinessProfiles() async {
    try {
      final response = await ApiBusiness.getAllBusinessProfiles();
      if (!mounted) return;
      businessProfiles = _asList(response);
      if (mounted) setState(() {});
    } catch (_) {
      // Missing profiles only affect the display name; ignore the failure.
    }
  }

  List<dynamic> _asList(dynamic response) {
    if (response is List) return response;
    if (response is Map && response['data'] is List) {
      return response['data'] as List;
    }
    return const [];
  }

  // Numeric fields (total_price, quantity, unit_price, subtotal) may come
  // back as JSON numbers or numeric strings depending on the response.
  double _parseNum(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  Future<void> _loadOrderDetail() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await APIClient.clearCache();

      // Fetch the order itself first so a missing/unauthorized order shows a
      // clean error state instead of being masked by the secondary calls.
      final orderResponse = await OrderService.getOrderById(widget.orderId);

      if (!mounted) return;

      // Parse order: backend returns { success: true, message: "...", data: { ... } }
      if (orderResponse is Map && orderResponse['success'] == true && orderResponse['data'] != null) {
        order = Map<String, dynamic>.from(orderResponse['data']);
      } else if (orderResponse is Map) {
        order = Map<String, dynamic>.from(orderResponse);
      }

      if (order == null) {
        throw Exception('Pesanan tidak ditemukan.');
      }

      // Items and history are optional: a failure (e.g. 404) only means there
      // is nothing to show, not that the page failed to load.
      try {
        final itemsResponse = await OrderService.getOrderItems(widget.orderId);
        if (!mounted) return;
        orderItems = _asList(itemsResponse);
      } catch (_) {
        if (!mounted) return;
        orderItems = [];
      }

      try {
        final historyResponse = await OrderService.getOrderStatusHistories(widget.orderId);
        if (!mounted) return;
        statusHistories = _asList(historyResponse);
      } catch (_) {
        if (!mounted) return;
        statusHistories = [];
      }

      if (!mounted) return;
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

  Future<void> _showAddItemSheet() async {
    if (!_isPending || !_isOwner) return;
    final supplierId = order?['supplier_id']?.toString();
    if (supplierId == null || supplierId.isEmpty) return;

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProductSelectionSheet(supplierId: supplierId),
    );

    if (result == null) return;
    final code = result['product_code']?.toString() ?? '';
    final qty = _parseNum(result['quantity']);
    if (code.isEmpty || qty <= 0) return;
    await _addOrderItem(code, qty);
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
    if (!mounted) return;

    final quantity = double.tryParse(qtyController.text.trim());
    if (quantity == null || quantity <= 0) {
      if (!mounted) return;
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
      appBar: const Appbar(showBack: true, title: 'Detail Pesanan'),
      body: SafeArea(child: _buildBody(statusLabel, statusColor)),
      bottomNavigationBar: _buildBottomActions(),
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

    return RefreshIndicator(
      color: AppStyle.primary,
      onRefresh: _loadOrderDetail,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (order == null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Pesanan tidak ditemukan',
                    style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
                  ),
                ),
              )
            else ...[
            _buildOrderInfoCard(statusLabel, statusColor),
            const SizedBox(height: 16),
            if (_isOwner) _buildSupplierCard(),
            if (_isOwner) const SizedBox(height: 16),
            _buildOrderItemsCard(),
            const SizedBox(height: 16),
            if (statusHistories.isNotEmpty) _buildStatusHistoryCard(),
            const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  // orders.supplier_id references users.id, not the business profile id.
  // Resolve the profile by matching its user_id to the order's supplier_id.
  Map<dynamic, dynamic>? _matchingProfile(String? userId) {
    if (userId == null || userId.isEmpty) return null;

    for (final profile in businessProfiles) {
      if (profile is Map && profile['user_id']?.toString() == userId) {
        return profile;
      }
    }

    return null;
  }

  String _resolveBusinessName(String? userId) {
    final profile = _matchingProfile(userId);
    if (profile?['business_name']?.toString().isNotEmpty == true) {
      return profile!['business_name'].toString();
    }
    return 'Supplier';
  }

  // The owner's business name is not exposed on orders (the backend sends only
  // a buyer_id UUID), so show a generic label instead of a raw UUID.
  String _resolveOwnerName() {
    final buyer = order?['buyer'];
    if (buyer is Map && buyer['business_name']?.toString().isNotEmpty == true) {
      return buyer['business_name'].toString();
    }
    if (buyer is Map && buyer['name']?.toString().isNotEmpty == true) {
      return buyer['name'].toString();
    }
    return 'Owner';
  }

  Widget _buildOrderInfoCard(String statusLabel, Color statusColor) {
    final orderNumber = order!['order_number']?.toString() ?? order!['id']?.toString() ?? '-';
    final orderDate = order!['ordered_at'] ?? order!['created_at'];
    final notes = order!['notes']?.toString() ?? '';
    final totalPrice = _parseNum(order!['total_price']);

    final supplierName = _resolveBusinessName(order!['supplier_id']?.toString());

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: AppStyle.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: title + status chip
            Row(
              children: [
                Expanded(
                  child: Text('Detail Pesanan', style: AppStyle.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 8),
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
            const SizedBox(height: 14),
            // Info rows — each wraps safely
            _infoRow('Nomor', orderNumber),
            _infoRow('Tanggal', _formatDate(orderDate)),
            if (_isOwner) _infoRow('Supplier', supplierName),
            if (_isSupplier) _infoRow('Owner', _resolveOwnerName()),
            if (notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              _infoRow('Catatan', notes, isMultiline: true),
            ],
            const Divider(height: 24, color: AppStyle.border),
            // Summary row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${orderItems.length} item',
                  style: AppStyle.body.copyWith(fontWeight: FontWeight.w600),
                ),
                Flexible(
                  child: Text(
                    NumberFormat.rupiahFormat(totalPrice),
                    style: AppStyle.title.copyWith(color: AppStyle.primary),
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool isMultiline = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(label, style: AppStyle.caption.copyWith(color: AppStyle.textSecondary)),
          ),
          Expanded(
            child: Text(
              value,
              style: AppStyle.body.copyWith(fontWeight: FontWeight.w500),
              maxLines: isMultiline ? 3 : 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupplierCard() {
    final profile = _matchingProfile(order!['supplier_id']?.toString());
    if (profile == null) return const SizedBox.shrink();

    final phone = profile['business_phone']?.toString() ?? '';
    final email = profile['business_email']?.toString() ?? '';
    final address = profile['business_address']?.toString() ?? '';
    if (phone.isEmpty && email.isEmpty && address.isEmpty) return const SizedBox.shrink();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: AppStyle.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Supplier', style: AppStyle.title),
            const SizedBox(height: 10),
            if (phone.isNotEmpty) _infoRow('Kontak', phone),
            if (email.isNotEmpty) _infoRow('Email', email),
            if (address.isNotEmpty) _infoRow('Alamat', address, isMultiline: true),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItemsCard() {
    final totalQuantity = orderItems.fold<double>(
      0,
      (sum, item) => sum + _parseNum(item is Map ? item['quantity'] : null),
    );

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
              children: [
                Expanded(
                  child: Text('Item Pesanan', style: AppStyle.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                if (orderItems.isNotEmpty)
                  Text(
                    '${orderItems.length} · ${NumberFormat.formatStock(totalQuantity)} total',
                    style: AppStyle.caption,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (orderItems.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Belum ada item dalam pesanan ini',
                  style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
                  textAlign: TextAlign.center,
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: orderItems.length,
                separatorBuilder: (context, index) => Divider(height: 1, color: AppStyle.border.withAlpha(80)),
                itemBuilder: (context, index) => _buildOrderItemCard(orderItems[index]),
              ),
          ],
        ),
      ),
    );
  }

  // The order items API does not include a product image, so use a static tile.
  Widget _buildItemImagePlaceholder() {
    return Center(
      child: Icon(Icons.storefront_outlined, color: AppStyle.primary, size: 24),
    );
  }

  Widget _buildOrderItemCard(dynamic item) {
    final productName = item['product_name']?.toString().isNotEmpty == true
        ? item['product_name'].toString()
        : '-';
    final productCode = item['product_code']?.toString().isNotEmpty == true
        ? item['product_code'].toString()
        : '';
    final quantity = _parseNum(item['quantity']);
    final unit = item['unit_name']?.toString().isNotEmpty == true
        ? item['unit_name'].toString()
        : '';
    final unitPrice = _parseNum(item['unit_price']);
    final subtotal = item['subtotal'] == null
        ? (unitPrice * quantity).roundToDouble()
        : _parseNum(item['subtotal']);

    final canEditItem = _isOwner && _isPending;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: image + name/code + subtotal
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppStyle.mint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: _buildItemImagePlaceholder(),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      productName,
                      style: AppStyle.body.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (productCode.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          productCode,
                          style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  NumberFormat.rupiahFormat(subtotal),
                  style: AppStyle.body.copyWith(color: AppStyle.primary, fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Bottom row: qty + unit + price + edit/delete
          Row(
            children: [
              Flexible(
                child: Text(
                  '${NumberFormat.formatStock(quantity)}${unit.isNotEmpty ? ' $unit' : ''} @ ${NumberFormat.rupiahFormat(unitPrice)}',
                  style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (canEditItem) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  onPressed: () => _showUpdateItemQuantityDialog(item),
                  tooltip: 'Ubah jumlah',
                  color: AppStyle.primary,
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18),
                  onPressed: () => _deleteOrderItem(item),
                  tooltip: 'Hapus item',
                  color: AppStyle.error,
                  visualDensity: VisualDensity.compact,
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
    final status = history['new_status']?.toString() ?? history['status']?.toString() ?? '';
    final statusLabel = _getStatusLabel(status);
    final statusColor = _getStatusColor(status);
    final changedAt = history['created_at'] ?? history['changed_at'];
    final changedBy = history['changed_by']?.toString() ?? 'Sistem';
    final note = history['note']?.toString() ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline dot + line
          SizedBox(
            width: 20,
            child: Column(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isFirst)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      color: AppStyle.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        statusLabel,
                        style: AppStyle.body.copyWith(fontWeight: FontWeight.w600, color: statusColor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _formatDate(changedAt),
                        style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Oleh: $changedBy',
                  style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (note.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      note,
                      style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    final isPending = _isPending;
    final isConfirmed = _isConfirmed;
    final isOwner = _isOwner;
    final isSupplier = _isSupplier;

    if (isProcessing) {
      return SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppStyle.white,
            border: Border(top: BorderSide(color: AppStyle.border)),
          ),
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }

    List<Widget> actions = [];

    if (isOwner && isPending) {
      actions.addAll([
        _buildActionButton(
          icon: Icons.edit_outlined,
          label: 'Catatan',
          onPressed: _showEditNotesDialog,
          isPrimary: false,
        ),
        const SizedBox(width: 10),
        _buildActionButton(
          icon: Icons.add_shopping_cart_outlined,
          label: 'Tambah',
          onPressed: _showAddItemSheet,
          isPrimary: false,
        ),
        const SizedBox(width: 10),
        _buildActionButton(
          icon: Icons.cancel_outlined,
          label: 'Batal',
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
          const SizedBox(width: 10),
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppStyle.white,
          border: Border(top: BorderSide(color: AppStyle.border)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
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
    final bg = isPrimary ? AppStyle.primary : isDestructive ? AppStyle.error : AppStyle.white;
    final fg = (isPrimary || isDestructive) ? AppStyle.white : AppStyle.primary;
    final side = (!isPrimary && !isDestructive)
        ? BorderSide(color: AppStyle.primary)
        : BorderSide.none;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 110, minWidth: 72),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(label, style: AppStyle.caption.copyWith(fontWeight: FontWeight.w700, color: fg)),
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          side: side,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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