import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/routing/app_routes.dart';
import 'package:suplain_application/api/services/business_service.dart';
import 'package:suplain_application/core/widgets/feedback/toast_notification.dart';
import 'package:suplain_application/features/auth/supplier_data/onboarding_progress.dart';

class SupplierBusinessProfilePage extends StatefulWidget {
  const SupplierBusinessProfilePage({super.key});

  @override
  State<SupplierBusinessProfilePage> createState() =>
      _SupplierBusinessProfilePageState();
}

class _SupplierBusinessProfilePageState
    extends State<SupplierBusinessProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final _businessNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _villageController = TextEditingController();
  final _districtController = TextEditingController();

  DateTime? _establishedDate;
  bool _isLoading = false;

  @override
  void dispose() {
    _businessNameController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _villageController.dispose();
    _districtController.dispose();
    super.dispose();
  }

  Future<void> _selectEstablishedDate() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: _establishedDate ?? now,
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Select Business Established Date',
    );

    if (selected != null) {
      setState(() => _establishedDate = selected);
    }
  }

  String? _requiredValidator(String? value, String label) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label is required.';

    final limits = <String, int>{
      'Business name': 150,
      'Business description': 2000,
      'Business category': 100,
      'Phone number': 20,
      'Business address': 1000,
      'Village': 100,
      'District': 100,
    };
    final limit = limits[label];
    if (limit != null && text.length > limit) {
      return '$label cannot exceed $limit characters.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_establishedDate == null) {
      CustomToast.show(
        context,
        message: 'Please select the business establishment date.',
        icon: Icons.warning,
        color: AppStyle.accent,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await ApiBusiness.createBusinessProfile({
        'business_name': _businessNameController.text.trim(),
        'business_description': _descriptionController.text.trim(),
        'business_category': _categoryController.text.trim(),
        'established_date': DateFormat('yyyy-MM-dd').format(_establishedDate!),
        if (_emailController.text.trim().isNotEmpty)
          'business_email': _emailController.text.trim(),
        'business_phone': _phoneController.text.trim(),
        'business_address': _addressController.text.trim(),
        'village': _villageController.text.trim(),
        'district': _districtController.text.trim(),
        'city': 'Depok',
        'province': 'Jawa Barat',
      });

      if (!mounted) return;

      final data = response['data'];

      if (data == null || data is! Map || data['id'] == null) {
        throw Exception('Business profile ID was not found in the API response.');
      }

      CustomToast.show(
        context,
        message: 'Business profile saved successfully.',
        icon: Icons.check_circle,
        color: AppStyle.success,
      );

      context.go(
        AppRoutes.supplierBusinessInformation,
        extra: _establishedDate!.year,
      );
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
        leading: IconButton(
          onPressed: () => context.go(AppRoutes.login),
          icon: const Icon(Icons.arrow_back),
          color: AppStyle.textPrimary,
        ),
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
              const OnboardingProgress(currentStep: 1),
              const SizedBox(height: 32),

              Text(
                'Tell Us About Your Business',
                style: TextStyle(
                  color: AppStyle.textPrimary,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Complete your business profile so customers can get to know your business.',
                style: TextStyle(
                  color: AppStyle.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),

              _sectionTitle('Business Identity'),
              _field(
                label: 'Business Name',
                hint: 'Enter your business name',
                controller: _businessNameController,
                validator: (v) => _requiredValidator(v, 'Business name'),
              ),
              _field(
                label: 'Business Description',
                hint: 'Describe your business',
                controller: _descriptionController,
                maxLines: 3,
                validator: (v) => _requiredValidator(v, 'Business description'),
              ),
              _field(
                label: 'Business Category',
                hint: 'e.g., Staple Goods',
                controller: _categoryController,
                validator: (v) => _requiredValidator(v, 'Business category'),
              ),

              const SizedBox(height: 12),
              _sectionTitle('Business Contact'),
              _field(
                label: 'Email Usaha',
                hint: 'business@example.com (Optional)',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  final email = v?.trim() ?? '';

                  if (email.isEmpty) return null;

                  if (email.length > 255 || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                    return 'Invalid email format.';
                  }

                  return null;
                },
              ),
              _field(
                label: 'Business Phone',
                hint: 'Enter business phone number',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                validator: (v) => _requiredValidator(v, 'Phone number'),
              ),

              const SizedBox(height: 12),
              _sectionTitle('Business Location'),
              _field(
                label: 'Full Address',
                hint: 'Street name, building number, etc.',
                controller: _addressController,
                maxLines: 3,
                validator: (v) => _requiredValidator(v, 'Business address'),
              ),
              _field(
                label: "Village",
                hint: 'Enter village name',
                controller: _villageController,
                validator: (v) => _requiredValidator(v, "Village"),
              ),
              _field(
                label: "District",
                hint: 'Enter district name',
                controller: _districtController,
                validator: (v) => _requiredValidator(v, "District"),
              ),

              const SizedBox(height: 12),
              _sectionTitle('Business Established'),
              _dateField(),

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

  Widget _field({
    required String label,
    required String hint,
    required TextEditingController controller,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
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
            style: TextStyle(color: AppStyle.textPrimary, fontSize: 14),
            decoration: _inputDecoration(hint),
          ),
        ],
      ),
    );
  }

  Widget _dateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Established Date',
          style: TextStyle(
            color: AppStyle.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _selectEstablishedDate,
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: _inputDecoration('Select business establishment date'),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _establishedDate == null
                        ? 'Select business establishment date'
                        : DateFormat('dd MMMM yyyy', 'en_US').format(_establishedDate!),
                    style: TextStyle(
                      color: _establishedDate == null
                          ? AppStyle.textSecondary
                          : AppStyle.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                ),
                Icon(
                  Icons.calendar_month_outlined,
                  color: AppStyle.textSecondary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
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
                    "Continue",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, size: 18),
                ],
              ),
      ),
    );
  }
}
