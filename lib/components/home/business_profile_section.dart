import 'dart:math';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../api/services/business_service.dart';
import '../../utils/api_helpers.dart';
import '../../styles/style.dart';

class BusinessProfileSection extends StatefulWidget {
  const BusinessProfileSection({super.key});

  @override
  State<BusinessProfileSection> createState() => _BusinessProfileSectionState();
}

class _BusinessProfileSectionState extends State<BusinessProfileSection> {
  List businesses = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getBusinesses();
  }

  Future<void> getBusinesses() async {
    try {
      final response = await ApiBusiness.getAllBusinessProfiles();

      if (!mounted) return;

      List data = parseListResponse(response);

      data = List.from(data);
      data.shuffle(Random());

      setState(() {
        businesses = data.take(7).toList();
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
      return const SizedBox(
        height: 110,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (businesses.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: businesses.length,
        itemBuilder: (context, index) {
          final business = businesses[index];
          final name = business['business_name'] ?? 'Unnamed Business';
          final logo = business['business_logo_url'];

          return Container(
            width: 80,
            margin: const EdgeInsets.only(right: 16),
            child: Column(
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
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.store_outlined),
                          )
                        : const Icon(
                            Icons.store_outlined,
                            color: AppStyle.primary,
                            size: 28,
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyle.caption,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
