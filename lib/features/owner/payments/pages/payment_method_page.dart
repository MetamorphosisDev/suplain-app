import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/navigation/app_bar.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart';
import 'package:suplain_application/core/widgets/feedback/toast_notification.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';
import 'package:suplain_application/api/services/payment_service.dart';

class PaymentMethodPage extends StatefulWidget {
  final String orderId;
  final int orderAmount;

  const PaymentMethodPage({
    super.key,
    required this.orderId,
    required this.orderAmount,
  });

  @override
  State<PaymentMethodPage> createState() => _PaymentMethodPageState();
}

class _PaymentMethodPageState extends State<PaymentMethodPage> {
  bool _isCreatingPayment = false;

  Future<void> _startPayment() async {
    if (_isCreatingPayment) return;
    setState(() => _isCreatingPayment = true);

    try {
      final orderId = parseInt(widget.orderId);
      if (orderId <= 0) throw Exception('ID pesanan tidak valid.');

      final response = await PaymentService.createPayment(
        orderId: widget.orderId,
      );
      if (!mounted) return;

      dynamic data;
      if (response is Map && response['data'] is Map) {
        data = response['data'];
      } else if (response is Map) {
        data = response;
      }
      if (data is! Map) throw Exception('Data pembayaran tidak valid.');

      final redirectUrl = data['redirect_url']?.toString() ?? '';
      if (redirectUrl.isEmpty || Uri.tryParse(redirectUrl)?.hasScheme != true) {
        throw Exception('URL pembayaran Midtrans tidak tersedia.');
      }

      context.push(
        '/payments/${widget.orderId}/processing',
        extra: {'orderAmount': widget.orderAmount, 'redirectUrl': redirectUrl},
      );
    } catch (error) {
      if (!mounted) return;
      CustomToast.show(
        context,
        message: error.toString().replaceFirst('Exception: ', ''),
        icon: Icons.error_outline,
        color: AppStyle.error,
      );
    } finally {
      if (mounted) setState(() => _isCreatingPayment = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/orders/${widget.orderId}');
      },
      child: Scaffold(
        backgroundColor: AppStyle.background,
        appBar: Appbar(
          showBack: true,
          title: 'Pembayaran',
          showLogo: false,
          fallbackLocation: '/orders/${widget.orderId}',
          onBack: () => context.go('/orders/${widget.orderId}'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppStyle.pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppStyle.cardPadding),
                  decoration: BoxDecoration(
                    color: AppStyle.surface,
                    borderRadius: BorderRadius.circular(AppStyle.radiusCard),
                    border: Border.all(color: AppStyle.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ringkasan Pesanan', style: AppStyle.titleLg),
                      const SizedBox(height: AppStyle.itemGap),
                      Text(
                        'Nomor Pesanan',
                        style: AppStyle.captionMd.copyWith(
                          color: AppStyle.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppStyle.space1),
                      Text(widget.orderId, style: AppStyle.bodyMdEmphasis),
                      const SizedBox(height: AppStyle.space3),
                      Text(
                        'Total Pembayaran',
                        style: AppStyle.captionMd.copyWith(
                          color: AppStyle.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppStyle.space1),
                      Text(
                        NumberFormat.rupiahFormat(widget.orderAmount),
                        style: AppStyle.headingLg.copyWith(
                          color: AppStyle.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppStyle.space4),
                Container(
                  padding: const EdgeInsets.all(AppStyle.cardPadding),
                  decoration: BoxDecoration(
                    color: AppStyle.mint,
                    borderRadius: BorderRadius.circular(AppStyle.radiusCard),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        color: AppStyle.primary,
                      ),
                      const SizedBox(width: AppStyle.space3),
                      Expanded(
                        child: Text(
                          'Pilih metode pembayaran langsung di halaman aman Midtrans. Suplain tidak meminta Anda memilih metode pembayaran di halaman terpisah.',
                          style: AppStyle.bodyMd.copyWith(
                            color: AppStyle.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppStyle.space6),
                AppButtonBuilder(
                  button: AppButtonBuilder.primary(
                    label: 'Lanjutkan ke Midtrans',
                    onPressed: _isCreatingPayment ? null : _startPayment,
                    isLoading: _isCreatingPayment,
                    size: AppButtonSize.lg,
                    icon: Icons.arrow_forward_rounded,
                    iconTrailing: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
