import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:suplain_application/api/services/business_service.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';
import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';

class BusinessProfileSection extends StatefulWidget {
  const BusinessProfileSection({super.key});

  @override
  State<BusinessProfileSection> createState() => _BusinessProfileSectionState();
}

class _BusinessProfileSectionState extends State<BusinessProfileSection> {
  dynamic business;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getBusinessProfile();
  }

  Future<void> getBusinessProfile() async {
    try {
      final response = await ApiBusiness.getBusinessProfileInHome();

      if (!mounted) return;

      final data = parseListResponse(response);
      final businessData = data.isNotEmpty ? data.first : null;

      setState(() {
        business = businessData;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return SizedBox(
        height: 110,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SkeletonLoading(
              width: 64,
              height: 64,
              borderRadius: AppStyle.radiusFull,
            ),
            const SizedBox(height: AppStyle.space2),
            const SkeletonLoading(
              width: 60,
              height: 10,
              borderRadius: AppStyle.radiusXs,
            ),
          ],
        ),
      );
    }

    if (business == null) {
      return const SizedBox.shrink();
    }

    final name = business['business_name'] ?? "Business Name";
    final logo = business['business_logo_url'];

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 100, minWidth: 80),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppStyle.border),
            ),
            child: ClipOval(
              child: logo != null && logo.toString().isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: logo,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) => const Icon(
                        Icons.store_outlined,
                        color: AppStyle.primary,
                      ),
                    )
                  : const Icon(
                      Icons.store_outlined,
                      color: AppStyle.primary,
                      size: 28,
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: Text(
              name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppStyle.caption,
            ),
          ),
        ],
      ),
    );
  }
}
