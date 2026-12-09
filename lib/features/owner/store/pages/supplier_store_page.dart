import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/navigation/app_bar.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/widgets/status/state_views.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

import 'package:suplain_application/api/services/business_service.dart';
import 'package:suplain_application/api/services/product_service.dart';
import 'package:suplain_application/api/services/category_service.dart';
import 'package:suplain_application/api/services/product_units_service.dart';

import 'package:suplain_application/shared/products/product_card.dart';

/// Owner-facing supplier store page.
/// Displays business profile and product catalog for a specific supplier.
class SupplierStorePage extends StatefulWidget {
  final String supplierId;

  const SupplierStorePage({super.key, required this.supplierId});

  @override
  State<SupplierStorePage> createState() => _SupplierStorePageState();
}

class _SupplierStorePageState extends State<SupplierStorePage> {
  Map<String, dynamic>? _businessProfile;
  List<dynamic> _products = [];
  List<dynamic> _categories = [];
  List<dynamic> _productUnits = [];

  bool _isLoadingProfile = true;
  bool _isLoadingProducts = true;
  String? _productsError;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([
      _loadBusinessProfile(),
      _loadProducts(),
      _loadCategories(),
      _loadProductUnits(),
    ]);
  }

  Future<void> _loadBusinessProfile() async {
    if (!mounted) return;
    setState(() {
      _isLoadingProfile = true;
    });

    try {
      final response = await ApiBusiness.getBusinessProfileBySupplierId(widget.supplierId);
      final list = parseListResponse(response);

      if (!mounted) return;

      if (list.isNotEmpty && list.first is Map) {
        setState(() {
          _businessProfile = Map<String, dynamic>.from(list.first as Map);
        });
      } else {
        setState(() {
          _businessProfile = null;
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _businessProfile = null;
      });
    } finally {
      if (mounted) {
        setState(() => _isLoadingProfile = false);
      }
    }
  }

  Future<void> _loadProducts() async {
    if (!mounted) return;
    setState(() {
      _isLoadingProducts = true;
      _productsError = null;
    });

    try {
      final response = await ProductService.getProductsBySupplier(widget.supplierId);
      final list = parseListResponse(response);

      if (!mounted) return;

      setState(() {
        _products = list;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _productsError = friendlyErrorMessage(error);
      });
    } finally {
      if (mounted) {
        setState(() => _isLoadingProducts = false);
      }
    }
  }

  Future<void> _loadCategories() async {
    try {
      final response = await CategoriesService.getAllCategories();
      if (!mounted) return;
      _categories = parseListResponse(response);
    } catch (_) {}
  }

  Future<void> _loadProductUnits() async {
    try {
      final response = await ProductunitsService.getAllProductUnits();
      if (!mounted) return;
      _productUnits = parseListResponse(response);
    } catch (_) {}
  }

  void _onProductTap(dynamic product) {
    context.pushNamed('productDetail', extra: product);
  }

  Widget _buildLoadingProfile() {
    return Column(
      children: [
        SkeletonLoading(height: 180, width: double.infinity, borderRadius: 0),
        const SizedBox(height: AppStyle.space4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppStyle.pagePadding),
          child: Column(
            children: [
              SkeletonLoading(height: 48, width: 48, borderRadius: AppStyle.radiusFull),
              const SizedBox(height: AppStyle.space3),
              SkeletonLoading(height: 24, width: 180, borderRadius: AppStyle.radiusSm),
              const SizedBox(height: AppStyle.space2),
              SkeletonLoading(height: 16, width: 140, borderRadius: AppStyle.radiusSm),
              const SizedBox(height: AppStyle.space2),
              SkeletonLoading(height: 16, width: 120, borderRadius: AppStyle.radiusSm),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBusinessProfile() {
    if (_businessProfile == null) {
      return _buildProfileNotFound();
    }

    final profile = _businessProfile!;
    final businessName = profile['business_name']?.toString() ?? 'Unknown Store';
    final businessCategory = profile['business_category']?.toString() ?? '';
    final businessDescription = profile['business_description']?.toString() ?? '';
    final businessImageUrl = profile['business_image_url']?.toString();
    final businessLogoUrl = profile['business_logo_url']?.toString();
    final isVerified = profile['is_verified'] == true;
    final businessAddress = profile['business_address']?.toString() ?? '';
    final village = profile['village']?.toString() ?? '';
    final district = profile['district']?.toString() ?? '';
    final city = profile['city']?.toString() ?? '';
    final province = profile['province']?.toString() ?? '';
    final postalCode = profile['postal_code']?.toString() ?? '';
    final establishedDate = profile['established_date']?.toString() ?? '';
    final operatingDays = profile['operating_days']?.toString() ?? '';
    final openingTime = profile['opening_time']?.toString() ?? '';
    final closingTime = profile['closing_time']?.toString() ?? '';
    final businessPhone = profile['business_phone']?.toString() ?? '';
    final businessEmail = profile['business_email']?.toString() ?? '';
    final alternativePhone = profile['alternative_phone']?.toString() ?? '';
    final websiteUrl = profile['website_url']?.toString() ?? '';
    final socialmediaUrl = profile['socialmedia_url']?.toString() ?? '';

    return CustomScrollView(
      slivers: [
        // Store Header with banner and logo
        SliverToBoxAdapter(
          child: _buildStoreHeader(
            businessName,
            businessCategory,
            businessImageUrl,
            businessLogoUrl,
            isVerified,
            district,
            city,
          ),
        ),

        // Store content
        SliverPadding(
          padding: const EdgeInsets.all(AppStyle.pagePadding),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Description
              if (businessDescription.isNotEmpty) ...[
                _buildSectionTitle('Description'),
                const SizedBox(height: AppStyle.space2),
                _buildDescriptionCard(businessDescription),
                const SizedBox(height: AppStyle.sectionGap),
              ],

              // Business Information
              _buildSectionTitle('Business Information'),
              const SizedBox(height: AppStyle.space2),
              _buildBusinessInfoCard(
                category: businessCategory,
                address: businessAddress,
                village: village,
                district: district,
                city: city,
                province: province,
                postalCode: postalCode,
                establishedDate: establishedDate,
                operatingDays: operatingDays,
                openingTime: openingTime,
                closingTime: closingTime,
              ),
              const SizedBox(height: AppStyle.sectionGap),

              // Contact Information
              _buildSectionTitle('Contact Information'),
              const SizedBox(height: AppStyle.space2),
              _buildContactInfoCard(
                phone: businessPhone,
                email: businessEmail,
                alternativePhone: alternativePhone,
                websiteUrl: websiteUrl,
                socialmediaUrl: socialmediaUrl,
              ),
              const SizedBox(height: AppStyle.sectionGap),

              // Products Section
              _buildSectionTitle('Products'),
              const SizedBox(height: AppStyle.space2),
              _buildProductsSection(),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileNotFound() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppStyle.space6),
        child: EmptyStates.custom(
          icon: Icons.storefront_outlined,
          title: 'Store Not Found',
          message: 'This supplier does not have an active business profile.',
        ),
      ),
    );
  }

  Widget _buildStoreHeader(
    String businessName,
    String businessCategory,
    String? bannerUrl,
    String? logoUrl,
    bool isVerified,
    String district,
    String city,
  ) {
    final location = [district, city].where((v) => v.isNotEmpty).join(', ');

    return Stack(
      children: [
        // Banner image
        SizedBox(
          height: 180,
          width: double.infinity,
          child: bannerUrl != null && bannerUrl.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: bannerUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      SkeletonLoading(height: 180, width: double.infinity, borderRadius: 0),
                  errorWidget: (context, url, error) =>
                      Container(color: AppStyle.mint.withAlpha(30)),
                )
              : Container(
                  color: AppStyle.mint.withAlpha(30),
                  child: Center(
                    child: Icon(Icons.storefront_outlined, size: 64, color: AppStyle.textTertiary),
                  ),
                ),
        ),

        // Gradient overlay
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withAlpha(180),
                ],
                stops: const [0.6, 1.0],
              ),
            ),
          ),
        ),

        // Content
        Positioned(
          left: AppStyle.pagePadding,
          right: AppStyle.pagePadding,
          bottom: AppStyle.pagePadding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Logo
              _buildLogo(logoUrl),
              const SizedBox(width: AppStyle.space3),
              // Name, category, location, verification
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            businessName,
                            style: AppStyle.headingMd.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isVerified) ...[
                          const SizedBox(width: AppStyle.space2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppStyle.space2,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(AppStyle.radiusChip),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified, size: 14, color: AppStyle.primary),
                                const SizedBox(width: 4),
                                Text(
                                  'Verified',
                                  style: AppStyle.captionSm.copyWith(
                                    color: AppStyle.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (businessCategory.isNotEmpty) ...[
                      const SizedBox(height: AppStyle.space1),
                      Text(
                        businessCategory,
                        style: AppStyle.bodyMd.copyWith(color: Colors.white.withAlpha(220)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (location.isNotEmpty) ...[
                      const SizedBox(height: AppStyle.space1),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: Colors.white.withAlpha(200),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              location,
                              style: AppStyle.captionMd.copyWith(
                                color: Colors.white.withAlpha(200),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLogo(String? logoUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppStyle.radiusMd),
      child: Container(
        width: 72,
        height: 72,
        color: Colors.white.withAlpha(30),
        child: logoUrl != null && logoUrl.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: logoUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    SkeletonLoading(height: 72, width: 72, borderRadius: AppStyle.radiusMd),
                errorWidget: (context, url, error) => Icon(
                  Icons.storefront_outlined,
                  size: AppStyle.iconLg * 1.5,
                  color: Colors.white.withAlpha(180),
                ),
              )
            : Icon(
                Icons.storefront_outlined,
                size: AppStyle.iconLg * 1.5,
                color: Colors.white.withAlpha(180),
              ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppStyle.headingSm.copyWith(
        fontWeight: FontWeight.w700,
        color: AppStyle.textPrimary,
      ),
    );
  }

  Widget _buildDescriptionCard(String description) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppStyle.cardPadding),
      decoration: BoxDecoration(
        color: AppStyle.surface,
        borderRadius: BorderRadius.circular(AppStyle.radiusCard),
        border: Border.all(color: AppStyle.border),
      ),
      child: Text(
        description,
        style: AppStyle.bodyMd.copyWith(color: AppStyle.textSecondary, height: 1.5),
      ),
    );
  }

  Widget _buildBusinessInfoCard({
    required String category,
    required String address,
    required String village,
    required String district,
    required String city,
    required String province,
    required String postalCode,
    required String establishedDate,
    required String operatingDays,
    required String openingTime,
    required String closingTime,
  }) {
    final List<Widget> rows = [];

    if (category.isNotEmpty) {
      rows.add(_buildInfoRow('Category', category));
    }

    if (address.isNotEmpty) {
      rows.add(_buildInfoRow('Address', address));
    }

    final locationParts = [village, district, city, province, postalCode]
        .where((v) => v.isNotEmpty)
        .join(', ');
    if (locationParts.isNotEmpty) {
      rows.add(_buildInfoRow('Location', locationParts));
    }

    if (establishedDate.isNotEmpty) {
      rows.add(_buildInfoRow('Established', establishedDate));
    }

    if (operatingDays.isNotEmpty) {
      rows.add(_buildInfoRow('Operating Days', operatingDays));
    }

    if (openingTime.isNotEmpty && closingTime.isNotEmpty) {
      rows.add(_buildInfoRow('Operating Hours', '$openingTime - $closingTime'));
    } else if (openingTime.isNotEmpty) {
      rows.add(_buildInfoRow('Opens At', openingTime));
    } else if (closingTime.isNotEmpty) {
      rows.add(_buildInfoRow('Closes At', closingTime));
    }

    if (rows.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(AppStyle.cardPadding),
      decoration: BoxDecoration(
        color: AppStyle.surface,
        borderRadius: BorderRadius.circular(AppStyle.radiusCard),
        border: Border.all(color: AppStyle.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1) Divider(color: AppStyle.divider, height: AppStyle.space4),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: AppStyle.bodyMd.copyWith(
              color: AppStyle.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppStyle.bodyMd.copyWith(color: AppStyle.textPrimary),
          ),
        ),
      ],
    );
  }

  Widget _buildContactInfoCard({
    required String phone,
    required String email,
    required String alternativePhone,
    required String websiteUrl,
    required String socialmediaUrl,
  }) {
    final List<Widget> rows = [];

    if (phone.isNotEmpty) {
      rows.add(_buildContactRow(Icons.phone_outlined, 'Phone', phone));
    }

    if (alternativePhone.isNotEmpty) {
      rows.add(_buildContactRow(Icons.phone_outlined, 'Alt. Phone', alternativePhone));
    }

    if (email.isNotEmpty) {
      rows.add(_buildContactRow(Icons.email_outlined, 'Email', email));
    }

    if (websiteUrl.isNotEmpty) {
      rows.add(_buildContactRow(Icons.language_outlined, 'Website', websiteUrl));
    }

    if (socialmediaUrl.isNotEmpty) {
      rows.add(_buildContactRow(Icons.share_outlined, 'Social Media', socialmediaUrl));
    }

    if (rows.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppStyle.cardPadding),
        decoration: BoxDecoration(
          color: AppStyle.surface,
          borderRadius: BorderRadius.circular(AppStyle.radiusCard),
          border: Border.all(color: AppStyle.border),
        ),
        child: Text(
          'No contact information available.',
          style: AppStyle.bodyMd.copyWith(color: AppStyle.textSecondary),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppStyle.cardPadding),
      decoration: BoxDecoration(
        color: AppStyle.surface,
        borderRadius: BorderRadius.circular(AppStyle.radiusCard),
        border: Border.all(color: AppStyle.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1) Divider(color: AppStyle.divider, height: AppStyle.space4),
          ],
        ],
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppStyle.textSecondary),
        const SizedBox(width: AppStyle.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppStyle.captionSm.copyWith(
                  color: AppStyle.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppStyle.bodyMd.copyWith(color: AppStyle.textPrimary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductsSection() {
    if (_isLoadingProducts) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = constraints.maxWidth < 600 ? 2 : 3;
          final childAspectRatio = constraints.maxWidth < 360 ? 0.65 : 0.6;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 6,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              childAspectRatio: childAspectRatio,
            ),
            itemBuilder: (context, index) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonLoading(
                    height: 170,
                    width: double.infinity,
                    borderRadius: AppStyle.radiusCard,
                  ),
                  const SizedBox(height: 12),
                  SkeletonLoading(height: 14, width: double.infinity),
                  const SizedBox(height: 8),
                  SkeletonLoading(height: 14, width: 100),
                  const SizedBox(height: 10),
                  SkeletonLoading(height: 16, width: 80),
                ],
              );
            },
          );
        },
      );
    }

    if (_productsError != null) {
      return ErrorState(message: _productsError, onAction: _loadProducts);
    }

    if (_products.isEmpty) {
      return EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'No Products Available',
        message: 'This supplier has no available products at the moment.',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth < 600 ? 2 : 3;
        final childAspectRatio = constraints.maxWidth < 360 ? 0.65 : 0.6;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 16,
            childAspectRatio: childAspectRatio,
          ),
          itemBuilder: (context, index) {
            final product = _products[index];
            return ProductCard(
              product: product,
              productUnits: _productUnits,
              categories: _categories,
              onTap: () => _onProductTap(product),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final businessName = _businessProfile?['business_name']?.toString() ?? 'Supplier Store';

    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: Appbar(
        showBack: true,
        fallbackLocation: '/products',
        onBack: () => context.pop(),
        showLogo: false,
        title: _isLoadingProfile ? null : businessName,
      ),
      body: SafeArea(
        child: _isLoadingProfile
            ? _buildLoadingProfile()
            : _businessProfile == null
                ? _buildProfileNotFound()
                : _buildBusinessProfile(),
      ),
    );
  }
}