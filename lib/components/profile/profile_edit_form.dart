import 'package:flutter/material.dart';

import '../../styles/style.dart';
import 'profile_info_tile.dart';
import 'profile_action_button.dart';

class ProfileEditForm extends StatefulWidget {
  final String initialName;
  final String initialEmail;
  final String? initialPhone;
  final String? initialBirthDate;
  final String? initialAddress;
  final String? initialVillage;
  final String? initialDistrict;
  final String? initialCity;
  final String? initialProvince;
  final String? initialPostalCode;
  final VoidCallback onCancel;
  final Future<void> Function(Map<String, dynamic>) onSave;
  final bool isLoading;

  const ProfileEditForm({
    super.key,
    required this.initialName,
    required this.initialEmail,
    this.initialPhone,
    this.initialBirthDate,
    this.initialAddress,
    this.initialVillage,
    this.initialDistrict,
    this.initialCity,
    this.initialProvince,
    this.initialPostalCode,
    required this.onCancel,
    required this.onSave,
    this.isLoading = false,
  });

  @override
  State<ProfileEditForm> createState() => _ProfileEditFormState();
}

class _ProfileEditFormState extends State<ProfileEditForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _birthDateController;
  late final TextEditingController _addressController;
  late final TextEditingController _villageController;
  late final TextEditingController _districtController;
  late final TextEditingController _cityController;
  late final TextEditingController _provinceController;
  late final TextEditingController _postalCodeController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.initialEmail);
    _phoneController = TextEditingController(text: widget.initialPhone ?? '');
    _birthDateController = TextEditingController(text: widget.initialBirthDate ?? '');
    _addressController = TextEditingController(text: widget.initialAddress ?? '');
    _villageController = TextEditingController(text: widget.initialVillage ?? '');
    _districtController = TextEditingController(text: widget.initialDistrict ?? '');
    _cityController = TextEditingController(text: widget.initialCity ?? '');
    _provinceController = TextEditingController(text: widget.initialProvince ?? '');
    _postalCodeController = TextEditingController(text: widget.initialPostalCode ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _birthDateController.dispose();
    _addressController.dispose();
    _villageController.dispose();
    _districtController.dispose();
    _cityController.dispose();
    _provinceController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initialDate = widget.initialBirthDate != null
        ? DateTime.tryParse(widget.initialBirthDate!) ?? DateTime(now.year - 18)
        : DateTime(now.year - 18);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppStyle.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppStyle.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _birthDateController.text =
            '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length > 150) {
      return 'Name must be 150 characters or less';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone is required';
    }
    if (value.trim().length > 20) {
      return 'Phone must be 20 characters or less';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'birth_date': _birthDateController.text.trim().isEmpty ? null : _birthDateController.text.trim(),
      'address': _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      'village': _villageController.text.trim().isEmpty ? null : _villageController.text.trim(),
      'district': _districtController.text.trim().isEmpty ? null : _districtController.text.trim(),
      'city': _cityController.text.trim().isEmpty ? null : _cityController.text.trim(),
      'province': _provinceController.text.trim().isEmpty ? null : _provinceController.text.trim(),
      'postal_code': _postalCodeController.text.trim().isEmpty ? null : _postalCodeController.text.trim(),
    };

    await widget.onSave(data);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Personal Information'),
          ProfileInfoTileEditable(
            icon: Icons.person_outline,
            label: 'Full Name',
            controller: _nameController,
            validator: _validateName,
          ),
          ProfileInfoTileEditable(
            icon: Icons.email_outlined,
            label: 'Email',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            validator: _validateEmail,
          ),
          ProfileInfoTileEditable(
            icon: Icons.phone_outlined,
            label: 'Phone Number',
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            validator: _validatePhone,
          ),
          ProfileDateTileEditable(
            icon: Icons.cake_outlined,
            label: 'Birth Date',
            controller: _birthDateController,
            onTap: _pickBirthDate,
          ),

          _buildSectionHeader('Address Information'),
          ProfileInfoTileEditable(
            icon: Icons.home_outlined,
            label: 'Address',
            controller: _addressController,
          ),
          ProfileInfoTileEditable(
            icon: Icons.location_city_outlined,
            label: 'Village/Kelurahan',
            controller: _villageController,
          ),
          ProfileInfoTileEditable(
            icon: Icons.map_outlined,
            label: 'District/Kecamatan',
            controller: _districtController,
          ),
          ProfileInfoTileEditable(
            icon: Icons.location_on_outlined,
            label: 'City',
            controller: _cityController,
          ),
          ProfileInfoTileEditable(
            icon: Icons.landscape_outlined,
            label: 'Province',
            controller: _provinceController,
          ),
          ProfileInfoTileEditable(
            icon: Icons.markunread_mailbox_outlined,
            label: 'Postal Code',
            controller: _postalCodeController,
            keyboardType: TextInputType.number,
          ),

          const SizedBox(height: 24),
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
                  label: 'Save Changes',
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

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: Text(title, style: AppStyle.title),
    );
  }
}