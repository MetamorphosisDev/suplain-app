import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';
import 'package:suplain_application/core/widgets/navigation/app_bar.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart';
import 'package:suplain_application/core/widgets/inputs/app_text_field.dart';
import 'package:suplain_application/core/widgets/feedback/toast_notification.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/api/services/payment_service.dart';

class RefundRequestPage extends StatefulWidget {
  final String paymentId;
  final int maxAmount;
  final String orderId;

  const RefundRequestPage({
    super.key,
    required this.paymentId,
    required this.maxAmount,
    required this.orderId,
  });

  @override
  State<RefundRequestPage> createState() => _RefundRequestPageState();
}

class _RefundRequestPageState extends State<RefundRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _amountController.text = widget.maxAmount.toString();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submitRefund() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final amount = int.parse(_amountController.text);
      await PaymentService.createRefund(
        paymentId: widget.paymentId,
        amount: amount,
        reason: _reasonController.text.trim().isEmpty
            ? null
            : _reasonController.text.trim(),
      );

      if (!mounted) return;
      CustomToast.show(
        context,
        message: 'Permintaan pengembalian dana berhasil dikirim.',
        icon: Icons.check_circle_outline,
        color: AppStyle.success,
      );
      context.pop(true);
    } catch (e) {
      if (!mounted) return;
      CustomToast.show(
        context,
        message: friendlyErrorMessage(e),
        icon: Icons.error_outline,
        color: AppStyle.error,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: const Appbar(
        showBack: true,
        title: 'Minta Pengembalian Dana',
        showLogo: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppStyle.pagePadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoCard(),
                const SizedBox(height: AppStyle.sectionGap),
                Text('Detail Refund', style: AppStyle.titleLg),
                const SizedBox(height: AppStyle.itemGap),
                _buildAmountField(),
                const SizedBox(height: AppStyle.itemGap),
                _buildReasonField(),
                const SizedBox(height: AppStyle.sectionGap),
                _buildSubmitButton(),
                const SizedBox(height: AppStyle.space3),
                _buildInfoText(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppStyle.cardPadding),
      decoration: BoxDecoration(
        color: AppStyle.surface,
        borderRadius: BorderRadius.circular(AppStyle.radiusCard),
        border: Border.all(color: AppStyle.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Informasi Pembayaran', style: AppStyle.titleMd),
          const SizedBox(height: AppStyle.itemGap),
          _infoRow('Nomor Pesanan', widget.orderId),
          _infoRow(
            'Maksimal Refund',
            NumberFormat.rupiahFormat(widget.maxAmount),
          ),
          _infoRow('Status', 'Hanya pembayaran lunas yang bisa dikembalikan'),
        ],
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
            width: 120,
            child: Text(
              label,
              style: AppStyle.bodyMd.copyWith(color: AppStyle.textSecondary),
            ),
          ),
          Expanded(child: Text(value, style: AppStyle.bodyMdEmphasis)),
        ],
      ),
    );
  }

  Widget _buildAmountField() {
    return AppTextField(
      controller: _amountController,
      label: 'Jumlah Refund (Rp)',
      hintText: 'Masukkan nominal',
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Nominal harus diisi';
        }
        final amount = int.tryParse(value.trim());
        if (amount == null || amount <= 0) {
          return 'Nominal tidak valid';
        }
        if (amount > widget.maxAmount) {
          return 'Nominal melebihi maksimal refund';
        }
        return null;
      },
    );
  }

  Widget _buildReasonField() {
    return AppTextField(
      controller: _reasonController,
      label: 'Alasan Refund',
      hintText: 'Contoh: Barang tidak sesuai, salah kirim, dll',
      maxLines: 3,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Alasan refund harus diisi';
        }
        if (value.trim().length < 10) {
          return 'Alasan minimal 10 karakter';
        }
        return null;
      },
    );
  }

  Widget _buildSubmitButton() {
    return AppButtonBuilder(
      button: AppButtonBuilder.primary(
        label: 'Kirim Permintaan Refund',
        onPressed: _isLoading ? null : _submitRefund,
        isLoading: _isLoading,
        size: AppButtonSize.lg,
        icon: Icons.send_rounded,
        iconTrailing: true,
      ),
    );
  }

  Widget _buildInfoText() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppStyle.cardPadding),
      decoration: BoxDecoration(
        color: AppStyle.primary.withAlpha(15),
        borderRadius: BorderRadius.circular(AppStyle.radiusCard),
        border: Border.all(color: AppStyle.primary.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: AppStyle.primary, size: 20),
              const SizedBox(width: AppStyle.space2),
              Text(
                'Catatan Penting',
                style: AppStyle.bodyMdEmphasis.copyWith(
                  color: AppStyle.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppStyle.space2),
          Text(
            '• Refund akan diproses melalui Midtrans ke metode pembayaran asli\n'
            '• Proses biasanya memakan waktu 1-7 hari kerja tergantung bank/e-wallet\n'
            '• Dana akan dikembalikan ke rekening/e-wallet yang digunakan bayar\n'
            '• Supplier tidak terlibat dalam proses refund dana (Suplain mengelola dana)\n'
            '• Riwayat refund dapat dilihat di menu Riwayat Refund',
            style: AppStyle.bodySm.copyWith(
              color: AppStyle.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
