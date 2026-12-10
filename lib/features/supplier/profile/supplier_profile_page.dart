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

import 'package:suplain_application/shared/profile/profile_header.dart';
import 'package:suplain_application/shared/profile/profile_section.dart';
import 'package:suplain_application/shared/profile/profile_info_tile.dart';
import 'package:suplain_application/shared/profile/profile_loading.dart';
import 'package:suplain_application/shared/profile/profile_error.dart';
import 'package:suplain_application/shared/profile/profile_edit_form.dart';
import 'package:suplain_application/shared/profile/profile_delete_dialog.dart';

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
  File? _businessCoverFile;
  bool _removeLogo = false;
  bool _removeCover = false;

  final Map<String, TextEditingController> _businessFields = {
    for (final field in [
      'business_category',
      'established_date',
      'alternative_phone',
      'socialmedia_url',
      'website_url',
      'village',
      'district',
      'postal_code',
      'operating_days',
      'opening_time',
      'closing_time',
    ])
      field: TextEditingController(),
  };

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
          errorMessage = response['message'] ?? "Failed to load profile";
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

  Widget _fixedLocationField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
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
      debugPrint('Failed to load Business Profile: $e');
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

    for (final entry in _businessFields.entries) {
      entry.value.text = data[entry.key]?.toString() ?? '';
    }
    _businessFields['established_date']!.text =
        data['established_date']?.toString().split('T').first ?? '';
    for (final key in ['opening_time', 'closing_time']) {
      final value = data[key]?.toString() ?? '';
      _businessFields[key]!.text = value.length >= 5
          ? value.substring(0, 5)
          : value;
    }

    _bankNameController.text = data['bank_name']?.toString() ?? '';

    _bankAccountController.text = data['bank_account_number']?.toString() ?? '';

    _bankAccountNameController.text =
        data['bank_account_holder']?.toString() ?? '';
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

      if (errorMsg.contains('400') ||
          errorMsg.toLowerCase().contains('validation')) {
        _handleValidationError(errorMsg);
      } else if (errorMsg.contains('401') ||
          errorMsg.contains('Unauthorized') ||
          errorMsg.toLowerCase().contains('session has expired')) {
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
        userName: profile?['name'] ?? "Unknown",
        userEmail: profile?['email'] ?? "Unknown",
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

      if (errorMsg.contains('401') ||
          errorMsg.contains('Unauthorized') ||
          errorMsg.toLowerCase().contains('session has expired')) {
        _handleUnauthorized();
      } else if (errorMsg.contains('orders') ||
          errorMsg.contains('products') ||
          errorMsg.contains('RESTRICT')) {
        CustomToast.show(
          context,
          message: 'Unable to delete the account while active orders or products exist.',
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
        message: 'Maximum file size is 5MB',
        icon: Icons.warning,
        color: AppStyle.accent,
      );

      return;
    }

    if (!mounted) return;

    setState(() {
      _businessLogoFile = file;
      _removeLogo = false;
    });
  }

  Future<void> _pickBusinessCover() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1800,
      maxHeight: 900,
      imageQuality: 82,
    );
    if (image == null) return;
    final file = File(image.path);
    if (await file.length() > 5 * 1024 * 1024) {
      if (!mounted) return;
      CustomToast.show(
        context,
        message: 'Image size must be 5MB or less',
        icon: Icons.warning,
        color: AppStyle.accent,
      );
      return;
    }
    if (!mounted) return;
    setState(() {
      _businessCoverFile = file;
      _removeCover = false;
    });
  }

  Future<void> _removeBusinessLogo() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Business Logo"),
        content: const Text("Delete the selected logo image?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppStyle.error),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _businessLogoFile = null;
      _removeLogo = true;
    });

    CustomToast.show(
      context,
      message: "Business logo will be removed after saving",
      icon: Icons.check_circle,
      color: AppStyle.success,
    );
  }

  String? _validateBusinessProfileInput() {
    final name = _businessNameController.text.trim();
    final description = _businessDescriptionController.text.trim();
    final phone = _businessPhoneController.text.trim();
    final email = _businessEmailController.text.trim();
    final address = _businessAddressController.text.trim();

    if (name.isEmpty) return 'Business name is required.';
    if (name.length > 150) return 'Business name cannot exceed 150 characters.';
    if (description.length > 2000)
      return 'Business description cannot exceed 2,000 characters.';
    if (phone.length > 20)
      return 'Business phone number cannot exceed 20 characters.';
    if (email.isNotEmpty &&
        (email.length > 255 ||
            !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email))) {
      return 'Enter a valid business email address (maximum 255 characters).';
    }
    if (address.isEmpty) return 'Business address is required.';
    if (address.length > 1000)
      return 'Business address cannot exceed 1,000 characters.';

    final limits = <String, int>{
      'business_category': 100,
      'alternative_phone': 20,
      'socialmedia_url': 255,
      'website_url': 255,
      'village': 100,
      'district': 100,
      'city': 100,
      'province': 100,
      'postal_code': 10,
      'operating_days': 100,
    };
    for (final entry in limits.entries) {
      if (_businessFields[entry.key]!.text.trim().length > entry.value) {
        final label = entry.key.replaceAll('_', ' ');
        return '${label[0].toUpperCase()}${label.substring(1)} cannot exceed ${entry.value} characters.';
      }
    }

    for (final key in ['socialmedia_url', 'website_url']) {
      final value = _businessFields[key]!.text.trim();
      if (value.isNotEmpty) {
        final uri = Uri.tryParse(value);
        if (uri == null ||
            !uri.hasAuthority ||
            !['http', 'https'].contains(uri.scheme)) {
          return 'Enter a valid ${key == 'website_url' ? 'website' : 'social media'} URL.';
        }
      }
    }

    final establishedDate = _businessFields['established_date']!.text.trim();
    if (establishedDate.isNotEmpty &&
        !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(establishedDate)) {
      return 'Use YYYY-MM-DD for the establishment date.';
    }
    if (establishedDate.isNotEmpty &&
        DateTime.tryParse(establishedDate) == null) {
      return 'Enter a valid establishment date.';
    }

    final timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');
    for (final key in ['opening_time', 'closing_time']) {
      final value = _businessFields[key]!.text.trim();
      if (value.isNotEmpty && !timePattern.hasMatch(value)) {
        return 'Use 24-hour time in HH:mm format for ${key == 'opening_time' ? 'opening time' : 'closing time'}.';
      }
    }

    final bankFields = <String, int>{
      'Bank name': 50,
      'Account number': 50,
      'Account holder': 150,
    };
    final bankValues = [
      _bankNameController.text.trim(),
      _bankAccountController.text.trim(),
      _bankAccountNameController.text.trim(),
    ];
    var index = 0;
    for (final entry in bankFields.entries) {
      if (bankValues[index].length > entry.value) {
        return '${entry.key} cannot exceed ${entry.value} characters.';
      }
      index++;
    }

    return null;
  }

  Future<void> _saveBusinessProfile() async {
    final businessId = businessProfile?['id']?.toString();
    if (businessId == null || businessId.isEmpty) return;

    final validationMessage = _validateBusinessProfileInput();
    if (validationMessage != null) {
      CustomToast.show(
        context,
        message: validationMessage,
        icon: Icons.warning,
        color: AppStyle.accent,
      );
      return;
    }

    String? value(String key) {
      final text = _businessFields[key]!.text.trim();
      return text.isEmpty ? null : text;
    }

    final data = <String, dynamic>{
      'business_name': _businessNameController.text.trim(),
      'business_description': _businessDescriptionController.text.trim().isEmpty
          ? null
          : _businessDescriptionController.text.trim(),
      'business_category': value('business_category'),
      'established_date': value('established_date'),
      'business_phone': _businessPhoneController.text.trim().isEmpty
          ? null
          : _businessPhoneController.text.trim(),
      'business_email': _businessEmailController.text.trim().isEmpty
          ? null
          : _businessEmailController.text.trim(),
      'alternative_phone': value('alternative_phone'),
      'socialmedia_url': value('socialmedia_url'),
      'website_url': value('website_url'),
      'business_address': _businessAddressController.text.trim(),
      'village': value('village'),
      'district': value('district'),
      'city': value('city') ?? 'Depok',
      'province': value('province') ?? 'Jawa Barat',
      'postal_code': value('postal_code'),
      'operating_days': value('operating_days'),
      'opening_time': value('opening_time'),
      'closing_time': value('closing_time'),
      'bank_name': _bankNameController.text.trim().isEmpty
          ? null
          : _bankNameController.text.trim(),
      'bank_account_number': _bankAccountController.text.trim().isEmpty
          ? null
          : _bankAccountController.text.trim(),
      'bank_account_holder': _bankAccountNameController.text.trim().isEmpty
          ? null
          : _bankAccountNameController.text.trim(),
    };

    if (_businessLogoFile != null) {
      data['business_logo'] = await MultipartFile.fromFile(
        _businessLogoFile!.path,
        filename: _businessLogoFile!.path.split(Platform.pathSeparator).last,
      );
    }
    if (_businessCoverFile != null) {
      data['business_image'] = await MultipartFile.fromFile(
        _businessCoverFile!.path,
        filename: _businessCoverFile!.path.split(Platform.pathSeparator).last,
      );
    }
    if (_removeLogo) data['remove_business_logo'] = 'true';
    if (_removeCover) data['remove_business_image'] = 'true';

    setState(() => isSavingBusiness = true);
    try {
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
          _businessCoverFile = null;
          _removeLogo = false;
          _removeCover = false;
        });
        CustomToast.show(
          context,
          message: 'Business profile updated successfully',
          icon: Icons.check_circle,
          color: AppStyle.success,
        );
      } else {
        CustomToast.show(
          context,
          message: response is Map
              ? response['message']?.toString() ??
                    'Unable to update business profile'
              : 'Invalid server response',
          icon: Icons.error,
          color: AppStyle.error,
        );
      }
    } catch (error) {
      if (!mounted) return;
      CustomToast.show(
        context,
        message:
            'Unable to update business profile: ${friendlyErrorMessage(error)}',
        icon: Icons.error,
        color: AppStyle.error,
      );
    } finally {
      if (mounted) setState(() => isSavingBusiness = false);
    }
  }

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

  Widget _buildProfileToggle() {
    return ToggleSwitch(
      minWidth: double.infinity,
      minHeight: 46,
      initialLabelIndex: selectedProfileTab,
      totalSwitches: 2,
      labels: const ["Personal Profile", "Business Profile"],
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

  Widget _buildProfileView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileHeader(
            name: profile?['name'] ?? "Unknown",
            email: profile?['email'] ?? "Unknown",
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

  Widget _buildPersonalProfile() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
              label: "Phone Number",
              value: profile?['phone'],
            ),
          ],
        ),

        const SizedBox(height: 20),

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
              label: 'Village / District',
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
          ],
        ),

        const SizedBox(height: 20),

        _buildEditButton(
          label: "Edit Personal Profile",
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
            label: const Text("Delete Account"),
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
              "Business profile not available yet",
              style: AppStyle.body.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              'Please check your business onboarding process again.',
              textAlign: TextAlign.center,
              style: AppStyle.body.copyWith(color: AppStyle.textSecondary),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _loadBusinessProfile,
              icon: const Icon(Icons.refresh),
              label: const Text("Reload"),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isPresent(businessProfile?['business_image_url']))
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              businessProfile!['business_image_url'].toString(),
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        const SizedBox(height: 16),
        _buildBusinessLogoPreview(),

        const SizedBox(height: 20),

        ProfileSection(
          title: "Business Information",
          children: [
            ProfileInfoTile(
              icon: Icons.storefront_outlined,
              label: "Business Name",
              value: businessProfile?['business_name'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.description_outlined,
              label: "Description",
              value: businessProfile?['business_description'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.phone_outlined,
              label: "Business Phone",
              value: businessProfile?['business_phone'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.email_outlined,
              label: "Business Email",
              value: businessProfile?['business_email'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.location_on_outlined,
              label: "Business Address",
              value: businessProfile?['business_address'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.category_outlined,
              label: "Category",
              value: businessProfile?['business_category'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.calendar_today_outlined,
              label: "Established",
              value: businessProfile?['established_date'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.phone_android_outlined,
              label: "Alternative Phone",
              value: businessProfile?['alternative_phone'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.public_outlined,
              label: "Website",
              value: businessProfile?['website_url'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.share_outlined,
              label: "Social Media",
              value: businessProfile?['socialmedia_url'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.location_city_outlined,
              label: "Village",
              value: businessProfile?['village'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.map_outlined,
              label: "District",
              value: businessProfile?['district'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.location_city_outlined,
              label: "City",
              value: businessProfile?['city'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.map_outlined,
              label: "Province",
              value: businessProfile?['province'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.markunread_mailbox_outlined,
              label: "Postal Code",
              value: businessProfile?['postal_code'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.calendar_month_outlined,
              label: "Operating Days",
              value: businessProfile?['operating_days'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.access_time_outlined,
              label: "Opening Time",
              value: businessProfile?['opening_time'],
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.access_time_filled_outlined,
              label: "Closing Time",
              value: businessProfile?['closing_time'],
            ),
          ],
        ),

        const SizedBox(height: 20),

        ProfileSection(
          title: "Bank Account Information",
          children: [
            ProfileInfoTile(
              icon: Icons.account_balance_outlined,
              label: "Bank Name",
              value: businessProfile?['bank_name'],
              emptyText: '-',
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.credit_card_outlined,
              label: "Account Number",
              value: businessProfile?['bank_account_number'],
              emptyText: '-',
            ),
            const ProfileSectionDivider(),
            ProfileInfoTile(
              icon: Icons.person_outline,
              label: "Account Holder Name",
              value: businessProfile?['bank_account_holder'],
              emptyText: '-',
            ),
          ],
        ),

        const SizedBox(height: 20),

        _buildEditButton(
          label: "Edit Business Profile",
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
            businessProfile?['business_name']?.toString() ?? "Business Logo",
            style: AppStyle.body.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            "Business Logo",
            style: AppStyle.body.copyWith(
              color: AppStyle.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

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

  Widget _buildEditForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      physics: const AlwaysScrollableScrollPhysics(),
      child: ProfileEditForm(
        initialName: profile?['name'] ?? '',
        initialEmail: profile?['email'] ?? '',
        initialPhone: profile?['phone'],
        initialAddress: profile?['address'],
        initialVillage: profile?['village'],
        initialDistrict: profile?['district'],
        onCancel: () => setState(() => isEditing = false),
        onSave: _saveProfile,
        isLoading: isSaving,
      ),
    );
  }

  Widget _buildBusinessEditForm() {
    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: const Appbar(showBack: true, title: "Business Profile"),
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
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        onPressed: isSavingBusiness ? null : _pickBusinessLogo,
                        icon: const Icon(
                          Icons.photo_library_outlined,
                          size: 16,
                        ),
                        label: const Text('Change logo'),
                      ),
                      TextButton.icon(
                        onPressed: isSavingBusiness
                            ? null
                            : _removeBusinessLogo,
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('Remove logo'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppStyle.error,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const SizedBox(height: 24),
            AppSectionHeader(title: "Business Cover"),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _businessCoverFile != null
                  ? Image.file(
                      _businessCoverFile!,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : isPresent(businessProfile?['business_image_url'])
                  ? Image.network(
                      businessProfile!['business_image_url'].toString(),
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          Container(height: 150, color: AppStyle.mint),
                    )
                  : Container(
                      height: 150,
                      width: double.infinity,
                      color: AppStyle.mint,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.image_outlined,
                        size: 36,
                        color: AppStyle.primary,
                      ),
                    ),
            ),
            Row(
              children: [
                TextButton.icon(
                  onPressed: isSavingBusiness ? null : _pickBusinessCover,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Choose cover'),
                ),
                TextButton(
                  onPressed: isSavingBusiness
                      ? null
                      : () => setState(() {
                          _businessCoverFile = null;
                          _removeCover = true;
                        }),
                  child: const Text('Remove'),
                ),
              ],
            ),
            AppSectionHeader(title: "Business Information"),
            const SizedBox(height: 16),

            AppTextField(
              controller: _businessNameController,
              label: 'Business Name *',
              hintText: "Enter business name",
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _businessDescriptionController,
              label: 'Business Description',
              hintText: "Describe your business",
              maxLines: 3,
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _businessPhoneController,
              label: "Business Phone",
              hintText: '08xxxxxxxxxx',
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _businessEmailController,
              label: "Business Email",
              hintText: 'business@email.com (optional)',
              keyboardType: TextInputType.emailAddress,
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _businessAddressController,
              label: "Business Address",
              hintText: "Full business address",
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _businessFields['business_category']!,
              label: "Business Category",
              hintText: "e.g. Food & Beverage",
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _businessFields['established_date']!,
              label: "Established Date",
              hintText: "YYYY-MM-DD",
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _businessFields['alternative_phone']!,
              label: "Alternative Phone",
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _businessFields['socialmedia_url']!,
              label: "Social Media URL",
              hintText: "https://...",
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _businessFields['website_url']!,
              label: "Website URL",
              hintText: "https://...",
            ),
            const SizedBox(height: 24),
            AppSectionHeader(title: "Business Location"),
            const SizedBox(height: 16),

            AppTextField(
              controller: _businessFields['village']!,
              label: "Village",
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _businessFields['district']!,
              label: "District",
            ),

            const SizedBox(height: 16),

            _fixedLocationField("City", "Depok"),

            const SizedBox(height: 16),

            _fixedLocationField("Province", "Jawa Barat"),

            const SizedBox(height: 16),

            AppTextField(
              controller: _businessFields['postal_code']!,
              label: "Postal Code",
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            AppSectionHeader(title: "Operating Hours"),
            const SizedBox(height: 16),
            AppTextField(
              controller: _businessFields['operating_days']!,
              label: "Operating Days",
              hintText: "e.g. Monday - Saturday",
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _businessFields['opening_time']!,
              label: "Opening Time",
              hintText: "HH:mm",
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _businessFields['closing_time']!,
              label: "Closing Time",
              hintText: "HH:mm",
            ),
            const SizedBox(height: 24),
            AppSectionHeader(title: "Bank Account Information"),

            const SizedBox(height: 16),

            AppTextField(
              controller: _bankNameController,
              label: "Bank Name",
              hintText: 'e.g. BCA, BRI, Mandiri',
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _bankAccountController,
              label: "Account Number",
              hintText: "Account number",
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _bankAccountNameController,
              label: "Account Holder Name",
              hintText: "Account holder name",
            ),

            const SizedBox(height: 32),

            Row(
              children: [
                Expanded(
                  child: AppButtonBuilder(
                    button: AppButtonBuilder.outline(
                      label: "Cancel",
                      onPressed: isSavingBusiness
                          ? null
                          : () {
                              setState(() {
                                isEditingBusiness = false;
                                _businessLogoFile = null;
                                _businessCoverFile = null;
                              });
                            },
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: AppButtonBuilder(
                    button: AppButtonBuilder.primary(
                      label: isSavingBusiness ? "Saving…" : "Save",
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
