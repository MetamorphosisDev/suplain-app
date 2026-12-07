import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/navigation/app_bar.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/widgets/status/state_views.dart';
import 'package:suplain_application/core/widgets/status/status_badge.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';
import 'package:suplain_application/api/services/payment_service.dart';

class PaymentHistoryPage extends StatefulWidget {
  const PaymentHistoryPage({super.key});

  @override
  State<PaymentHistoryPage> createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPage> {
  List<dynamic> _payments = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await PaymentService.getPaymentsHistory();
      if (!mounted) return;

      if (response is Map && response['data'] is List) {
        setState(() {
          _payments = response['data'] as List<dynamic>;
          _isLoading = false;
        });
      } else if (response is List) {
        setState(() {
          _payments = response;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Format data riwayat pembayaran tidak valid.';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: const Appbar(
        showBack: true,
        title: 'Riwayat Pembayaran',
        fallbackLocation: '/home',
        showLogo: false,
      ),
      body: SafeArea(
        child: _isLoading
            ? ListView.builder(
                padding: const EdgeInsets.all(AppStyle.pagePadding),
                itemCount: 6,
                itemBuilder: (_, _) => const _PaymentHistorySkeleton(),
              )
            : _errorMessage != null
                ? ErrorState(
                    title: 'Gagal Memuat',
                    message: _errorMessage!,
                    actionLabel: 'Coba Lagi',
                    onAction: _loadPayments,
                  )
                : _payments.isEmpty
                    ? const EmptyState(
                        icon: Icons.payment_outlined,
                        title: 'Belum Ada Riwayat Pembayaran',
                        message:
                            'Riwayat pembayaran Anda akan muncul di sini setelah melakukan transaksi.',
                      )
                    : RefreshIndicator(
                        color: AppStyle.primary,
                        onRefresh: _loadPayments,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(AppStyle.pagePadding),
                          itemCount: _payments.length,
                          itemBuilder: (context, index) =>
                              _buildPaymentCard(_payments[index]),
                        ),
                      ),
      ),
    );
  }

  Widget _buildPaymentCard(dynamic payment) {
    final paymentId = payment['id']?.toString() ?? '';
    final orderNumber = payment['order_number']?.toString() ?? paymentId;
    final amount = parseNum(payment['amount']);
    final status = payment['payment_status']?.toString() ?? 'pending';
    final method = payment['payment_method']?.toString() ?? '-';
    final transactionId = payment['transaction_id']?.toString() ?? '';
    final createdAt = payment['created_at']?.toString() ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: AppStyle.space3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppStyle.radiusCard)),
      elevation: 0,
      color: AppStyle.surface,
      child: InkWell(
        onTap: () => _showPaymentDetail(payment),
        borderRadius: BorderRadius.circular(AppStyle.radiusCard),
        child: Padding(
          padding: const EdgeInsets.all(AppStyle.cardPadding),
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
                          orderNumber,
                          style: AppStyle.titleMd,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (createdAt.isNotEmpty) ...[
                          const SizedBox(height: AppStyle.space1),
                          Text(
                            formatDateTimeIndonesian(createdAt),
                            style: AppStyle.captionMd.copyWith(
                              color: AppStyle.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  StatusBadge(status: status),
                ],
              ),
              const SizedBox(height: AppStyle.space3),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Metode',
                          style: AppStyle.captionMd.copyWith(
                            color: AppStyle.textSecondary,
                          ),
                        ),
                        Text(
                          method,
                          style: AppStyle.bodyMdEmphasis,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Jumlah',
                          style: AppStyle.captionMd.copyWith(
                            color: AppStyle.textSecondary,
                          ),
                        ),
                        Text(
                          NumberFormat.rupiahFormat(amount),
                          style: AppStyle.bodyMdEmphasis.copyWith(
                            color: AppStyle.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (transactionId.isNotEmpty) ...[
                const SizedBox(height: AppStyle.space2),
                Text(
                  'ID Transaksi: $transactionId',
                  style: AppStyle.captionMd.copyWith(color: AppStyle.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showPaymentDetail(dynamic payment) {
    final paymentId = payment['id']?.toString() ?? '';
    final orderId = payment['order_number']?.toString() ?? paymentId;
    final amount = parseNum(payment['amount']);
    final status = payment['payment_status']?.toString() ?? 'pending';
    final method = payment['payment_method']?.toString() ?? '-';
    final transactionId = payment['transaction_id']?.toString() ?? '';
    final midtransOrderId = payment['midtrans_order_id']?.toString() ?? '';
    final createdAt = payment['created_at']?.toString() ?? '';
    final updatedAt = payment['updated_at']?.toString() ?? '';

    final isPaid = status.toLowerCase() == 'paid';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(AppStyle.pagePadding),
        padding: const EdgeInsets.all(AppStyle.cardPadding),
        decoration: BoxDecoration(
          color: AppStyle.surface,
          borderRadius: BorderRadius.circular(AppStyle.radiusSheet),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Detail Pembayaran',
                    style: AppStyle.titleLg,
                  ),
                ),
                StatusBadge(status: status),
              ],
            ),
            const SizedBox(height: AppStyle.itemGap),
            _detailRow('Nomor Pesanan', orderId),
            _detailRow('Metode', method),
            _detailRow('Jumlah', NumberFormat.rupiahFormat(amount)),
            if (transactionId.isNotEmpty) _detailRow('ID Transaksi', transactionId),
            if (midtransOrderId.isNotEmpty) _detailRow('ID Midtrans', midtransOrderId),
            _detailRow('Dibuat', formatDateTimeIndonesian(createdAt)),
            _detailRow('Diperbarui', formatDateTimeIndonesian(updatedAt)),
            const SizedBox(height: AppStyle.space4),
            if (isPaid) ...[
              SizedBox(
                width: double.infinity,
                child: AppButtonBuilder(
                  button: AppButtonBuilder.outline(
                    label: 'Minta Refund',
                    onPressed: () {
                      Navigator.pop(context);
                      context.push(
                        '/refund/request',
                        extra: {
                          'paymentId': paymentId,
                          'maxAmount': amount,
                          'orderId': orderId,
                        },
                      );
                    },
                    size: AppButtonSize.md,
                    borderColor: AppStyle.accent,
                    foregroundColor: AppStyle.accent,
                  ),
                ),
              ),
              const SizedBox(height: AppStyle.space2),
            ],
            SizedBox(
              width: double.infinity,
              child: AppButtonBuilder(
                button: AppButtonBuilder.outline(
                  label: 'Tutup',
                  onPressed: () => Navigator.pop(context),
                  size: AppButtonSize.md,
                  borderColor: AppStyle.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppStyle.space2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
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
}

class _PaymentHistorySkeleton extends StatelessWidget {
  const _PaymentHistorySkeleton();

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppStyle.space3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppStyle.radiusCard)),
      color: AppStyle.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppStyle.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: SkeletonLoading(height: 18, width: 120)),
                const SizedBox(width: AppStyle.space3),
                SkeletonLoading(height: 28, width: 80, borderRadius: 8),
              ],
            ),
            const SizedBox(height: AppStyle.space3),
            Row(
              children: [
                Expanded(child: SkeletonLoading(height: 14, width: 60)),
                const SizedBox(width: AppStyle.space3),
                Expanded(child: SkeletonLoading(height: 18, width: 100)),
              ],
            ),
            const SizedBox(height: AppStyle.space2),
            SkeletonLoading(height: 12, width: 140),
          ],
        ),
      ),
    );
  }
}