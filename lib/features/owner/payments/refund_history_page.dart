import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/navigation/app_bar.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/widgets/status/state_views.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';
import 'package:suplain_application/api/services/payment_service.dart';

class RefundHistoryPage extends StatefulWidget {
  const RefundHistoryPage({super.key});

  @override
  State<RefundHistoryPage> createState() => _RefundHistoryPageState();
}

class _RefundHistoryPageState extends State<RefundHistoryPage> {
  List<dynamic> _refunds = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadRefunds();
  }

  Future<void> _loadRefunds() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await PaymentService.getMyRefunds();
      if (!mounted) return;

      if (response is Map && response['data'] is List) {
        setState(() {
          _refunds = response['data'] as List<dynamic>;
          _isLoading = false;
        });
      } else if (response is List) {
        setState(() {
          _refunds = response;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Format data riwayat refund tidak valid.';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = friendlyErrorMessage(e);
        _isLoading = false;
      });
    }
  }

  String _getStatusLabel(String? status) {
    switch (status?.toLowerCase()) {
      case 'success':
        return 'Berhasil';
      case 'pending':
        return 'Diproses';
      case 'failed':
        return "Failed";
      default:
        return status ?? '-';
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'success':
        return AppStyle.statusPaid;
      case 'pending':
        return AppStyle.statusPending;
      case 'failed':
        return AppStyle.statusRejected;
      default:
        return AppStyle.textSecondary;
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status?.toLowerCase()) {
      case 'success':
        return Icons.check_circle_outline;
      case 'pending':
        return Icons.hourglass_empty;
      case 'failed':
        return Icons.error_outline;
      default:
        return Icons.payment_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: const Appbar(
        showBack: true,
        title: 'Riwayat Refund',
        fallbackLocation: '/home',
        showLogo: false,
      ),
      body: SafeArea(
        child: _isLoading
            ? ListView.builder(
                padding: const EdgeInsets.all(AppStyle.pagePadding),
                itemCount: 6,
                itemBuilder: (_, _) => const _RefundSkeleton(),
              )
            : _errorMessage != null
            ? ErrorState(
                title: 'Gagal Memuat',
                message: _errorMessage!,
                actionLabel: "Try Again",
                onAction: _loadRefunds,
              )
            : _refunds.isEmpty
            ? const EmptyState(
                icon: Icons.money_off_outlined,
                title: 'Belum Ada Riwayat Refund',
                message: 'Riwayat pengembalian dana Anda akan muncul di sini.',
              )
            : RefreshIndicator(
                color: AppStyle.primary,
                onRefresh: _loadRefunds,
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppStyle.pagePadding),
                  itemCount: _refunds.length,
                  itemBuilder: (context, index) =>
                      _buildRefundCard(_refunds[index]),
                ),
              ),
      ),
    );
  }

  Widget _buildRefundCard(dynamic refund) {
    final refundId = refund['id']?.toString() ?? '';
    final amount = parseNum(refund['amount']);
    final status = refund['refund_status']?.toString() ?? 'pending';
    final reason = refund['reason']?.toString() ?? '';
    final createdAt = refund['created_at']?.toString() ?? '';
    final midtransRefundId = refund['midtrans_refund_id']?.toString() ?? '';

    final statusLabel = _getStatusLabel(status);
    final statusColor = _getStatusColor(status);
    final statusIcon = _getStatusIcon(status);

    return Card(
      margin: const EdgeInsets.only(bottom: AppStyle.space3),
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
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(20),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 20),
                ),
                const SizedBox(width: AppStyle.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Refund #$refundId', style: AppStyle.titleMd),
                      if (createdAt.isNotEmpty)
                        Text(
                          formatDateTimeIndonesian(createdAt),
                          style: AppStyle.captionMd.copyWith(
                            color: AppStyle.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(AppStyle.radiusChip),
                  ),
                  child: Text(
                    statusLabel,
                    style: AppStyle.captionLg.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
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
                        "Quantity",
                        style: AppStyle.captionMd.copyWith(
                          color: AppStyle.textSecondary,
                        ),
                      ),
                      Text(
                        NumberFormat.rupiahFormat(amount),
                        style: AppStyle.bodyMdEmphasis.copyWith(
                          color: AppStyle.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (midtransRefundId.isNotEmpty)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'ID Midtrans',
                          style: AppStyle.captionMd.copyWith(
                            color: AppStyle.textSecondary,
                          ),
                        ),
                        Text(
                          midtransRefundId,
                          style: AppStyle.captionMd.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (reason.isNotEmpty) ...[
              const SizedBox(height: AppStyle.space2),
              Text(
                'Alasan: $reason',
                style: AppStyle.captionMd.copyWith(
                  color: AppStyle.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RefundSkeleton extends StatelessWidget {
  const _RefundSkeleton();

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppStyle.space3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyle.radiusCard),
      ),
      color: AppStyle.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppStyle.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SkeletonLoading(
                  height: 36,
                  width: 36,
                  borderRadius: AppStyle.radiusFull,
                ),
                const SizedBox(width: AppStyle.space3),
                Expanded(child: SkeletonLoading(height: 20, width: 120)),
                const SizedBox(width: AppStyle.space3),
                SkeletonLoading(
                  height: 28,
                  width: 80,
                  borderRadius: AppStyle.radiusChip,
                ),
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
            SkeletonLoading(height: 12, width: 200),
          ],
        ),
      ),
    );
  }
}
