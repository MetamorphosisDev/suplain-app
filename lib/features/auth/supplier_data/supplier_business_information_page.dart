import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/routing/app_routes.dart';
import 'package:suplain_application/api/services/business_service.dart';
import 'package:suplain_application/core/widgets/feedback/toast_notification.dart';
import 'package:suplain_application/features/auth/supplier_data/onboarding_progress.dart';

class SupplierBusinessInformationPage extends StatefulWidget {
  final int establishedYear;

  const SupplierBusinessInformationPage({
    super.key,
    required this.establishedYear,
  });

  @override
  State<SupplierBusinessInformationPage> createState() =>
      _SupplierBusinessInformationPageState();
}

class _SupplierBusinessInformationPageState
    extends State<SupplierBusinessInformationPage> {
  final _formKey = GlobalKey<FormState>();

  final _storyController = TextEditingController();
  final _fieldController = TextEditingController();
  final _productsController = TextEditingController();
  final _revenueController = TextEditingController();
  final _employeeController = TextEditingController();
  final _goalsController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _storyController.dispose();
    _fieldController.dispose();
    _productsController.dispose();
    _revenueController.dispose();
    _employeeController.dispose();
    _goalsController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value, String label) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label is required.';

    final limits = <String, int>{
      'Business story': 2000,
      'Business field': 100,
      'Main Products': 1000,
      'Business goals': 1000,
    };
    final limit = limits[label];
    if (limit != null && text.length > limit) {
      return '$label cannot exceed $limit characters.';
    }
    return null;
  }

  String? _numberValidator(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }

    final number = int.tryParse(value.trim());

    if (number == null || number < 0) {
      return '$label must be a non-negative integer.';
    }
    if (number > 9007199254740991) {
      return '$label exceeds the supported limit.';
    }
    if (label == 'Number of employees' && number > 1000000) {
      return 'Number of employees cannot exceed 1,000,000.';
    }

    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await ApiBusiness.createBusinessInformation({
        'business_story': _storyController.text.trim(),
        'business_field': _fieldController.text.trim(),
        'main_products': _productsController.text.trim(),
        'established_year': widget.establishedYear,
        'average_monthly_revenue': int.parse(_revenueController.text.trim()),
        'employee_count': int.parse(_employeeController.text.trim()),
        'business_goals': _goalsController.text.trim(),
      });

      if (!mounted) return;

      CustomToast.show(
        context,
        message: 'Business information saved successfully.',
        icon: Icons.check_circle,
        color: AppStyle.success,
      );

      context.go(AppRoutes.home);
    } catch (e) {
      if (!mounted) return;

      CustomToast.show(
        context,
        message: e.toString(),
        icon: Icons.error,
        color: AppStyle.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: AppBar(
        backgroundColor: AppStyle.background,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Supplier Registration',
          style: TextStyle(
            color: AppStyle.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const OnboardingProgress(currentStep: 2),
              const SizedBox(height: 32),

              Text(
                'Business Information',
                style: TextStyle(
                  color: AppStyle.textPrimary,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tell us more about your business and business activities.',
                style: TextStyle(
                  color: AppStyle.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),

              _sectionTitle('About Your Business'),
              _field(
                label: 'Business Story',
                hint: 'Tell us about your business journey',
                controller: _storyController,
                maxLines: 4,
                validator: (v) => _requiredValidator(v, 'Business story'),
              ),
              _field(
                label: 'Business Field',
                hint: 'Example: Food ingredient distribution',
                controller: _fieldController,
                validator: (v) => _requiredValidator(v, 'Business field'),
              ),
              _field(
                label: 'Main Products',
                hint: 'Example: Flour, sugar, cooking oil',
                controller: _productsController,
                maxLines: 3,
                validator: (v) => _requiredValidator(v, 'Main Products'),
              ),

              const SizedBox(height: 12),
              _sectionTitle('Business Statistics'),
              _readOnlyYear(),
              _field(
                label: 'Average Monthly Revenue (IDR)',
                hint: 'Example: 10000000',
                controller: _revenueController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) => _numberValidator(v, 'Average monthly revenue'),
              ),
              _field(
                label: 'Number of Employees',
                hint: 'Example: 5',
                controller: _employeeController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) => _numberValidator(v, 'Number of employees'),
              ),

              const SizedBox(height: 12),
              _sectionTitle('Business Goals'),
              _field(
                label: 'Business Goals',
                hint: 'What are your goals for this business?',
                controller: _goalsController,
                maxLines: 4,
                validator: (v) => _requiredValidator(v, 'Business goals'),
              ),

              const SizedBox(height: 32),
              _submitButton(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Text(
        title,
        style: TextStyle(
          color: AppStyle.primary,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _readOnlyYear() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Established Year',
            style: TextStyle(
              color: AppStyle.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: widget.establishedYear.toString(),
            readOnly: true,
            decoration: _inputDecoration('Established year'),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required String label,
    required String hint,
    required TextEditingController controller,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppStyle.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            maxLines: maxLines,
            inputFormatters: inputFormatters,
            style: TextStyle(color: AppStyle.textPrimary, fontSize: 14),
            decoration: _inputDecoration(hint),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: AppStyle.textSecondary.withValues(alpha: 0.8),
        fontSize: 13,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppStyle.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppStyle.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppStyle.primary, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppStyle.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppStyle.error, width: 1.4),
      ),
    );
  }

  Widget _submitButton() {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppStyle.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Complete Registration',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.check_circle_outline, size: 18),
                ],
              ),
      ),
    );
  }
}
