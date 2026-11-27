import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../api/services/product_service.dart';
import '../../styles/style.dart';

class ProductSection extends StatefulWidget {
  const ProductSection({super.key});

  @override
  State<ProductSection> createState() => _ProductSectionState();
}

class _ProductSectionState extends State<ProductSection> {
  late Future<dynamic> products;

  @override
  void initState() {
    super.initState();
    products = ProductService.getAllProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Daftar Produk', style: AppStyle.heading),
        const SizedBox(height: 16),

        FutureBuilder(
          future: products,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return const Text('Gagal memuat produk.');
            }

            final response = snapshot.data;

            final productList = response is List
                ? response
                : response is Map && response['data'] is List
                ? response['data']
                : [];

            if (productList.isEmpty) {
              return const Text('Belum ada produk tersedia.');
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: productList.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              itemBuilder: (context, index) {
                final product = productList[index];

                final name = product['name'];
                final price = product['price'];
                final image = product['image_url'];

                return Container(
                  decoration: BoxDecoration(
                    color: AppStyle.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppStyle.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                                    child: Icon(
                                      Icons.inventory_2_outlined,
                                      size: 32,
                                    ),
                                  ),
                          ),
                        ),
                      ),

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
          },
        ),
      ],
    );
  }
}
