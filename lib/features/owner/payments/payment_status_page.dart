import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart';
import 'package:suplain_application/core/widgets/feedback/toast_notification.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';
import 'package:suplain_application/api/services/payment_service.dart';

class PaymentStatusPage extends StatefulWidget {
  final String orderId;
  final int orderAmount;
  final String initialPaymentStatus;
  final Map<String, dynamic> initialPaymentData;

  const PaymentStatusPage({
    super.key,
    required this.orderId,
    required this.orderAmount,
    required this.initialPaymentStatus,
    required this.initialPaymentData,
  });

  @override
  State<PaymentStatusPage> createState() => _PaymentStatusPageState();
}

class _PaymentStatusPageState extends State<PaymentStatusPage> {
  late String _paymentStatus;
  late Map<String, dynamic> _paymentData;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _paymentStatus = widget.initialPaymentStatus;
    _paymentData = widget.initialPaymentData;
  }

  String _getStatusLabel(String? status) {
    switch (status?.toLowerCase()) {
      case 'paid':
        return 'Pembayaran Berhasil';
      case 'pending':
        return 'Menunggu Pembayaran';
      case 'rejected':
        return 'Pembayaran Ditolak';
      case 'expired':
        return 'Pembayaran Kadaluarsa';
      default:
        return 'Status Tidak Diketahui';
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'paid':
        return AppStyle.statusPaid;
      case 'pending':
        return AppStyle.statusPending;
      case 'rejected':
        return AppStyle.statusRejected;
      case 'expired':
        return AppStyle.statusCancelled;
      default:
        return AppStyle.textSecondary;
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status?.toLowerCase()) {
      case 'paid':
        return Icons.check_circle_outline;
      case 'pending':
        return Icons.hourglass_empty;
      case 'rejected':
        return Icons.error_outline;
      case 'expired':
        return Icons.access_time;
      default:
        return Icons.payment_outlined;
    }
  }

  Future<void> _refreshStatus() async {
    setState(() => _isRefreshing = true);

    try {
      final response = await PaymentService.checkPaymentStatus(widget.orderId);
      if (!mounted) return;

      dynamic data;
      if (response is Map && response['data'] is Map) {
        data = response['data'];
      } else if (response is Map) {
        data = response;
      }

      if (data == null) {
        throw Exception('Data pembayaran tidak ditemukan.');
      }

      if (!mounted) return;
      setState(() {
        _paymentStatus = data['payment_status']?.toString() ?? 'pending';
        _paymentData = data;
      });
    } catch (e) {
      if (!mounted) return;
      CustomToast.show(
        context,
        message: friendlyErrorMessage(e),
        icon: Icons.error_outline,
        color: AppStyle.error,
      );
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  void _goToOrderDetail() {
    context.go('/orders/${widget.orderId}');
  }

  void _goToHome() {
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final isPaid = _paymentStatus.toLowerCase() == 'paid';
    final isTerminal =
        isPaid ||
        _paymentStatus.toLowerCase() == 'rejected' ||
        _paymentStatus.toLowerCase() == 'expired';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goToOrderDetail();
      },
      child: Scaffold(
        backgroundColor: AppStyle.background,
        appBar: AppBar(
          toolbarHeight: 56,
          backgroundColor: AppStyle.background,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleSpacing: 24,
          leading: IconButton(
            tooltip: 'Kembali ke pesanan',
            onPressed: _goToOrderDetail,
            icon: const Icon(Icons.arrow_back),
          ),
          title: Text('Status Pembayaran', style: AppStyle.title),
        ),
        body: SafeArea(
          child: RefreshIndicator(
            color: AppStyle.primary,
            onRefresh: _refreshStatus,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppStyle.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildStatusCard(isPaid),
                  const SizedBox(height: AppStyle.sectionGap),
                  _buildPaymentInfoCard(),
                  const SizedBox(height: AppStyle.sectionGap),
                  if (isTerminal)
                    _buildTerminalActions(isPaid)
                  else
                    _buildPendingActions(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(bool isPaid) {
    final statusColor = _getStatusColor(_paymentStatus);
    final statusIcon = _getStatusIcon(_paymentStatus);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppStyle.space8),
      decoration: BoxDecoration(
        color: statusColor.withAlpha(15),
        borderRadius: BorderRadius.circular(AppStyle.radiusCard),
        border: Border.all(color: statusColor.withAlpha(40)),
      ),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
            child: Icon(statusIcon, size: 44, color: Colors.white),
          ),
          const SizedBox(height: AppStyle.space4),
          Text(
            _getStatusLabel(_paymentStatus),
            style: AppStyle.headingLg.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppStyle.space2),
          Text(
            isPaid
                ? 'Pembayaran Anda telah dikonfirmasi. Terima kasih telah berbelanja.'
                : _paymentStatus.toLowerCase() == 'pending'
                ? 'Pembayaran Anda sedang diproses. Silakan periksa kembali nanti.'
                : 'Pembayaran tidak dapat diselesaikan. Silakan coba lagi atau hubungi dukungan.',
            style: AppStyle.bodyMd.copyWith(color: AppStyle.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentInfoCard() {
    final amount = parseNum(_paymentData['amount']).toInt() > 0
        ? parseNum(_paymentData['amount']).toInt()
        : widget.orderAmount;
    final method = _paymentData['payment_method']?.toString() ?? '-';
    final transactionId = _paymentData['transaction_id']?.toString() ?? '';
    final midtransOrderId = _paymentData['midtrans_order_id']?.toString() ?? '';
    final paidAt = _paymentData['updated_at']?.toString() ?? '';

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyle.radiusCard),
      ),
      elevation: 0,
      color: AppStyle.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppStyle.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Detail Pembayaran', style: AppStyle.titleLg),
            const SizedBox(height: AppStyle.itemGap),
            _infoRow('Nomor Pesanan', widget.orderId),
            _infoRow('Jumlah', NumberFormat.rupiahFormat(amount)),
            _infoRow('Metode', method),
            if (transactionId.isNotEmpty)
              _infoRow('ID Transaksi', transactionId),
            if (midtransOrderId.isNotEmpty)
              _infoRow('ID Midtrans', midtransOrderId),
            if (paidAt.isNotEmpty)
              _infoRow('Waktu', formatDateTimeIndonesian(paidAt)),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppStyle.space2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: AppStyle.captionMd.copyWith(color: AppStyle.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppStyle.bodyMd.copyWith(fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingActions() {
    return Column(
      children: [
        AppButtonBuilder(
          button: AppButtonBuilder.primary(
            label: 'Periksa Ulang Status',
            onPressed: _isRefreshing ? null : _refreshStatus,
            isLoading: _isRefreshing,
            size: AppButtonSize.lg,
            icon: Icons.refresh_rounded,
            iconTrailing: true,
          ),
        ),
        const SizedBox(height: AppStyle.space3),
        AppButtonBuilder(
          button: AppButtonBuilder.outline(
            label: 'Kembali ke Pesanan',
            onPressed: _goToOrderDetail,
            size: AppButtonSize.lg,
            borderColor: AppStyle.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildTerminalActions(bool isPaid) {
    return Column(
      children: [
        if (isPaid) ...[
          AppButtonBuilder(
            button: AppButtonBuilder.primary(
              label: 'Lihat Detail Pesanan',
              onPressed: _goToOrderDetail,
              size: AppButtonSize.lg,
              icon: Icons.receipt_long_rounded,
              iconTrailing: true,
            ),
          ),
          const SizedBox(height: AppStyle.space3),
          AppButtonBuilder(
            button: AppButtonBuilder.outline(
              label: 'Kembali ke Beranda',
              onPressed: _goToHome,
              size: AppButtonSize.lg,
              borderColor: AppStyle.primary,
            ),
          ),
        ] else ...[
          AppButtonBuilder(
            button: AppButtonBuilder.primary(
              label: 'Kembali ke Pesanan',
              onPressed: _goToOrderDetail,
              size: AppButtonSize.lg,
              icon: Icons.add_shopping_cart_rounded,
              iconTrailing: true,
            ),
          ),
          const SizedBox(height: AppStyle.space3),
          AppButtonBuilder(
            button: AppButtonBuilder.outline(
              label: 'Kembali ke Beranda',
              onPressed: _goToHome,
              size: AppButtonSize.lg,
              borderColor: AppStyle.primary,
            ),
          ),
        ],
      ],
    );
  }
}
