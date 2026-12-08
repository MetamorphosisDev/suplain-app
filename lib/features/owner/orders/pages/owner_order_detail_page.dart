import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/navigation/app_bar.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/widgets/feedback/toast_notification.dart';
import 'package:suplain_application/core/widgets/status/state_views.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

import 'package:suplain_application/api/services/order_service.dart';
import 'package:suplain_application/api/services/business_service.dart';
import 'package:suplain_application/api/services/product_service.dart';
import 'package:suplain_application/api/services/payment_service.dart';
import 'package:suplain_application/api/services/role_service.dart';

import '../components/product_selection_sheet.dart';

class OwnerOrderDetailPage extends StatefulWidget {
  final String orderId;

  const OwnerOrderDetailPage({super.key, required this.orderId});

  @override
  State<OwnerOrderDetailPage> createState() => _OwnerOrderDetailPageState();
}

class _OwnerOrderDetailPageState extends State<OwnerOrderDetailPage> {
  Map<String, dynamic>? order;
  List<dynamic> orderItems = [];
  List<dynamic> statusHistories = [];
  List<dynamic> businessProfiles = [];
  Map<String, dynamic>? payment;
  Map<String, dynamic> _productLookup = {};

  bool isLoading = true;
  bool isProcessing = false;

  String? errorMessage;
  String? currentUserRole;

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

    if (!mounted) return;

    setState(() => currentUserRole = role);
  }

  Future<void> _loadBusinessProfiles() async {
    try {
      final response = await ApiBusiness.getAllBusinessProfiles();

      if (!mounted) return;

      businessProfiles = parseListResponse(response);
      setState(() {});
    } catch (_) {
      // Profile hanya digunakan untuk informasi supplier.
    }
  }

  Future<void> _loadSupplierProducts() async {
    final supplierId = order?['supplier_id']?.toString();

    if (supplierId == null || supplierId.isEmpty) return;

    try {
      final response = await ProductService.getProductsBySupplier(supplierId);

      if (!mounted) return;

      final products = parseListResponse(response);
      final lookup = <String, dynamic>{};

      for (final product in products) {
        if (product is! Map) continue;

        final code = product['code']?.toString();

        if (code != null && code.isNotEmpty) {
          lookup[code] = Map<String, dynamic>.from(product);
        }
      }

      if (!mounted) return;

      setState(() => _productLookup = lookup);
    } catch (_) {
      // Product lookup hanya digunakan untuk gambar produk.
    }
  }

  Future<void> _loadOrderDetail() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final orderResponse = await OrderService.getOrderById(widget.orderId);

      if (!mounted) return;

      if (orderResponse is Map &&
          orderResponse['success'] == true &&
          orderResponse['data'] is Map) {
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
        errorMessage = friendlyErrorMessage(e);
        isLoading = false;
      });
    }
  }

  // ============================================================
  // PAYMENT
  // Backend mengirim payment_status, bukan hanya status.
  // ============================================================

  Future<void> _loadPayment() async {
    if (order == null) return;

    try {
      dynamic response;

      try {
        response = await PaymentService.checkPaymentStatus(widget.orderId);
      } catch (e) {
        debugPrint('Payment status check failed: $e');

        response = await PaymentService.getPaymentByOrder(widget.orderId);
      }

      if (!mounted || response is! Map) return;

      dynamic paymentData = response['data'] ?? response;

      if (paymentData is Map && paymentData['payment'] is Map) {
        paymentData = paymentData['payment'];
      }

      if (paymentData is! Map) return;

      final paymentResult = Map<String, dynamic>.from(paymentData);

      if (!mounted) return;

      setState(() {
        payment = paymentResult;
      });

      debugPrint(
        'PAYMENT STATUS: '
        '${payment?['payment_status'] ?? payment?['status']}',
      );
    } catch (e) {
      debugPrint('Failed to load payment: $e');
    }
  }

  String _getPaymentStatus() {
    return (payment?['payment_status'] ?? payment?['status'] ?? 'pending')
        .toString()
        .toLowerCase();
  }

  String _getStatusLabel(String? status) {
    return getOrderStatusLabel(status);
  }

  Color _getStatusColor(String? status) {
    return AppStyle.getStatusColor(status);
  }

  String _formatDate(dynamic dateValue) {
    return formatDateTimeIndonesian(dateValue);
  }

  String _formatDateShort(dynamic dateValue) {
    return formatDateIndonesian(dateValue);
  }

  bool get _isPending {
    return (order?['status'] ?? '').toString().toLowerCase() == 'pending';
  }

  bool get _isOwner {
    return RoleService.isOwner(currentUserRole);
  }

  Map<dynamic, dynamic>? _matchingProfile(String? userId) {
    if (userId == null || userId.isEmpty) return null;

    for (final profile in businessProfiles) {
      if (profile is Map && profile['user_id']?.toString() == userId) {
        return profile;
      }
    }

    return null;
  }

  // ============================================================
  // EDIT ORDER NOTES
  // ============================================================

  Future<void> _showEditNotesDialog() async {
    if (!_isPending) return;

    final notesController = TextEditingController(
      text: order?['notes']?.toString() ?? '',
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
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
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppStyle.primary),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _updateOrderNotes(notesController.text.trim());
    }

    notesController.dispose();
  }

  Future<void> _updateOrderNotes(String notes) async {
    if (isProcessing) return;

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
          color: AppStyle.success,
        );

        await _loadOrderDetail();
      } else {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Gagal memperbarui catatan'
              : 'Gagal memperbarui catatan',
        );
      }
    } catch (e) {
      if (!mounted) return;

      CustomToast.show(
        context,
        message: friendlyErrorMessage(e),
        icon: Icons.error,
        color: AppStyle.error,
      );
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  // ============================================================
  // CANCEL ORDER
  // ============================================================

  Future<void> _cancelOrder() async {
    if (!_isPending || isProcessing) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Batalkan Pesanan'),
        content: const Text('Apakah Anda yakin ingin membatalkan pesanan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppStyle.error),
            child: const Text('Batalkan Pesanan'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => isProcessing = true);

    try {
      final response = await OrderService.cancelOrder(widget.orderId);

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        CustomToast.show(
          context,
          message: 'Pesanan berhasil dibatalkan',
          icon: Icons.check_circle,
          color: AppStyle.success,
        );

        await _loadOrderDetail();
        await _loadPayment();
      } else {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Gagal membatalkan pesanan'
              : 'Gagal membatalkan pesanan',
        );
      }
    } catch (e) {
      if (!mounted) return;

      CustomToast.show(
        context,
        message: friendlyErrorMessage(e),
        icon: Icons.error,
        color: AppStyle.error,
      );
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  // ============================================================
  // PAYMENT NAVIGATION
  // ============================================================

  Future<void> _navigateToPayment() async {
    if (order == null || isProcessing) return;

    final totalPrice = parseNum(order!['total_price']);

    await context.push(
      '/payments/${widget.orderId}',
      extra: {'orderAmount': totalPrice},
    );

    if (!mounted) return;

    await _loadPayment();
  }

  // ============================================================
  // ADD ORDER ITEM
  // ============================================================

  Future<void> _showAddItemSheet() async {
    if (!_isPending || !_isOwner || isProcessing) return;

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
    final quantity = parseNum(result['quantity']);

    if (code.isEmpty || quantity <= 0) return;

    await _addOrderItem(code, quantity);
  }

  Future<void> _addOrderItem(String productCode, double quantity) async {
    if (isProcessing) return;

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
          color: AppStyle.success,
        );

        await _loadOrderDetail();
        await _loadSupplierProducts();
      } else {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Gagal menambahkan item'
              : 'Gagal menambahkan item',
        );
      }
    } catch (e) {
      if (!mounted) return;

      CustomToast.show(
        context,
        message: friendlyErrorMessage(e),
        icon: Icons.error,
        color: AppStyle.error,
      );
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  // ============================================================
  // UPDATE ORDER ITEM QUANTITY
  // ============================================================

  Future<void> _showUpdateItemQuantityDialog(dynamic item) async {
    if (!_isPending || !_isOwner || isProcessing) return;

    final itemId = item['id']?.toString();

    if (itemId == null) return;

    final qtyController = TextEditingController(
      text: item['quantity']?.toString() ?? '',
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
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
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppStyle.primary),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      qtyController.dispose();
      return;
    }

    final quantity = double.tryParse(qtyController.text.trim());

    qtyController.dispose();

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
    if (isProcessing) return;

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
          color: AppStyle.success,
        );

        await _loadOrderDetail();
      } else {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Gagal memperbarui item'
              : 'Gagal memperbarui item',
        );
      }
    } catch (e) {
      if (!mounted) return;

      CustomToast.show(
        context,
        message: friendlyErrorMessage(e),
        icon: Icons.error,
        color: AppStyle.error,
      );
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  // ============================================================
  // DELETE ORDER ITEM
  // ============================================================

  Future<void> _deleteOrderItem(dynamic item) async {
    if (!_isPending || !_isOwner || isProcessing) return;

    final itemId = item['id']?.toString();

    if (itemId == null) return;

    final productName =
        item['product_name'] ?? item['product']?['name'] ?? 'item ini';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Item'),
        content: Text('Hapus "$productName" dari pesanan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppStyle.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => isProcessing = true);

    try {
      final response = await OrderService.deleteOrderItem(itemId);

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        CustomToast.show(
          context,
          message: 'Item berhasil dihapus',
          icon: Icons.check_circle,
          color: AppStyle.success,
        );

        await _loadOrderDetail();
      } else {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Gagal menghapus item'
              : 'Gagal menghapus item',
        );
      }
    } catch (e) {
      if (!mounted) return;

      CustomToast.show(
        context,
        message: friendlyErrorMessage(e),
        icon: Icons.error,
        color: AppStyle.error,
      );
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final orderStatus = (order?['status'] ?? '').toString();

    final statusLabel = _getStatusLabel(orderStatus);
    final statusColor = _getStatusColor(orderStatus);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.go('/orders');
        }
      },
      child: Scaffold(
        backgroundColor: AppStyle.background,
        appBar: Appbar(
          showBack: true,
          title: 'Detail Pesanan',
          fallbackLocation: '/orders',
          onBack: () => context.go('/orders'),
        ),
        body: SafeArea(child: _buildBody(statusLabel, statusColor)),
        bottomNavigationBar: _buildBottomActions(),
      ),
    );
  }

  Widget _buildBody(String statusLabel, Color statusColor) {
    if (isLoading) {
      return _buildSkeleton();
    }

    if (errorMessage != null) {
      return RefreshIndicator(
        color: AppStyle.primary,
        onRefresh: _refreshAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ErrorState(
                title: 'Gagal memuat detail pesanan',
                message: errorMessage,
                onAction: _refreshAll,
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppStyle.primary,
      onRefresh: _refreshAll,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (order == null)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Pesanan Tidak Ditemukan',
                    message:
                        'Pesanan yang Anda cari tidak ada atau telah dihapus.',
                  ),
                ),
              )
            else ...[
              _buildOrderHeaderCard(statusLabel, statusColor),
              const SizedBox(height: 16),
              _buildSupplierCard(),
              const SizedBox(height: 16),
              _buildOrderItemsCard(),
              const SizedBox(height: 16),
              _buildOrderSummaryCard(),
              const SizedBox(height: 16),
              if (payment != null) _buildPaymentCard(),
              const SizedBox(height: 16),
              if (isPresent(order!['notes'])) ...[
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

  Future<void> _refreshAll() async {
    await _loadOrderDetail();

    if (!mounted) return;

    await _loadBusinessProfiles();
    await _loadSupplierProducts();
    await _loadPayment();
  }

  // ============================================================
  // ORDER HEADER
  // ============================================================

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

  // ============================================================
  // SUPPLIER
  // ============================================================

  Widget _buildSupplierCard() {
    final profile = _matchingProfile(order!['supplier_id']?.toString());

    if (profile == null) {
      return const SizedBox.shrink();
    }

    final businessName = isPresent(profile['business_name'])
        ? profile['business_name'].toString()
        : 'Supplier';

    final ownerName = isPresent(profile['name'])
        ? profile['name'].toString()
        : '';

    final phone = profile['business_phone']?.toString() ?? '';
    final email = profile['business_email']?.toString() ?? '';
    final address = profile['business_address']?.toString() ?? '';

    final logo = [profile['business_logo_url'], profile['business_image_url']]
        .map((value) => value?.toString().trim() ?? '')
        .firstWhere((value) => value.isNotEmpty, orElse: () => '');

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
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppStyle.mint.withAlpha(40),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppStyle.border.withAlpha(80)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: logo.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: logo,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            placeholder: (context, url) =>
                                _supplierImagePlaceholder(),
                            errorWidget: (context, url, error) =>
                                _supplierImagePlaceholder(),
                          )
                        : _supplierImagePlaceholder(),
                  ),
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
              if (address.isNotEmpty)
                _buildContactRow(
                  Icons.location_on_outlined,
                  address,
                  isMultiline: true,
                ),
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

  Widget _supplierImagePlaceholder() {
    return Container(
      color: AppStyle.mint.withAlpha(30),
      child: const Icon(
        Icons.storefront_outlined,
        color: AppStyle.textSecondary,
        size: 24,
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

  // ============================================================
  // ORDER ITEMS
  // ============================================================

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
                    '${orderItems.length} · '
                    '${NumberFormat.formatStock(totalQuantity)} total',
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
                itemBuilder: (context, index) {
                  return _buildOrderItemCard(orderItems[index]);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItemCard(dynamic item) {
    final productName = isPresent(item['product_name'])
        ? item['product_name'].toString()
        : '-';

    final productCode = isPresent(item['product_code'])
        ? item['product_code'].toString()
        : '';

    final quantity = parseNum(item['quantity']);

    final unit = isPresent(item['unit_name'])
        ? item['unit_name'].toString()
        : '';

    final unitPrice = parseNum(item['unit_price']);

    final subtotal = item['subtotal'] == null
        ? (unitPrice * quantity).roundToDouble()
        : parseNum(item['subtotal']);

    final productData = productCode.isNotEmpty
        ? _productLookup[productCode]
        : null;

    final imageUrl =
        [
              item['image_url'],
              item['product_image_url'],
              productData?['image_url'],
            ]
            .map((value) => value?.toString().trim() ?? '')
            .firstWhere((value) => value.isNotEmpty, orElse: () => '');

    final category = isPresent(productData?['category_name'])
        ? productData!['category_name'].toString()
        : (isPresent(item['category_name'])
              ? item['category_name'].toString()
              : '');

    final canEditItem = _isOwner && _isPending;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => _productImagePlaceholder(),
                    errorWidget: (context, url, error) =>
                        _productImagePlaceholder(),
                  )
                : _productImagePlaceholder(),
          ),
          const SizedBox(width: 12),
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
                            '${NumberFormat.formatStock(quantity)}'
                            '${unit.isNotEmpty ? ' $unit' : ''}',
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
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 105),
                child: Text(
                  NumberFormat.rupiahFormat(subtotal),
                  style: AppStyle.body.copyWith(
                    color: AppStyle.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          if (canEditItem) ...[
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _itemActionButton(
                  icon: Icons.edit_outlined,
                  color: AppStyle.primary,
                  background: AppStyle.primary.withAlpha(15),
                  onTap: () => _showUpdateItemQuantityDialog(item),
                ),
                const SizedBox(height: 6),
                _itemActionButton(
                  icon: Icons.delete_outline,
                  color: AppStyle.error,
                  background: AppStyle.error.withAlpha(15),
                  onTap: () => _deleteOrderItem(item),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _productImagePlaceholder() {
    return Container(
      width: 64,
      height: 64,
      color: AppStyle.mint.withAlpha(30),
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: AppStyle.textSecondary,
        size: 24,
      ),
    );
  }

  Widget _itemActionButton({
    required IconData icon,
    required Color color,
    required Color background,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: isProcessing ? null : onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(child: Icon(icon, size: 16, color: color)),
      ),
    );
  }

  // ============================================================
  // ORDER SUMMARY
  // ============================================================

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
            _summaryRow('Subtotal', NumberFormat.rupiahFormat(subtotal)),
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

  // ============================================================
  // PAYMENT CARD
  // ============================================================

  Widget _buildPaymentCard() {
    if (payment == null) {
      return const SizedBox.shrink();
    }

    final status = _getPaymentStatus();

    final method = payment!['payment_method']?.toString() ?? '';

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
            _paymentInfoRow('Metode', method.isNotEmpty ? method : '-'),
            _paymentInfoRow('Jumlah', NumberFormat.rupiahFormat(amount)),
            if (date != null &&
                date.toString().isNotEmpty &&
                date.toString() != 'null')
              _paymentInfoRow('Tanggal', _formatDate(date)),
            if (ref.isNotEmpty) _paymentInfoRow('Referensi', ref),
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

      case 'waiting_verification':
        return 'Menunggu Verifikasi';

      case 'failed':
      case 'rejected':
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
        return AppStyle.statusPaid;

      case 'pending':
      case 'waiting_verification':
        return AppStyle.statusPending;

      case 'failed':
      case 'rejected':
        return AppStyle.statusRejected;

      case 'expired':
        return AppStyle.statusCancelled;

      default:
        return AppStyle.textSecondary;
    }
  }

  IconData _getPaymentStatusIcon(String? status) {
    switch (status?.toLowerCase()) {
      case 'paid':
        return Icons.check_circle_outline;

      case 'pending':
      case 'waiting_verification':
        return Icons.hourglass_empty;

      case 'failed':
      case 'rejected':
        return Icons.error_outline;

      case 'expired':
        return Icons.access_time;

      default:
        return Icons.payment_outlined;
    }
  }

  // ============================================================
  // NOTES
  // ============================================================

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
                      child: const Center(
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

  // ============================================================
  // STATUS HISTORY
  // ============================================================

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

                return _buildStatusHistoryItem(
                  history,
                  isFirst: index == 0,
                  isLast: index == statusHistories.length - 1,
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
                    const Icon(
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

  // ============================================================
  // BOTTOM ACTIONS
  // ============================================================

  Widget _buildBottomActions() {
    final isPending = _isPending;
    final isOwner = _isOwner;

    final isConfirmed =
        (order?['status'] ?? '').toString().toLowerCase() == 'confirmed';

    final paymentStatus = _getPaymentStatus();

    final shouldShowPay =
        isOwner &&
        isConfirmed &&
        paymentStatus != 'paid' &&
        (payment == null ||
            paymentStatus == 'pending' ||
            paymentStatus == 'rejected' ||
            paymentStatus == 'expired' ||
            paymentStatus == 'failed');

    if (isProcessing) {
      return SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppStyle.white,
            border: Border(top: BorderSide(color: AppStyle.border)),
          ),
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppStyle.primary,
            ),
          ),
        ),
      );
    }

    final actions = <Widget>[];

    if (shouldShowPay) {
      actions.addAll([
        _buildActionButton(
          icon: Icons.payment_outlined,
          label: 'Bayar Sekarang',
          onPressed: _navigateToPayment,
          isPrimary: true,
        ),
        const SizedBox(width: 10),
      ]);
    }

    if (isOwner && isPending) {
      actions.addAll([
        _buildActionButton(
          icon: Icons.edit_outlined,
          label: 'Catatan',
          onPressed: _showEditNotesDialog,
        ),
        const SizedBox(width: 10),
        _buildActionButton(
          icon: Icons.add_shopping_cart_outlined,
          label: 'Tambah',
          onPressed: _showAddItemSheet,
        ),
        const SizedBox(width: 10),
        _buildActionButton(
          icon: Icons.cancel_outlined,
          label: 'Batal',
          onPressed: _cancelOrder,
          isDestructive: true,
        ),
      ]);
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
    final variant = isPrimary
        ? AppButtonVariant.primary
        : isDestructive
        ? AppButtonVariant.destructive
        : AppButtonVariant.outline;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 160, minWidth: 80),
      child: AppButtonBuilder(
        button: AppButton(
          label: label,
          onPressed: onPressed,
          icon: icon,
          variant: variant,
          size: AppButtonSize.xs,
          width: double.infinity,
        ),
      ),
    );
  }

  // ============================================================
  // SKELETON
  // ============================================================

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
