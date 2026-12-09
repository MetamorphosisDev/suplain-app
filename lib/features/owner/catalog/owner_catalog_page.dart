import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/widgets/inputs/app_text_field.dart';

import 'package:suplain_application/features/owner/catalog/product_section.dart';

import 'package:suplain_application/api/services/category_service.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

import 'package:suplain_application/core/routing/app_routes.dart';

class OwnerCatalogPage extends StatefulWidget {
  const OwnerCatalogPage({super.key});

  @override
  State<OwnerCatalogPage> createState() => _OwnerCatalogPageState();
}

class _OwnerCatalogPageState extends State<OwnerCatalogPage> {
  List<dynamic> categories = [];
  String? selectedCategoryId;

  final _searchController = TextEditingController();
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> loadCategories() async {
    try {
      final response = await CategoriesService.getAllCategories();
      if (!mounted) return;
      setState(() {
        categories = parseListResponse(response);
      });
    } catch (error) {
      // Ignore category load failure.
    }
  }

  void _onCategorySelected(String? categoryId) {
    if (selectedCategoryId == categoryId) return;

    setState(() {
      selectedCategoryId = categoryId;
    });
  }

  void _onSearchChanged(String value) {
    setState(() {
      searchQuery = value;
    });
  }

  void _openProductDetail(dynamic product) {
    context.push(AppRoutes.productDetail, extra: product);
  }

  Widget _buildSearchBar() {
    return AppSearchField(
      controller: _searchController,
      hintText: 'Search products...',
      onClear: () => _onSearchChanged(''),
      onChanged: _onSearchChanged,
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          String? id;
          String name;

          if (index == 0) {
            id = null;
            name = "All";
          } else {
            id = categories[index - 1]['id'].toString();
            name = categories[index - 1]['name'].toString();
          }

          final isSelected = selectedCategoryId == id;

          return GestureDetector(
            onTap: () => _onCategorySelected(id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppStyle.primary : AppStyle.surface,
                borderRadius: BorderRadius.circular(AppStyle.radiusMd),
                border: Border.all(
                  color: isSelected ? AppStyle.primary : AppStyle.border,
                ),
              ),
              child: Text(
                name,
                style: AppStyle.bodySm.copyWith(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppStyle.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppStyle.primary,
      onRefresh: () async {
        await loadCategories();
        setState(() {});
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Products", style: AppStyle.headingMd),
            const SizedBox(height: AppStyle.space1),
            Text(
              'Temukan bahan baku yang dibutuhkan bisnismu.',
              style: AppStyle.bodyMd.copyWith(color: AppStyle.textSecondary),
            ),
            const SizedBox(height: AppStyle.space5),

            _buildSearchBar(),
            const SizedBox(height: AppStyle.itemGap),

            if (categories.isEmpty)
              const SkeletonLoading(height: 44, borderRadius: AppStyle.radiusMd)
            else
              _buildCategoryChips(),
            const SizedBox(height: AppStyle.space5),

            ProductSection(
              categoryId: selectedCategoryId,
              categories: categories,
              searchQuery: searchQuery,
              onProductTap: _openProductDetail,
            ),
          ],
        ),
      ),
    );
  }
}
