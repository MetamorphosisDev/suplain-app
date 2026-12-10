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
        message: 'Refund request submitted successfully.',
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
        title: 'Request a Refund',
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
                Text('Refund Details', style: AppStyle.titleLg),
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
          Text('Payment Information', style: AppStyle.titleMd),
          const SizedBox(height: AppStyle.itemGap),
          _infoRow('Order Number', widget.orderId),
          _infoRow(
            'Maximum Refund',
            NumberFormat.rupiahFormat(widget.maxAmount),
          ),
          _infoRow('Status', 'Only paid transactions are eligible for refunds.'),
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
      label: 'Refund Amount (IDR)',
      hintText: 'Enter amount',
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Amount is required';
        }
        final amount = int.tryParse(value.trim());
        if (amount == null || amount <= 0) {
          return 'Enter a valid amount';
        }
        if (amount > widget.maxAmount) {
          return 'Amount exceeds the maximum refundable amount';
        }
        return null;
      },
    );
  }

  Widget _buildReasonField() {
    return AppTextField(
      controller: _reasonController,
      label: 'Refund Reason',
      hintText: 'e.g. Item not as described, incorrect delivery, etc.',
      maxLines: 3,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'A refund reason is required';
        }
        if (value.trim().length < 10) {
          return 'Reason must contain at least 10 characters.';
        }
        return null;
      },
    );
  }

  Widget _buildSubmitButton() {
    return AppButtonBuilder(
      button: AppButtonBuilder.primary(
        label: 'Submit Refund Request',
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
                'Important Notes',
                style: AppStyle.bodyMdEmphasis.copyWith(
                  color: AppStyle.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppStyle.space2),
          Text(
            '• Refunds are processed through Midtrans to the original payment method.\n'
            '• Processing usually takes 1–7 business days, depending on the bank or e-wallet.\n'
            '• Funds will be returned to the original bank account or e-wallet.\n'
            '• The supplier is not involved in the refund process (Suplain manages the funds).\n'
            '• Refund history is available in the Refund History section.',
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
