import 'package:flutter/material.dart';

import 'package:suplain_application/core/theme/app_style.dart';

import 'profile_action_button.dart';

class ProfileEditForm extends StatefulWidget {
  final String initialName;
  final String initialEmail;
  final String? initialPhone;
  final String? initialAddress;
  final String? initialVillage;
  final String? initialDistrict;
  final VoidCallback onCancel;
  final Future<void> Function(Map<String, dynamic>) onSave;
  final bool isLoading;

  const ProfileEditForm({
    super.key,
    required this.initialName,
    required this.initialEmail,
    this.initialPhone,
    this.initialAddress,
    this.initialVillage,
    this.initialDistrict,
    required this.onCancel,
    required this.onSave,
    this.isLoading = false,
  });

  @override
  State<ProfileEditForm> createState() => _ProfileEditFormState();
}

class _ProfileEditFormState extends State<ProfileEditForm> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  late final TextEditingController _village;
  late final TextEditingController _district;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    _name = TextEditingController(text: widget.initialName);
    _email = TextEditingController(text: widget.initialEmail);
    _phone = TextEditingController(text: widget.initialPhone ?? '');
    _address = TextEditingController(text: widget.initialAddress ?? '');
    _village = TextEditingController(text: widget.initialVillage ?? '');
    _district = TextEditingController(text: widget.initialDistrict ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    _village.dispose();
    _district.dispose();

    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    String? value(TextEditingController controller) {
      final text = controller.text.trim();
      return text.isEmpty ? null : text;
    }

    await widget.onSave({
      'name': _name.text.trim(),
      'email': _email.text.trim(),
      'phone': _phone.text.trim(),
      'address': value(_address),
      'village': value(_village),
      'district': value(_district),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Edit personal profile', style: AppStyle.headingMd),
          const SizedBox(height: 6),
          Text(
            'Keep your account details and contact information up to date.',
            style: AppStyle.bodySm.copyWith(color: AppStyle.textSecondary),
          ),
          const SizedBox(height: 28),

          _section('Personal information'),

          _field('Full name', _name, required: true),

          _field(
            'Email address',
            _email,
            keyboardType: TextInputType.emailAddress,
            required: true,
          ),

          _field(
            'Phone number',
            _phone,
            keyboardType: TextInputType.phone,
            required: true,
          ),

          const SizedBox(height: 18),

          _section('Personal address'),

          _field('Street address', _address, maxLines: 2),

          _field('Village', _village),

          _field('District', _district),

          _fixedField('City', 'Depok'),

          _fixedField('Province', 'Jawa Barat'),

          const SizedBox(height: 28),

          Row(
            children: [
              Expanded(
                child: ProfileActionButton(
                  label: 'Cancel',
                  onPressed: widget.isLoading ? null : widget.onCancel,
                  isPrimary: false,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ProfileActionButton(
                  label: 'Save changes',
                  onPressed: widget.isLoading ? null : _submit,
                  isLoading: widget.isLoading,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 8),
      child: Text(title, style: AppStyle.titleLg),
    );
  }

  Widget _fixedField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppStyle.bodySmEmphasis),
          const SizedBox(height: 7),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppStyle.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppStyle.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: AppStyle.bodyMd.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                  ),
                ),
                const Icon(
                  Icons.lock_outline,
                  size: 18,
                  color: AppStyle.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    int maxLines = 1,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppStyle.bodySmEmphasis),
          const SizedBox(height: 7),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            validator: (value) {
              final text = value?.trim() ?? '';

              if (required && text.isEmpty) {
                return '$label is required.';
              }

              if (text.isEmpty) return null;

              if (label == 'Full name' && text.length > 150) {
                return 'Name cannot exceed 150 characters.';
              }

              if (label == 'Email address') {
                if (text.length > 255) {
                  return 'Email cannot exceed 255 characters.';
                }

                if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) {
                  return 'Enter a valid email address.';
                }
              }

              if (label == 'Phone number' &&
                  !RegExp(r'^[0-9]{10,15}$').hasMatch(text)) {
                return 'Enter a valid phone number (10–15 digits).';
              }

              final limits = <String, int>{
                'Street address': 1000,
                'Village': 100,
                'District': 100,
              };

              final limit = limits[label];

              if (limit != null && text.length > limit) {
                return '$label cannot exceed $limit characters.';
              }

              return null;
            },
            style: AppStyle.bodyMd,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppStyle.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppStyle.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppStyle.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppStyle.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
