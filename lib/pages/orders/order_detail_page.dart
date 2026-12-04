import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../styles/style.dart';
import '../../components/app_bar.dart';
import '../../components/skeleton_loading.dart';
import '../../components/toast_notification.dart';
import '../../components/orders/product_selection_sheet.dart';
import '../../api/services/order_service.dart';
import '../../api/services/business_service.dart';
import '../../api/services/product_service.dart';
import '../../api/services/payment_service.dart';
import '../../api/services/role_service.dart';
import '../../api/client/api_client.dart';
import '../../utils/formatter_number.dart';
import '../../utils/api_helpers.dart';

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
  Map<String, dynamic>? payment;
  Map<String, dynamic> _productLookup = {};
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
    await _loadSupplierProducts();
    await _loadPayment();
  }

  Future<void> _loadUserRole() async {
    final role = await RoleService.getCurrentUserRole();
    if (mounted) {
      setState(() => currentUserRole = role);
    }
  }

  Future<void> _loadBusinessProfiles() async {
    try {
      final response = await ApiBusiness.getAllBusinessProfiles();
      if (!mounted) return;
      businessProfiles = parseListResponse(response);
      if (mounted) setState(() {});
    } catch (_) {
      // Missing profiles only affect the display name; ignore the failure.
    }
  }

  Future<void> _loadSupplierProducts() async {
    final supplierId = order?['supplier_id']?.toString();
    if (supplierId == null || supplierId.isEmpty) return;

    try {
      final response = await ProductService.getProductsBySupplier(supplierId);
      if (!mounted) return;

      final List<dynamic> products = parseListResponse(response);
      if (products.isNotEmpty) {
        final Map<String, dynamic> lookup = {};
        for (final product in products) {
          final code = product['code']?.toString();
          if (code != null && code.isNotEmpty) {
            lookup[code] = product;
          }
        }
        if (mounted) {
          setState(() => _productLookup = lookup);
        }
      }
    } catch (_) {
      // Product lookup failure only affects images; ignore.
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

      final orderResponse = await OrderService.getOrderById(widget.orderId);

      if (!mounted) return;

      if (orderResponse is Map &&
          orderResponse['success'] == true &&
          orderResponse['data'] != null) {
        order = Map<String, dynamic>.from(orderResponse['data'] as Map);
      } else if (orderResponse is Map) {
        order = Map<String, dynamic>.from(orderResponse);
      }

      if (order == null) {
        throw Exception('Pesanan tidak ditemukan.');
      }

      try {
        final itemsResponse = await OrderService.getOrderItems(widget.orderId);
        if (!mounted) return;
        orderItems = parseListResponse(itemsResponse);
      } catch (_) {
        if (!mounted) return;
        orderItems = [];
      }

      try {
        final historyResponse = await OrderService.getOrderStatusHistories(
          widget.orderId,
        );
        if (!mounted) return;
        statusHistories = parseListResponse(historyResponse);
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

  Future<void> _loadPayment() async {
    if (order == null) return;

    try {
      final response = await PaymentService.getPaymentByOrder(widget.orderId);
      if (!mounted) return;

      if (response is Map && response['data'] != null) {
        setState(
          () => payment = Map<String, dynamic>.from(
            response['data'] as Map<String, dynamic>,
          ),
        );
      } else if (response is Map) {
        setState(() => payment = Map<String, dynamic>.from(response));
      }
    } catch (_) {
      // Payment may not exist yet for pending orders — that's not an error.
    }
  }

  String _getStatusLabel(String? status) => getOrderStatusLabel(status);

  Color _getStatusColor(String? status) {
    final colorValue = getOrderStatusColorValue(status);
    return Color(colorValue);
  }

  String _formatDate(dynamic dateValue) => formatDateTimeIndonesian(dateValue);

  String _formatDateShort(dynamic dateValue) => formatDateIndonesian(dateValue);

  bool get _isPending => (order?['status'] ?? '').toLowerCase() == 'pending';
  bool get _isConfirmed =>
      (order?['status'] ?? '').toLowerCase() == 'confirmed';
  bool get _isOwner => RoleService.isOwner(currentUserRole);
  bool get _isSupplier => RoleService.isSupplier(currentUserRole);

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

  // ── Owner actions ──────────────────────────────────────────────────────

  Future<void> _showEditNotesDialog() async {
    if (!_isPending) return;

    final notesController = TextEditingController(
      text: order?['notes']?.toString() ?? '',
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
      final response = await OrderService.updateOrderNotes(widget.orderId, {
        'notes': notes,
      });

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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
    final qty = parseNum(result['quantity']);
    if (code.isEmpty || qty <= 0) return;
    await _addOrderItem(code, qty);
  }

  Future<void> _addOrderItem(String productCode, double quantity) async {
    setState(() => isProcessing = true);

    try {
      final response = await OrderService.createOrderItems(widget.orderId, {
        'items': [
          {'product_code': productCode, 'quantity': quantity},
        ],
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

    final qtyController = TextEditingController(
      text: item['quantity']?.toString() ?? '',
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
      final response = await OrderService.updateOrderItem(itemId, {
        'quantity': quantity,
      });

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

    final productName =
        item['product_name'] ?? item['product']?['name'] ?? 'item ini';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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

  // ── Supplier actions ───────────────────────────────────────────────────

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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
              backgroundColor: newStatus == 'rejected'
                  ? AppStyle.error
                  : AppStyle.primary,
            ),
            child: Text(buttonText),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => isProcessing = true);

    try {
      final response = await OrderService.updateOrderStatus(widget.orderId, {
        'status': newStatus,
      });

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

  // ── Build ──────────────────────────────────────────────────────────────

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
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: AppStyle.error.withAlpha(120),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Gagal memuat detail pesanan',
                      style: AppStyle.title.copyWith(color: AppStyle.error),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      errorMessage!,
                      style: AppStyle.body.copyWith(
                        color: AppStyle.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadOrderDetail,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppStyle.primary,
                      ),
                      child: const Text('Coba Lagi'),
                    ),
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
          children: [
            if (order == null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Pesanan tidak ditemukan',
                    style: AppStyle.body.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                  ),
                ),
              )
            else ...[
              _buildOrderHeaderCard(statusLabel, statusColor),
              const SizedBox(height: 16),
              if (_isOwner) _buildSupplierCard(),
              if (_isOwner) const SizedBox(height: 16),
              _buildOrderItemsCard(),
              const SizedBox(height: 16),
              _buildOrderSummaryCard(),
              const SizedBox(height: 16),
              if (payment != null) _buildPaymentCard(),
              const SizedBox(height: 16),
              if (order!['notes']?.toString().isNotEmpty == true) ...[
                _buildNotesSection(),
                const SizedBox(height: 16),
              ],
              if (statusHistories.isNotEmpty) _buildStatusHistoryCard(),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  // ── Order Header Card ────────────────────────────────────────────────

  Widget _buildOrderHeaderCard(String statusLabel, Color statusColor) {
    final orderNumber =
        order!['order_number']?.toString() ?? order!['id']?.toString() ?? '-';
    final orderDate = order!['ordered_at'] ?? order!['created_at'];
    final totalPrice = parseNum(order!['total_price']);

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nomor Pesanan',
                        style: AppStyle.caption.copyWith(
                          color: AppStyle.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        orderNumber,
                        style: AppStyle.title.copyWith(
                          fontSize: 20,
                          letterSpacing: -0.4,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor.withAlpha(40)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        statusLabel,
                        style: AppStyle.caption.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _formatDateShort(orderDate),
                        style: AppStyle.caption.copyWith(
                          color: AppStyle.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppStyle.mint.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppStyle.mint.withAlpha(60)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppStyle.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.attach_money_outlined,
                      color: AppStyle.primary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Pesanan',
                          style: AppStyle.caption.copyWith(
                            color: AppStyle.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          NumberFormat.rupiahFormat(totalPrice),
                          style: AppStyle.heading.copyWith(
                            color: AppStyle.primary,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Supplier Card ────────────────────────────────────────────────────

  Widget _buildSupplierCard() {
    final profile = _matchingProfile(order!['supplier_id']?.toString());
    if (profile == null) return const SizedBox.shrink();

    final businessName = profile['business_name']?.toString().isNotEmpty == true
        ? profile['business_name'].toString()
        : 'Supplier';
    final ownerName = profile['name']?.toString().isNotEmpty == true
        ? profile['name'].toString()
        : '';
    final phone = profile['business_phone']?.toString() ?? '';
    final email = profile['business_email']?.toString() ?? '';
    final address = profile['business_address']?.toString() ?? '';
    final logo = profile['business_logo_url']?.toString() ?? '';
    final description = profile['business_description']?.toString() ?? '';

    final hasContact =
        phone.isNotEmpty || email.isNotEmpty || address.isNotEmpty;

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
                // Supplier avatar / logo
                Stack(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppStyle.mint.withAlpha(40),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppStyle.border.withAlpha(80),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: logo.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: logo,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                placeholder: (context, url) => Container(
                                  color: AppStyle.mint.withAlpha(30),
                                  child: const Icon(
                                    Icons.storefront_outlined,
                                    color: AppStyle.primary,
                                    size: 24,
                                  ),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  color: AppStyle.mint.withAlpha(30),
                                  child: const Icon(
                                    Icons.storefront_outlined,
                                    color: AppStyle.textSecondary,
                                    size: 24,
                                  ),
                                ),
                              )
                            : Container(
                                color: AppStyle.mint.withAlpha(30),
                                child: const Icon(
                                  Icons.storefront_outlined,
                                  color: AppStyle.textSecondary,
                                  size: 24,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        businessName,
                        style: AppStyle.title.copyWith(fontSize: 18),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (ownerName.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          ownerName,
                          style: AppStyle.caption.copyWith(
                            color: AppStyle.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (hasContact) ...[
              const SizedBox(height: 16),
              if (phone.isNotEmpty) ...[
                _buildContactRow(Icons.phone_outlined, phone),
                const SizedBox(height: 10),
              ],
              if (email.isNotEmpty) ...[
                _buildContactRow(Icons.email_outlined, email),
                const SizedBox(height: 10),
              ],
              if (address.isNotEmpty) ...[
                _buildContactRow(
                  Icons.location_on_outlined,
                  address,
                  isMultiline: true,
                ),
              ],
            ],
            if (description.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppStyle.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppStyle.border.withAlpha(50)),
                ),
                child: Text(
                  description,
                  style: AppStyle.body.copyWith(
                    color: AppStyle.textSecondary,
                    fontSize: 13,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildContactRow(
    IconData icon,
    String text, {
    bool isMultiline = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: AppStyle.primary.withAlpha(15),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(child: Icon(icon, size: 14, color: AppStyle.primary)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppStyle.body.copyWith(
              color: AppStyle.textPrimary,
              fontSize: 13,
            ),
            maxLines: isMultiline ? 3 : 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ── Order Items Card ─────────────────────────────────────────────────

  Widget _buildOrderItemsCard() {
    final totalQuantity = orderItems.fold<double>(
      0,
      (sum, item) => sum + parseNum(item is Map ? item['quantity'] : null),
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
                  child: Text(
                    'Item Pesanan',
                    style: AppStyle.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (orderItems.isNotEmpty)
                  Text(
                    '${orderItems.length} · ${NumberFormat.formatStock(totalQuantity)} total',
                    style: AppStyle.caption.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (orderItems.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 48,
                      color: AppStyle.textSecondary.withAlpha(100),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Belum ada item dalam pesanan ini',
                      style: AppStyle.body.copyWith(
                        color: AppStyle.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: orderItems.length,
                separatorBuilder: (context, index) =>
                    Divider(height: 1, color: AppStyle.border.withAlpha(80)),
                itemBuilder: (context, index) =>
                    _buildOrderItemCard(orderItems[index]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItemCard(dynamic item) {
    final productName = item['product_name']?.toString().isNotEmpty == true
        ? item['product_name'].toString()
        : '-';
    final productCode = item['product_code']?.toString().isNotEmpty == true
        ? item['product_code'].toString()
        : '';
    final quantity = parseNum(item['quantity']);
    final unit = item['unit_name']?.toString().isNotEmpty == true
        ? item['unit_name'].toString()
        : '';
    final unitPrice = parseNum(item['unit_price']);
    final subtotal = item['subtotal'] == null
        ? (unitPrice * quantity).roundToDouble()
        : parseNum(item['subtotal']);

    // Get product image and category from lookup
    final productData = productCode.isNotEmpty ? _productLookup[productCode] : null;
    final imageUrl = productData?['image_url']?.toString() ?? '';
    final category = productData?['category_name']?.toString().isNotEmpty == true
        ? productData!['category_name'].toString()
        : (item['category_name']?.toString().isNotEmpty == true
            ? item['category_name'].toString()
            : '');

    final canEditItem = _isOwner && _isPending;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: 64,
                      height: 64,
                      color: AppStyle.mint.withAlpha(30),
                      child: const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      width: 64,
                      height: 64,
                      color: AppStyle.mint.withAlpha(30),
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: AppStyle.textSecondary,
                        size: 24,
                      ),
                    ),
                  )
                : Container(
                    width: 64,
                    height: 64,
                    color: AppStyle.mint.withAlpha(30),
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: AppStyle.textSecondary,
                      size: 24,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          // Product info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (category.isNotEmpty)
                  Text(
                    category,
                    style: AppStyle.caption.copyWith(
                      color: AppStyle.secondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 2),
                Text(
                  productName,
                  style: AppStyle.body.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (productCode.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    productCode,
                    style: AppStyle.caption.copyWith(
                      color: AppStyle.textSecondary,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppStyle.primary.withAlpha(15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppStyle.primary.withAlpha(40),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_shipping_outlined,
                            size: 12,
                            color: AppStyle.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${NumberFormat.formatStock(quantity)}${unit.isNotEmpty ? ' $unit' : ''}',
                            style: AppStyle.caption.copyWith(
                              color: AppStyle.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppStyle.border.withAlpha(60),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        NumberFormat.rupiahFormat(unitPrice),
                        style: AppStyle.caption.copyWith(
                          color: AppStyle.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Subtotal
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  NumberFormat.rupiahFormat(subtotal),
                  style: AppStyle.body.copyWith(
                    color: AppStyle.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Edit / Delete
          if (canEditItem) ...[
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => _showUpdateItemQuantityDialog(item),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppStyle.primary.withAlpha(15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.edit_outlined,
                        size: 16,
                        color: AppStyle.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => _deleteOrderItem(item),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppStyle.error.withAlpha(15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.delete_outline,
                        size: 16,
                        color: AppStyle.error,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ── Order Summary Card ───────────────────────────────────────────────

  Widget _buildOrderSummaryCard() {
    final subtotal = orderItems.fold<double>(
      0,
      (sum, item) =>
          sum +
          parseNum(
            item is Map
                ? item['subtotal'] ??
                      (parseNum(item['unit_price']) *
                          parseNum(item['quantity']))
                : null,
          ),
    );
    final totalPrice = parseNum(order!['total_price']);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: AppStyle.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ringkasan Pesanan', style: AppStyle.title),
            const SizedBox(height: 16),
            _summaryRow(
              'Subtotal',
              NumberFormat.rupiahFormat(subtotal),
              isTotal: false,
            ),
            const Divider(height: 24, color: AppStyle.border),
            _summaryRow(
              'Total',
              NumberFormat.rupiahFormat(totalPrice),
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          flex: 2,
          child: Text(
            label,
            style: AppStyle.body.copyWith(
              color: AppStyle.textSecondary,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
              fontSize: isTotal ? 16 : 14,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              value,
              style: AppStyle.body.copyWith(
                color: isTotal ? AppStyle.primary : AppStyle.textPrimary,
                fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
                fontSize: isTotal ? 18 : 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
            ),
          ),
        ),
      ],
    );
  }

  // ── Payment Card ─────────────────────────────────────────────────────

  Widget _buildPaymentCard() {
    if (payment == null) return const SizedBox.shrink();

    final status = payment!['status']?.toString() ?? 'pending';
    final method = payment!['payment_method']?.toString() ?? '';
    final methodDisplay = method.isNotEmpty ? method : '-';
    final amount = parseNum(
      payment!['amount'] ?? payment!['total'] ?? payment!['total_price'],
    );
    final date =
        payment!['paid_at'] ?? payment!['created_at'] ?? payment!['updated_at'];
    final ref = payment!['reference']?.toString() ?? '';

    final statusLabel = _getPaymentStatusLabel(status);
    final statusColor = _getPaymentStatusColor(status);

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
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Icon(
                      _getPaymentStatusIcon(status),
                      color: statusColor,
                      size: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pembayaran',
                        style: AppStyle.caption.copyWith(
                          color: AppStyle.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        statusLabel,
                        style: AppStyle.body.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _paymentInfoRow('Metode', methodDisplay),
            _paymentInfoRow('Jumlah', NumberFormat.rupiahFormat(amount)),
            if (date != null &&
                date.toString().isNotEmpty &&
                date.toString() != 'null') ...[
              _paymentInfoRow('Tanggal', _formatDate(date)),
            ],
            if (ref.isNotEmpty) ...[
              _paymentInfoRow('Referensi', ref.toString()),
            ],
          ],
        ),
      ),
    );
  }

  Widget _paymentInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: AppStyle.caption.copyWith(color: AppStyle.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppStyle.body.copyWith(
                color: AppStyle.textPrimary,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  String _getPaymentStatusLabel(String? status) {
    switch (status?.toLowerCase()) {
      case 'paid':
        return 'Lunas';
      case 'pending':
        return 'Menunggu Pembayaran';
      case 'failed':
        return 'Gagal';
      case 'expired':
        return 'Kadaluarsa';
      default:
        return status ?? '-';
    }
  }

  Color _getPaymentStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'paid':
        return AppStyle.primary;
      case 'pending':
        return AppStyle.accent;
      case 'failed':
        return AppStyle.error;
      case 'expired':
        return AppStyle.textSecondary;
      default:
        return AppStyle.textSecondary;
    }
  }

  IconData _getPaymentStatusIcon(String? status) {
    switch (status?.toLowerCase()) {
      case 'paid':
        return Icons.check_circle_outline;
      case 'pending':
        return Icons.hourglass_empty;
      case 'failed':
        return Icons.error_outline;
      case 'expired':
        return Icons.access_time;
      default:
        return Icons.payment_outlined;
    }
  }

  // ── Notes Section ────────────────────────────────────────────────────

  Widget _buildNotesSection() {
    final notes = order!['notes']?.toString() ?? '';
    final isEditable = _isOwner && _isPending;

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
                Text('Catatan Pesanan', style: AppStyle.title),
                const Spacer(),
                if (isEditable)
                  GestureDetector(
                    onTap: _showEditNotesDialog,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppStyle.primary.withAlpha(15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: AppStyle.primary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppStyle.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppStyle.border.withAlpha(50)),
              ),
              child: Text(
                notes,
                style: AppStyle.body.copyWith(color: AppStyle.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Status History Card ──────────────────────────────────────────────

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
            const SizedBox(height: 16),
            Column(
              children: statusHistories.asMap().entries.map((entry) {
                final index = entry.key;
                final history = entry.value;
                final isLast = index == statusHistories.length - 1;
                return _buildStatusHistoryItem(
                  history,
                  isFirst: index == 0,
                  isLast: isLast,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHistoryItem(
    dynamic history, {
    bool isFirst = false,
    bool isLast = false,
  }) {
    final status =
        history['new_status']?.toString() ??
        history['status']?.toString() ??
        '';
    final statusLabel = _getStatusLabel(status);
    final statusColor = _getStatusColor(status);
    final changedAt = history['created_at'] ?? history['changed_at'];
    final changedBy = history['changed_by']?.toString() ?? 'Sistem';
    final note = history['note']?.toString() ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline connector
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppStyle.white, width: 2),
                ),
              ),
              if (!isLast)
                Container(width: 2, height: 32, color: AppStyle.border),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        statusLabel,
                        style: AppStyle.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _formatDateShort(changedAt),
                        style: AppStyle.caption.copyWith(
                          color: AppStyle.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 12,
                      color: AppStyle.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Oleh: $changedBy',
                        style: AppStyle.caption.copyWith(
                          color: AppStyle.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    note,
                    style: AppStyle.caption.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Bottom Actions ───────────────────────────────────────────────────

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
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          reverse: true,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: actions,
          ),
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
    final bg = isPrimary
        ? AppStyle.primary
        : isDestructive
        ? AppStyle.error
        : AppStyle.white;
    final fg = (isPrimary || isDestructive) ? AppStyle.white : AppStyle.primary;
    final side = (!isPrimary && !isDestructive)
        ? BorderSide(color: AppStyle.primary)
        : BorderSide.none;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 110, minWidth: 72),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(
          label,
          style: AppStyle.caption.copyWith(
            fontWeight: FontWeight.w700,
            color: fg,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          side: side,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        ),
      ),
    );
  }

  // ── Skeletons ────────────────────────────────────────────────────────

  Widget _buildSkeleton() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildCardSkeleton(),
        const SizedBox(height: 16),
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
