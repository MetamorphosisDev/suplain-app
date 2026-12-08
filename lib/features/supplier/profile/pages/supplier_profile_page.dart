import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer/shimmer.dart';
import 'package:toggle_switch/toggle_switch.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/inputs/app_text_field.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart'
    show AppButtonBuilder;
import 'package:suplain_application/core/widgets/inputs/section_widgets.dart';
import 'package:suplain_application/core/widgets/navigation/app_bar.dart';
import 'package:suplain_application/core/widgets/feedback/toast_notification.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

import 'package:suplain_application/api/services/profile_service.dart';
import 'package:suplain_application/api/services/auth_service.dart';
import 'package:suplain_application/api/services/business_service.dart';
import 'package:suplain_application/core/routing/app_routes.dart';
import 'package:suplain_application/api/client/api_client.dart';

import '../../../../shared/profile/components/profile_header.dart';
import '../../../../shared/profile/components/profile_section.dart';
import '../../../../shared/profile/components/profile_info_tile.dart';
import '../../../../shared/profile/components/profile_loading.dart';
import '../../../../shared/profile/components/profile_error.dart';
import '../../../../shared/profile/components/profile_edit_form.dart';
import '../../../../shared/profile/components/profile_delete_dialog.dart';

class SupplierProfilePage extends StatefulWidget {
  const SupplierProfilePage({super.key});

  @override
  State<SupplierProfilePage> createState() => _SupplierProfilePageState();
}

class _SupplierProfilePageState extends State<SupplierProfilePage> {
  bool isLoading = true;
  bool isLoadingBusiness = false;

  bool isEditing = false;
  bool isSaving = false;
  bool isDeleting = false;

  bool isEditingBusiness = false;
  bool isSavingBusiness = false;

  int selectedProfileTab = 0;

  String? errorMessage;
  String? businessName;

  Map<String, dynamic>? profile;
  Map<String, dynamic>? businessProfile;

  File? _businessLogoFile;

  final ImagePicker _picker = ImagePicker();

  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _businessDescriptionController =
      TextEditingController();
  final TextEditingController _businessPhoneController =
      TextEditingController();
  final TextEditingController _businessEmailController =
      TextEditingController();
  final TextEditingController _businessAddressController =
      TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _bankAccountController = TextEditingController();
  final TextEditingController _bankAccountNameController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    _loadProfile();
    _loadBusinessProfile();
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _businessDescriptionController.dispose();
    _businessPhoneController.dispose();
    _businessEmailController.dispose();
    _businessAddressController.dispose();
    _bankNameController.dispose();
    _bankAccountController.dispose();
    _bankAccountNameController.dispose();

    super.dispose();
  }

  // ============================================================
  // LOAD PROFILE
  // ============================================================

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
          errorMessage = response['message'] ?? 'Gagal memuat profil';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = friendlyErrorMessage(e);
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _loadBusinessProfile() async {
    setState(() => isLoadingBusiness = true);

    try {
      final response = await ApiBusiness.getMyBusinessProfile();

      if (!mounted) return;

      if (response is Map &&
          response['success'] == true &&
          response['data'] is Map) {
        final data = Map<String, dynamic>.from(response['data']);

        setState(() {
          businessProfile = data;
          businessName = data['business_name']?.toString();
        });

        _initializeBusinessControllers(data);
      } else {
        setState(() {
          businessProfile = null;
          businessName = null;
        });
      }
    } catch (e) {
      debugPrint('Gagal memuat Business Profile: $e');
    } finally {
      if (mounted) {
        setState(() => isLoadingBusiness = false);
      }
    }
  }

  void _initializeBusinessControllers(Map<String, dynamic> data) {
    _businessNameController.text = data['business_name']?.toString() ?? '';

    _businessDescriptionController.text =
        data['business_description']?.toString() ?? '';

    _businessPhoneController.text = data['business_phone']?.toString() ?? '';

    _businessEmailController.text = data['business_email']?.toString() ?? '';

    _businessAddressController.text =
        data['business_address']?.toString() ?? '';

    _bankNameController.text = data['bank_name']?.toString() ?? '';

    _bankAccountController.text = data['bank_account_number']?.toString() ?? '';

    _bankAccountNameController.text =
        data['bank_account_holder']?.toString() ?? '';
  }

  // ============================================================
  // UPDATE PERSONAL PROFILE
  // ============================================================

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
          message: 'Profil berhasil diperbarui',
          icon: Icons.check_circle,
          color: AppStyle.success,
        );
      } else {
        _handleValidationError(
          response['message'] ?? 'Gagal memperbarui profil',
        );
      }
    } catch (e) {
      if (!mounted) return;

      final errorMsg = friendlyErrorMessage(e);

      if (errorMsg.contains('400') || errorMsg.contains('Validation failed')) {
        _handleValidationError(errorMsg);
      } else if (errorMsg.contains('401') ||
          errorMsg.contains('Unauthorized')) {
        _handleUnauthorized();
      } else {
        CustomToast.show(
          context,
          message: 'Gagal memperbarui profil: $errorMsg',
          icon: Icons.error,
          color: AppStyle.error,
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
      color: AppStyle.accent,
    );
  }

  void _handleUnauthorized() {
    CustomToast.show(
      context,
      message: 'Sesi telah berakhir. Silakan masuk kembali.',
      icon: Icons.warning,
      color: AppStyle.accent,
    );

    AuthService.logout();

    if (mounted) {
      context.go(AppRoutes.welcome);
    }
  }

  // ============================================================
  // DELETE ACCOUNT
  // ============================================================

  Future<void> _deleteProfile() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ProfileDeleteDialog(
        userName: profile?['name'] ?? 'Tidak diketahui',
        userEmail: profile?['email'] ?? 'Tidak diketahui',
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
          message: 'Akun berhasil dihapus',
          icon: Icons.check_circle,
          color: AppStyle.success,
        );

        context.go(AppRoutes.welcome);
      } else {
        CustomToast.show(
          context,
          message: response['message'] ?? 'Gagal menghapus akun',
          icon: Icons.error,
          color: AppStyle.error,
        );
      }
    } catch (e) {
      if (!mounted) return;

      final errorMsg = friendlyErrorMessage(e);

      if (errorMsg.contains('401') || errorMsg.contains('Unauthorized')) {
        _handleUnauthorized();
      } else if (errorMsg.contains('orders') ||
          errorMsg.contains('products') ||
          errorMsg.contains('RESTRICT')) {
        CustomToast.show(
          context,
          message: 'Tidak dapat menghapus akun: masih memiliki pesanan atau produk aktif',
          icon: Icons.warning,
          color: AppStyle.accent,
        );
      } else {
        CustomToast.show(
          context,
          message: 'Gagal menghapus akun: $errorMsg',
          icon: Icons.error,
          color: AppStyle.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => isDeleting = false);
      }
    }
  }

  // ============================================================
  // BUSINESS LOGO
  // ============================================================

  Future<void> _pickBusinessLogo() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );

    if (image == null) return;

    final file = File(image.path);
    final length = await file.length();

    if (length > 5 * 1024 * 1024) {
      if (!mounted) return;

      CustomToast.show(
        context,
        message: 'Ukuran file maksimal 5MB',
        icon: Icons.warning,
        color: AppStyle.accent,
      );

      return;
    }

    if (!mounted) return;

    setState(() => _businessLogoFile = file);
  }

  Future<void> _removeBusinessLogo() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Logo Bisnis'),
        content: const Text('Hapus gambar logo yang sedang dipilih?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppStyle.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _businessLogoFile = null);

    CustomToast.show(
      context,
      message: 'Pilihan gambar dibatalkan',
      icon: Icons.check_circle,
      color: AppStyle.success,
    );
  }

  // ============================================================
  // UPDATE BUSINESS PROFILE
  // ============================================================

  Future<void> _saveBusinessProfile() async {
    final businessId = businessProfile?['id']?.toString();

    if (businessId == null || businessId.isEmpty) {
      CustomToast.show(
        context,
        message: 'ID profil bisnis tidak ditemukan. Muat ulang halaman.',
        icon: Icons.warning,
        color: AppStyle.accent,
      );
      return;
    }

    if (_businessNameController.text.trim().isEmpty) {
      CustomToast.show(
        context,
        message: 'Nama bisnis wajib diisi',
        icon: Icons.warning,
        color: AppStyle.accent,
      );
      return;
    }

    if (_businessAddressController.text.trim().isEmpty) {
      CustomToast.show(
        context,
        message: 'Alamat bisnis wajib diisi',
        icon: Icons.warning,
        color: AppStyle.accent,
      );
      return;
    }

    final data = <String, dynamic>{
      'business_name': _businessNameController.text.trim(),
      'business_address': _businessAddressController.text.trim(),
    };

    final description = _businessDescriptionController.text.trim();
    if (description.isNotEmpty) {
      data['business_description'] = description;
    }

    final businessPhone = _businessPhoneController.text.trim();
    if (businessPhone.isNotEmpty) {
      data['business_phone'] = businessPhone;
    }

    final businessEmail = _businessEmailController.text.trim();
    if (businessEmail.isNotEmpty) {
      data['business_email'] = businessEmail;
    }

    final bankName = _bankNameController.text.trim();
    if (bankName.isNotEmpty) {
      data['bank_name'] = bankName;
    }

    final bankAccount = _bankAccountController.text.trim();
    if (bankAccount.isNotEmpty) {
      data['bank_account_number'] = bankAccount;
    }

    final bankAccountName = _bankAccountNameController.text.trim();
    if (bankAccountName.isNotEmpty) {
      data['bank_account_holder'] = bankAccountName;
    }

    if (_businessLogoFile != null) {
      data['business_logo'] = await MultipartFile.fromFile(
        _businessLogoFile!.path,
        filename: _businessLogoFile!.path.split(Platform.pathSeparator).last,
      );
    }

    setState(() => isSavingBusiness = true);

    try {
      debugPrint('Business ID: $businessId');
      debugPrint('Business update fields: ${data.keys.toList()}');

      final response = await ApiBusiness.updateBusinessProfile(
        businessId,
        data,
      );

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        await APIClient.clearCache();
        await _loadBusinessProfile();

        if (!mounted) return;

        setState(() {
          isEditingBusiness = false;
          _businessLogoFile = null;
        });

        CustomToast.show(
          context,
          message: 'Profil bisnis berhasil diperbarui',
          icon: Icons.check_circle,
          color: AppStyle.success,
        );
      } else {
        CustomToast.show(
          context,
          message: response is Map
              ? response['message']?.toString() ??
                    'Gagal memperbarui profil bisnis'
              : 'Respons server tidak valid',
          icon: Icons.error,
          color: AppStyle.error,
        );
      }
    } catch (e) {
      if (!mounted) return;

      final errorMsg = friendlyErrorMessage(e);

      debugPrint('Update business profile error: $errorMsg');

      if (errorMsg.contains('401') || errorMsg.contains('Unauthorized')) {
        _handleUnauthorized();
      } else {
        CustomToast.show(
          context,
          message: 'Gagal memperbarui profil bisnis: $errorMsg',
          icon: Icons.error,
          color: AppStyle.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSavingBusiness = false);
      }
    }
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> _onRefresh() async {
    await _loadProfile();
    await _loadBusinessProfile();
  }

  // ============================================================
  // BUILD
  // ============================================================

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

  // ============================================================
  // PROFILE TOGGLE
  // ============================================================

  Widget _buildProfileToggle() {
    return ToggleSwitch(
      minWidth: double.infinity,
      minHeight: 46,
      initialLabelIndex: selectedProfileTab,
      totalSwitches: 2,
      labels: const ['Profil Pribadi', 'Profil Bisnis'],
      cornerRadius: 12,
      activeBgColors: [
        [AppStyle.primary],
        [AppStyle.primary],
      ],
      activeFgColor: Colors.white,
      inactiveBgColor: AppStyle.mint,
      inactiveFgColor: AppStyle.textSecondary,
      fontSize: 13,
      onToggle: (index) {
        if (index == null || !mounted) return;

        setState(() {
          selectedProfileTab = index;
        });
      },
    );
  }

  // ============================================================
  // PROFILE VIEW
  // ============================================================

  Widget _buildProfileView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileHeader(
            name: profile?['name'] ?? 'Tidak diketahui',
            email: profile?['email'] ?? 'Tidak diketahui',
            role: profile?['role'] ?? 'supplier',
            businessName: businessName,
          ),

          const SizedBox(height: 24),

          _buildProfileToggle(),

          const SizedBox(height: 24),

          if (selectedProfileTab == 0)
            _buildPersonalProfile()
          else
            _buildBusinessProfile(),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ============================================================
  // PERSONAL PROFILE TAB
  // ============================================================

  Widget _buildPersonalProfile() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfileSection(
          title: 'Informasi Pribadi',
          children: [
            ProfileInfoTile(
              icon: Icons.person_outline,
              label: 'Nama Lengkap',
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
              label: 'Nomor Telepon',
              value: profile?['phone'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.cake_outlined,
              label: 'Tanggal Lahir',
              value: profile?['birth_date'] != null
                  ? _formatDate(profile!['birth_date'].toString())
                  : null,
            ),
          ],
        ),

        const SizedBox(height: 20),

        ProfileSection(
          title: 'Informasi Alamat',
          children: [
            ProfileInfoTile(
              icon: Icons.home_outlined,
              label: 'Alamat',
              value: profile?['address'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.location_city_outlined,
              label: 'Kelurahan/Kecamatan',
              value: profile?['village'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.map_outlined,
              label: 'Kecamatan',
              value: profile?['district'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.location_on_outlined,
              label: 'Kota',
              value: profile?['city'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.landscape_outlined,
              label: 'Provinsi',
              value: profile?['province'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.markunread_mailbox_outlined,
              label: 'Kode Pos',
              value: profile?['postal_code'],
            ),
          ],
        ),

        const SizedBox(height: 20),

        _buildEditButton(
          label: 'Edit Profil Pribadi',
          onPressed: () {
            setState(() => isEditing = true);
          },
        ),

        const SizedBox(height: 28),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: isDeleting ? null : _deleteProfile,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Hapus Akun'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppStyle.error,
              side: const BorderSide(color: AppStyle.error),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // BUSINESS PROFILE TAB
  // ============================================================

  Widget _buildBusinessProfile() {
    if (isLoadingBusiness) {
      return Shimmer.fromColors(
        baseColor: AppStyle.mint,
        highlightColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  color: AppStyle.mint,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 20),
              for (int i = 0; i < 2; i++) ...[
                if (i > 0) const SizedBox(height: 20),
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppStyle.border.withAlpha(120)),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (businessProfile == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppStyle.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppStyle.border),
        ),
        child: Column(
          children: [
            Icon(
              Icons.storefront_outlined,
              size: 48,
              color: AppStyle.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              'Profil bisnis belum tersedia',
              style: AppStyle.body.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              'Silakan periksa kembali proses onboarding bisnis Anda.',
              textAlign: TextAlign.center,
              style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _loadBusinessProfile,
              icon: const Icon(Icons.refresh),
              label: const Text('Muat Ulang'),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBusinessLogoPreview(),

        const SizedBox(height: 20),

        ProfileSection(
          title: 'Informasi Bisnis',
          children: [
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
          ],
        ),

        const SizedBox(height: 20),

        ProfileSection(
          title: 'Informasi Rekening Bank',
          children: [
            ProfileInfoTile(
              icon: Icons.account_balance_outlined,
              label: 'Nama Bank',
              value: businessProfile?['bank_name'],
              emptyText: '-',
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.credit_card_outlined,
              label: 'Nomor Rekening',
              value: businessProfile?['bank_account_number'],
              emptyText: '-',
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.person_outline,
              label: 'Nama Pemilik Rekening',
              value: businessProfile?['bank_account_holder'],
              emptyText: '-',
            ),
          ],
        ),

        const SizedBox(height: 20),

        _buildEditButton(
          label: 'Edit Profil Bisnis',
          onPressed: () {
            _initializeBusinessControllers(businessProfile!);

            setState(() {
              isEditingBusiness = true;
            });
          },
        ),
      ],
    );
  }

  // ============================================================
  // BUSINESS LOGO PREVIEW
  // ============================================================

  Widget _buildBusinessLogoPreview() {
    final logoUrl = businessProfile?['business_logo_url'];

    return Center(
      child: Column(
        children: [
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              color: AppStyle.mint.withAlpha(30),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppStyle.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: isPresent(logoUrl)
                  ? Image.network(
                      logoUrl.toString(),
                      width: 104,
                      height: 104,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.storefront_outlined,
                        size: 42,
                        color: AppStyle.textSecondary,
                      ),
                    )
                  : Icon(
                      Icons.storefront_outlined,
                      size: 42,
                      color: AppStyle.textSecondary,
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            businessProfile?['business_name']?.toString() ?? 'Logo Bisnis',
            style: AppStyle.body.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            'Logo usaha',
            style: AppStyle.body.copyWith(
              color: AppStyle.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // EDIT BUTTON
  // ============================================================

  Widget _buildEditButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.edit_outlined, size: 20),
        label: Text(
          label,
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
    );
  }

  // ============================================================
  // PERSONAL PROFILE EDIT FORM
  // ============================================================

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

  // ============================================================
  // BUSINESS PROFILE EDIT FORM
  // ============================================================

  Widget _buildBusinessEditForm() {
    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: const Appbar(showBack: true, title: 'Profil Bisnis'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                              ? Image.file(
                                  _businessLogoFile!,
                                  fit: BoxFit.cover,
                                  width: 100,
                                  height: 100,
                                )
                              : isPresent(businessProfile?['business_logo_url'])
                              ? Image.network(
                                  businessProfile!['business_logo_url']
                                      .toString(),
                                  fit: BoxFit.cover,
                                  width: 100,
                                  height: 100,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.storefront_outlined,
                                    size: 40,
                                    color: AppStyle.textTertiary,
                                  ),
                                )
                              : const Icon(
                                  Icons.storefront_outlined,
                                  size: 40,
                                  color: AppStyle.textTertiary,
                                ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: isSavingBusiness ? null : _pickBusinessLogo,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppStyle.primary,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_businessLogoFile != null) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: isSavingBusiness ? null : _removeBusinessLogo,
                      icon: const Icon(Icons.delete_outline, size: 16),
                      label: const Text('Batalkan Pilihan Logo'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppStyle.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            AppSectionHeader(title: 'Informasi Bisnis'),

            const SizedBox(height: 16),

            AppTextField(
              controller: _businessNameController,
              label: 'Nama Bisnis *',
              hintText: 'Masukkan nama bisnis',
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _businessDescriptionController,
              label: 'Deskripsi Bisnis',
              hintText: 'Deskripsikan bisnis Anda',
              maxLines: 3,
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _businessPhoneController,
              label: 'Telepon Bisnis',
              hintText: '08xxxxxxxxxx',
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _businessEmailController,
              label: 'Email Bisnis',
              hintText: 'bisnis@email.com (opsional)',
              keyboardType: TextInputType.emailAddress,
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _businessAddressController,
              label: 'Alamat Bisnis',
              hintText: 'Alamat lengkap bisnis',
              maxLines: 2,
            ),

            const SizedBox(height: 24),

            AppSectionHeader(title: 'Informasi Rekening Bank'),

            const SizedBox(height: 16),

            AppTextField(
              controller: _bankNameController,
              label: 'Nama Bank',
              hintText: 'Misalnya: BCA, BRI, Mandiri',
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _bankAccountController,
              label: 'Nomor Rekening',
              hintText: 'Nomor rekening',
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _bankAccountNameController,
              label: 'Nama Pemilik Rekening',
              hintText: 'Nama pemilik rekening',
            ),

            const SizedBox(height: 32),

            Row(
              children: [
                Expanded(
                  child: AppButtonBuilder(
                    button: AppButtonBuilder.outline(
                      label: 'Batal',
                      onPressed: isSavingBusiness
                          ? null
                          : () {
                              setState(() {
                                isEditingBusiness = false;
                                _businessLogoFile = null;
                              });
                            },
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: AppButtonBuilder(
                    button: AppButtonBuilder.primary(
                      label: isSavingBusiness ? 'Menyimpan…' : 'Simpan',
                      isLoading: isSavingBusiness,
                      onPressed: isSavingBusiness ? null : _saveBusinessProfile,
                    ),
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

  // ============================================================
  // DATE FORMAT
  // ============================================================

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
}
