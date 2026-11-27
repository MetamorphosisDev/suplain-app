import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../api/services/product_service.dart';
import '../../../styles/style.dart';
import '../../skeleton_loading.dart';

class ProductSection extends StatefulWidget {
  final String? categoryId;

  const ProductSection({super.key, this.categoryId});

  @override
  State<ProductSection> createState() => _ProductSectionState();
}

class _ProductSectionState extends State<ProductSection> {
  List products = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    getProducts();
  }

  @override
  void didUpdateWidget(covariant ProductSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.categoryId != widget.categoryId) {
      getProducts();
    }
  }

  // Get products from API
  Future<void> getProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response;

      if (widget.categoryId == null) {
        response = await ProductService.getAllProducts();
      } else {
        response = await ProductService.getProductsByCategory(
          widget.categoryId!,
        );
      }

      if (!mounted) return;

      setState(() {
        if (response is List) {
          products = response;
        } else {
          products = response['data'] ?? [];
        }
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Failed to load products.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Build page
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 4,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
        itemBuilder: (context, index) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonLoading(
                height: 140,
                width: double.infinity,
                borderRadius: 16,
              ),
              const SizedBox(height: 10),
              const SkeletonLoading(height: 12, width: 120),
              const SizedBox(height: 8),
              const SkeletonLoading(height: 12, width: 80),
            ],
          );
        },
      );
    }

    if (errorMessage != null) {
      return Text(errorMessage!);
    }

    if (products.isEmpty) {
      return const Text('No products available.');
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemBuilder: (context, index) {
        final product = products[index];

        final name = product['name'];
        final price = product['price'];
        final image = product['image_url'];

        // Product card
        return Container(
          decoration: BoxDecoration(
            color: AppStyle.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppStyle.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product image
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: image != null && image.toString().isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: image.toString(),
                            width: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (context, url) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                            errorWidget: (context, url, error) {
                              return const Center(
                                child: Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 32,
                                ),
                              );
                            },
                          )
                        : const Center(
                            child: Icon(Icons.inventory_2_outlined, size: 32),
                          ),
                  ),
                ),
              ),

              // Product information
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyle.body,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Rp $price',
                      style: AppStyle.caption.copyWith(
                        color: AppStyle.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
