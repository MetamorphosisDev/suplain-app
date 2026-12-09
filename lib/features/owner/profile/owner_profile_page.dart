import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';
import 'package:suplain_application/core/widgets/feedback/toast_notification.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart';

import 'package:suplain_application/api/services/profile_service.dart';
import 'package:suplain_application/api/services/auth_service.dart';
import 'package:suplain_application/api/services/business_service.dart';
import 'package:suplain_application/core/routing/app_routes.dart';
import 'package:suplain_application/api/client/api_client.dart';

import 'package:suplain_application/shared/profile/profile_header.dart';
import 'package:suplain_application/shared/profile/profile_section.dart';
import 'package:suplain_application/shared/profile/profile_info_tile.dart';
import 'package:suplain_application/shared/profile/profile_action_button.dart';
import 'package:suplain_application/shared/profile/profile_loading.dart';
import 'package:suplain_application/shared/profile/profile_error.dart';
import 'package:suplain_application/shared/profile/profile_edit_form.dart';
import 'package:suplain_application/shared/profile/profile_delete_dialog.dart';

class OwnerProfilePage extends StatefulWidget {
  const OwnerProfilePage({super.key});

  @override
  State<OwnerProfilePage> createState() => _OwnerProfilePageState();
}

class _OwnerProfilePageState extends State<OwnerProfilePage> {
  bool isLoading = true;
  bool isEditing = false;
  bool isSaving = false;
  bool isDeleting = false;

  String? errorMessage;
  String? businessName;

  Map<String, dynamic>? profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadBusinessName();
  }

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
        errorMessage = friendlyErrorMessage(e);
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _loadBusinessName() async {
    try {
      final response = await ApiBusiness.getBusinessProfileInHome();

      if (!mounted) return;

      if (response is Map &&
          response['success'] == true &&
          response['data'] != null) {
        final data = response['data'];

        if (data is Map && data['business_name'] != null) {
          setState(() {
            businessName = data['business_name'] as String;
          });
        }
      }
    } catch (_) {
      // Business profile may not exist for all users.
    }
  }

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
          message: "Profile updated successfully",
          icon: Icons.check_circle,
          color: AppStyle.success,
        );
      } else {
        _handleValidationError(
          response['message'] ?? "Failed to update profile",
        );
      }
    } catch (e) {
      if (!mounted) return;

      final errorMsg = friendlyErrorMessage(e);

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
      message: 'Session has expired. Please sign in again.',
      icon: Icons.warning,
      color: AppStyle.accent,
    );

    AuthService.logout();

    if (mounted) {
      context.go(AppRoutes.welcome);
    }
  }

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
          message: "Account deleted successfully",
          icon: Icons.check_circle,
          color: AppStyle.success,
        );

        context.go(AppRoutes.welcome);
      } else {
        CustomToast.show(
          context,
          message: response['message'] ?? "Failed to delete account",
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
          message: 'Tidak dapat menghapus: ada pesanan atau produk aktif',
          icon: Icons.warning,
          color: AppStyle.accent,
        );
      } else {
        CustomToast.show(
          context,
          message: 'Failed to delete account: $errorMsg',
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

  Future<void> _onRefresh() async {
    await _loadProfile();
    await _loadBusinessName();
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

    return _buildProfileView();
  }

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
            child: AppButtonBuilder(
              button: AppButton(
                label: 'Edit Profile',
                icon: Icons.edit_outlined,
                onPressed: () => setState(() => isEditing = true),
                variant: AppButtonVariant.outline,
                size: AppButtonSize.md,
                width: double.infinity,
              ),
            ),
          ),

          const SizedBox(height: 24),

          ProfileSection(
            title: "Personal Information",
            children: [
              ProfileInfoTile(
                icon: Icons.person_outline,
                label: "Full Name",
                value: profile?['name'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.email_outlined,
                label: "Email",
                value: profile?['email'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.phone_outlined,
                label: 'Phone No.',
                value: profile?['phone'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.cake_outlined,
                label: 'Tgl. Lahir',
                value: profile?['birth_date'] != null
                    ? _formatDate(profile!['birth_date'])
                    : null,
              ),
            ],
          ),

          const SizedBox(height: 24),

          ProfileSection(
            title: "Address Information",
            children: [
              ProfileInfoTile(
                icon: Icons.home_outlined,
                label: "Address",
                value: profile?['address'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.location_city_outlined,
                label: "Village",
                value: profile?['village'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.map_outlined,
                label: "District",
                value: profile?['district'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.location_on_outlined,
                label: "City",
                value: profile?['city'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.landscape_outlined,
                label: "Province",
                value: profile?['province'],
              ),
              const ProfileSectionDivider(),
              ProfileInfoTile(
                icon: Icons.markunread_mailbox_outlined,
                label: "Postal Code",
                value: profile?['postal_code'],
              ),
            ],
          ),

          const SizedBox(height: 24),

          ProfileSection(
            title: 'Account Information',
            children: [
              ProfileInfoTile(
                icon: Icons.badge_outlined,
                label: 'Role',
                value: profile?['role'] != null
                    ? (profile!['role'] == 'owner' ? "Owner" : "Supplier")
                    : null,
                emptyText: "Unknown",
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
                label: 'Bergabung',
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
            label: "Out",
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

  Future<void> _logout() async {
    await AuthService.logout();

    if (!mounted) return;

    CustomToast.show(
      context,
      message: 'Successfully logged out',
      icon: Icons.check_circle,
      color: AppStyle.success,
    );

    context.go(AppRoutes.welcome);
  }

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
