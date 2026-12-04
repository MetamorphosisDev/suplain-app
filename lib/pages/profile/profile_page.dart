import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../styles/style.dart';
import '../../components/profile/profile_header.dart';
import '../../components/profile/profile_section.dart';
import '../../components/profile/profile_info_tile.dart';
import '../../components/profile/profile_action_button.dart';
import '../../components/profile/profile_loading.dart';
import '../../components/profile/profile_error.dart';
import '../../components/profile/profile_edit_form.dart';
import '../../components/profile/profile_delete_dialog.dart';
import '../../components/app_text_field.dart';
import '../../components/section_widgets.dart';
import '../../components/app_bar.dart';
import '../../components/toast_notification.dart';
import '../../api/services/profile_service.dart';
import '../../api/services/auth_service.dart';
import '../../api/services/business_service.dart';
import '../../routes/app_routes.dart';
import '../../api/client/api_client.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool isLoading = true;
  bool isEditing = false;
  bool isSaving = false;
  bool isDeleting = false;
  bool isEditingBusiness = false;
  bool isSavingBusiness = false;
  bool isLoadingBusiness = false;

  String? errorMessage;
  String? businessName;

  Map<String, dynamic>? profile;
  Map<String, dynamic>? businessProfile;
  File? _businessLogoFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadBusinessProfile();
  }

  // GET PROFILE
  Future<void> _loadProfile() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await APIClient.clearCache();
      final response = await ProfileApi.getProfile();

      if (!mounted) return;

      if (response['success'] == true && response['data'] != null) {
        setState(() {
          profile = Map<String, dynamic>.from(response['data']);
        });
      } else {
        setState(() {
          errorMessage = response['message'] ?? 'Failed to load profile';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // GET BUSINESS PROFILE
  Future<void> _loadBusinessProfile() async {
    try {
      final response = await ApiBusiness.getBusinessProfileInHome();

      if (!mounted) return;

      if (response is Map &&
          response['success'] == true &&
          response['data'] != null) {
        final data = response['data'];

        if (data is Map) {
          setState(() {
            businessProfile = Map<String, dynamic>.from(data);
            businessName = data['business_name']?.toString();
          });
        }
      }
    } catch (_) {
      // Business profile may not exist for all users.
    }
  }

  // PUT PROFILE
  Future<void> _saveProfile(Map<String, dynamic> data) async {
    setState(() => isSaving = true);

    try {
      final response = await ProfileApi.updateProfile(data);

      if (!mounted) return;

      if (response['success'] == true && response['data'] != null) {
        setState(() {
          profile = Map<String, dynamic>.from(response['data']);
          isEditing = false;
        });

        CustomToast.show(
          context,
          message: 'Profile updated successfully',
          icon: Icons.check_circle,
          color: Colors.green,
        );
      } else {
        _handleValidationError(
          response['message'] ?? 'Failed to update profile',
        );
      }
    } catch (e) {
      if (!mounted) return;

      final errorMsg = e.toString().replaceFirst('Exception: ', '');

      if (errorMsg.contains('400') || errorMsg.contains('Validasi gagal')) {
        _handleValidationError(errorMsg);
      } else if (errorMsg.contains('401') ||
          errorMsg.contains('Unauthorized')) {
        _handleUnauthorized();
      } else {
        CustomToast.show(
          context,
          message: 'Failed to update profile: $errorMsg',
          icon: Icons.error,
          color: Colors.red,
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  void _handleValidationError(String message) {
    CustomToast.show(
      context,
      message: message,
      icon: Icons.warning,
      color: Colors.orange,
    );
  }

  void _handleUnauthorized() {
    CustomToast.show(
      context,
      message: 'Session expired. Please log in again.',
      icon: Icons.warning,
      color: Colors.orange,
    );

    AuthService.logout();

    if (mounted) {
      context.go(AppRoutes.welcome);
    }
  }

  // DELETE PROFILE
  Future<void> _deleteProfile() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ProfileDeleteDialog(
        userName: profile?['name'] ?? 'Unknown',
        userEmail: profile?['email'] ?? 'Unknown',
        onConfirm: () => Navigator.of(context).pop(true),
        onCancel: () => Navigator.of(context).pop(false),
      ),
    );

    if (confirmed != true) return;

    setState(() => isDeleting = true);

    try {
      final response = await ProfileApi.deleteProfile();

      if (!mounted) return;

      if (response['success'] == true) {
        await AuthService.logout();

        if (!mounted) return;

        CustomToast.show(
          context,
          message: 'Account deleted successfully',
          icon: Icons.check_circle,
          color: Colors.green,
        );

        context.go(AppRoutes.welcome);
      } else {
        CustomToast.show(
          context,
          message: response['message'] ?? 'Failed to delete account',
          icon: Icons.error,
          color: Colors.red,
        );
      }
    } catch (e) {
      if (!mounted) return;

      final errorMsg = e.toString().replaceFirst('Exception: ', '');

      if (errorMsg.contains('401') || errorMsg.contains('Unauthorized')) {
        _handleUnauthorized();
      } else if (errorMsg.contains('orders') ||
          errorMsg.contains('products') ||
          errorMsg.contains('RESTRICT')) {
        CustomToast.show(
          context,
          message: 'Cannot delete account: you have active orders or products',
          icon: Icons.warning,
          color: Colors.orange,
        );
      } else {
        CustomToast.show(
          context,
          message: 'Failed to delete account: $errorMsg',
          icon: Icons.error,
          color: Colors.red,
        );
      }
    } finally {
      if (mounted) {
        setState(() => isDeleting = false);
      }
    }
  }

  // PICK BUSINESS LOGO
  Future<void> _pickBusinessLogo() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );

    if (image != null) {
      final file = File(image.path);
      final length = await file.length();
      if (length > 5 * 1024 * 1024) {
        if (!mounted) return;
        CustomToast.show(
          context,
          message: 'Ukuran file maksimal 5MB',
          icon: Icons.warning,
          color: Colors.orange,
        );
        return;
      }
      setState(() => _businessLogoFile = file);
    }
  }

  // REMOVE BUSINESS LOGO
  void _removeBusinessLogo() {
    setState(() => _businessLogoFile = null);
  }

  // SAVE BUSINESS PROFILE
  Future<void> _saveBusinessProfile(Map<String, dynamic> data) async {
    setState(() => isSavingBusiness = true);

    try {
      String? businessId;
      if (businessProfile?['id'] != null) {
        businessId = businessProfile!['id'].toString();
      }

      dynamic response;
      if (businessId != null && businessId.isNotEmpty) {
        response = await ApiBusiness.updateBusinessProfile(businessId, data);
      } else {
        response = await ApiBusiness.createBusinessProfile(data);
      }

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        await _loadBusinessProfile();

        if (!mounted) return;
        setState(() {
          isEditingBusiness = false;
          _businessLogoFile = null;
        });

        if (!mounted) return;
        CustomToast.show(
          context,
          message: 'Profil bisnis berhasil disimpan',
          icon: Icons.check_circle,
          color: Colors.green,
        );
      } else {
        if (!mounted) return;
        CustomToast.show(
          context,
          message: response['message'] ?? 'Gagal menyimpan profil bisnis',
          icon: Icons.error,
          color: Colors.red,
        );
      }
    } catch (e) {
      if (!mounted) return;
      CustomToast.show(
        context,
        message: 'Gagal menyimpan profil bisnis: ${e.toString()}',
        icon: Icons.error,
        color: Colors.red,
      );
    } finally {
      if (mounted) setState(() => isSavingBusiness = false);
    }
  }

  // REFRESH
  Future<void> _onRefresh() async {
    await _loadProfile();
    await _loadBusinessProfile();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: AppStyle.primary,
      child: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const ProfileLoading();
    }

    if (errorMessage != null) {
      return ProfileError(message: errorMessage!, onRetry: _loadProfile);
    }

    if (isEditing) {
      return _buildEditForm();
    }

    if (isEditingBusiness) {
      return _buildBusinessEditForm();
    }

    return _buildProfileView();
  }

  // PROFILE VIEW
  Widget _buildProfileView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileHeader(
            name: profile?['name'] ?? 'Unknown',
            email: profile?['email'] ?? 'Unknown',
            role: profile?['role'] ?? 'owner',
            businessName: businessName,
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => setState(() => isEditing = true),
              icon: const Icon(Icons.edit_outlined, size: 20),
              label: Text(
                'Edit Profile',
                style: AppStyle.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppStyle.primary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppStyle.primary,
                side: BorderSide(color: AppStyle.primary, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          ProfileSection(
            title: 'Personal Information',
            children: [
              ProfileInfoTile(
                icon: Icons.person_outline,
                label: 'Full Name',
                value: profile?['name'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.email_outlined,
                label: 'Email',
                value: profile?['email'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.phone_outlined,
                label: 'Phone Number',
                value: profile?['phone'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.cake_outlined,
                label: 'Birth Date',
                value: profile?['birth_date'] != null
                    ? _formatDate(profile!['birth_date'])
                    : null,
              ),
            ],
          ),

          const SizedBox(height: 24),

          ProfileSection(
            title: 'Address Information',
            children: [
              ProfileInfoTile(
                icon: Icons.home_outlined,
                label: 'Address',
                value: profile?['address'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.location_city_outlined,
                label: 'Village/Kelurahan',
                value: profile?['village'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.map_outlined,
                label: 'District/Kecamatan',
                value: profile?['district'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.location_on_outlined,
                label: 'City',
                value: profile?['city'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.landscape_outlined,
                label: 'Province',
                value: profile?['province'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.markunread_mailbox_outlined,
                label: 'Postal Code',
                value: profile?['postal_code'],
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Business Profile Section (for suppliers)
          if (profile?['role'] == 'supplier') ...[
            ProfileSection(
              title: 'Profil Bisnis',
              children: [
                if (businessProfile != null) ...[
                  ProfileInfoTile(
                    icon: Icons.storefront_outlined,
                    label: 'Nama Bisnis',
                    value: businessProfile?['business_name'],
                  ),
                  const ProfileSectionDivider(),
                  ProfileInfoTile(
                    icon: Icons.description_outlined,
                    label: 'Deskripsi',
                    value: businessProfile?['business_description'],
                  ),
                  const ProfileSectionDivider(),
                  ProfileInfoTile(
                    icon: Icons.phone_outlined,
                    label: 'Telepon Bisnis',
                    value: businessProfile?['business_phone'],
                  ),
                  const ProfileSectionDivider(),
                  ProfileInfoTile(
                    icon: Icons.email_outlined,
                    label: 'Email Bisnis',
                    value: businessProfile?['business_email'],
                  ),
                  const ProfileSectionDivider(),
                  ProfileInfoTile(
                    icon: Icons.location_on_outlined,
                    label: 'Alamat Bisnis',
                    value: businessProfile?['business_address'],
                  ),
                  const ProfileSectionDivider(),
                  ProfileInfoTile(
                    icon: Icons.account_balance_outlined,
                    label: 'Bank',
                    value: businessProfile?['bank_name'],
                    emptyText: '-',
                  ),
                  const ProfileSectionDivider(),
                  ProfileInfoTile(
                    icon: Icons.credit_card_outlined,
                    label: 'No. Rekening',
                    value: businessProfile?['bank_account_number'],
                    emptyText: '-',
                  ),
                  const ProfileSectionDivider(),
                  ProfileInfoTile(
                    icon: Icons.person_outlined,
                    label: 'Atas Nama',
                    value: businessProfile?['bank_account_name'],
                    emptyText: '-',
                  ),
                ] else ...[
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'Belum ada profil bisnis',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => setState(() => isEditingBusiness = true),
                icon: const Icon(Icons.edit_outlined, size: 20),
                label: Text(
                  businessProfile != null ? 'Edit Profil Bisnis' : 'Buat Profil Bisnis',
                  style: AppStyle.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppStyle.primary,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppStyle.primary,
                  side: BorderSide(color: AppStyle.primary, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],

          ProfileSection(
            title: 'Account Information',
            children: [
              ProfileInfoTile(
                icon: Icons.badge_outlined,
                label: 'Role',
                value: profile?['role'] != null
                    ? (profile!['role'] == 'owner' ? 'Owner' : 'Supplier')
                    : null,
                emptyText: 'Unknown',
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.toggle_on_outlined,
                label: 'Account Status',
                value: profile?['is_active'] == true ? 'Active' : 'Inactive',
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.calendar_today_outlined,
                label: 'Joined',
                value: _formatDateTime(profile?['created_at']),
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.update_outlined,
                label: 'Last Updated',
                value: _formatDateTime(profile?['updated_at']),
              ),
            ],
          ),

          const SizedBox(height: 32),

          ProfileActionButton(
            label: 'Logout',
            onPressed: _logout,
            isPrimary: false,
            icon: Icons.logout_rounded,
          ),

          const SizedBox(height: 12),

          ProfileDeleteButton(onPressed: _deleteProfile, isLoading: isDeleting),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // EDIT FORM
  Widget _buildEditForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      physics: const AlwaysScrollableScrollPhysics(),
      child: ProfileEditForm(
        initialName: profile?['name'] ?? '',
        initialEmail: profile?['email'] ?? '',
        initialPhone: profile?['phone'],
        initialBirthDate: profile?['birth_date'],
        initialAddress: profile?['address'],
        initialVillage: profile?['village'],
        initialDistrict: profile?['district'],
        initialCity: profile?['city'],
        initialProvince: profile?['province'],
        initialPostalCode: profile?['postal_code'],
        onCancel: () => setState(() => isEditing = false),
        onSave: _saveProfile,
        isLoading: isSaving,
      ),
    );
  }

  // BUSINESS EDIT FORM
  Widget _buildBusinessEditForm() {
    final nameController = TextEditingController(text: businessProfile?['business_name'] ?? '');
    final descController = TextEditingController(text: businessProfile?['business_description'] ?? '');
    final phoneController = TextEditingController(text: businessProfile?['business_phone'] ?? '');
    final emailController = TextEditingController(text: businessProfile?['business_email'] ?? '');
    final addressController = TextEditingController(text: businessProfile?['business_address'] ?? '');
    final bankNameController = TextEditingController(text: businessProfile?['bank_name'] ?? '');
    final bankAccountController = TextEditingController(text: businessProfile?['bank_account_number'] ?? '');
    final bankAccountNameController = TextEditingController(text: businessProfile?['bank_account_name'] ?? '');

    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: const Appbar(showBack: true, title: 'Profil Bisnis'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo Section
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: AppStyle.mint.withAlpha(30),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppStyle.border),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: _businessLogoFile != null
                              ? Image.file(_businessLogoFile!, fit: BoxFit.cover, width: 100, height: 100)
                              : (businessProfile?['business_logo_url']?.toString().isNotEmpty == true
                                  ? Image.network(
                                      businessProfile!['business_logo_url'],
                                      fit: BoxFit.cover,
                                      width: 100,
                                      height: 100,
                                      errorBuilder: (_, _, _) => const Icon(Icons.storefront_outlined, size: 40, color: Colors.grey),
                                    )
                                  : const Icon(Icons.storefront_outlined, size: 40, color: Colors.grey)),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickBusinessLogo,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppStyle.primary,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_businessLogoFile != null || businessProfile?['business_logo_url']?.toString().isNotEmpty == true) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _removeBusinessLogo,
                      icon: const Icon(Icons.delete_outline, size: 16),
                      label: const Text('Hapus Logo'),
                      style: TextButton.styleFrom(foregroundColor: AppStyle.error),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),
            AppSectionHeader(title: 'Informasi Bisnis'),
            const SizedBox(height: 16),

            AppTextField(
              controller: nameController,
              label: 'Nama Bisnis *',
              hintText: 'Masukkan nama bisnis',
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            AppTextField(
              controller: descController,
              label: 'Deskripsi Bisnis',
              hintText: 'Deskripsikan bisnis Anda',
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            AppTextField(
              controller: phoneController,
              label: 'Telepon Bisnis',
              hintText: '08xxxxxxxxxx',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),

            AppTextField(
              controller: emailController,
              label: 'Email Bisnis',
              hintText: 'bisnis@email.com',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),

            AppTextField(
              controller: addressController,
              label: 'Alamat Bisnis',
              hintText: 'Alamat lengkap bisnis',
              maxLines: 2,
            ),

            const SizedBox(height: 24),
            AppSectionHeader(title: 'Informasi Rekening'),
            const SizedBox(height: 16),

            AppTextField(
              controller: bankNameController,
              label: 'Nama Bank',
              hintText: 'Contoh: BCA, BRI, Mandiri',
            ),
            const SizedBox(height: 16),

            AppTextField(
              controller: bankAccountController,
              label: 'No. Rekening',
              hintText: 'Nomor rekening',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            AppTextField(
              controller: bankAccountNameController,
              label: 'Atas Nama',
              hintText: 'Nama pemilik rekening',
            ),

            const SizedBox(height: 32),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => isEditingBusiness = false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppStyle.textSecondary,
                      side: BorderSide(color: AppStyle.border),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Batal', style: AppStyle.body.copyWith(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isSavingBusiness
                        ? null
                        : () {
                            final data = {
                              'business_name': nameController.text.trim(),
                              'business_description': descController.text.trim(),
                              'business_phone': phoneController.text.trim(),
                              'business_email': emailController.text.trim(),
                              'business_address': addressController.text.trim(),
                              'bank_name': bankNameController.text.trim(),
                              'bank_account_number': bankAccountController.text.trim(),
                              'bank_account_name': bankAccountNameController.text.trim(),
                            };
                            _saveBusinessProfile(data);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppStyle.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: isSavingBusiness
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text('Simpan', style: AppStyle.body.copyWith(fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // LOGOUT
  Future<void> _logout() async {
    await AuthService.logout();

    if (!mounted) return;

    CustomToast.show(
      context,
      message: 'Logout successful.',
      icon: Icons.check_circle,
      color: Colors.green,
    );

    context.go(AppRoutes.welcome);
  }

  // DATE FORMAT
  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);

      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  String? _formatDateTime(dynamic value) {
    if (value == null) return null;

    try {
      final date = DateTime.parse(value.toString());

      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year} '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return value.toString();
    }
  }
}
