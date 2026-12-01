import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../styles/style.dart';
import '../../components/skeleton_loading.dart';
import '../../components/home_page/services/product_section.dart';

import '../../api/services/category_service.dart';

import '../../routes/app_routes.dart';

/// Products catalog content widget.
///
/// Designed to be embedded inside [DashboardShell]. Does not include
/// a [Scaffold], [AppBar], or [BottomNavigationBar] — the shell provides
/// those. Token guard is handled at the shell level.
class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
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
        categories = _asList(response);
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

  List<dynamic> _asList(dynamic response) {
    if (response is List) return response;
    if (response is Map) return (response['data'] ?? []) as List<dynamic>;
    return <dynamic>[];
  }

  void _openProductDetail(dynamic product) {
    context.push(AppRoutes.productDetail, extra: product);
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: _onSearchChanged,
      style: AppStyle.body.copyWith(color: AppStyle.textPrimary),
      decoration: InputDecoration(
        hintText: 'Search products...',
        hintStyle: AppStyle.caption,
        prefixIcon: const Icon(Icons.search, color: AppStyle.textSecondary),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  _onSearchChanged('');
                },
                icon: const Icon(Icons.clear, color: AppStyle.textSecondary),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppStyle.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppStyle.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppStyle.secondary),
        ),
      ),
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
            name = 'All';
          } else {
            id = categories[index - 1]['id'].toString();
            name = categories[index - 1]['name'].toString();
          }

          final isSelected = selectedCategoryId == id;

          return GestureDetector(
            onTap: () => _onCategorySelected(id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppStyle.primary : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppStyle.primary : AppStyle.border,
                ),
              ),
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : Colors.black87,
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
            Text('Products', style: AppStyle.heading),
            const SizedBox(height: 8),
            Text(
              'Find the raw materials your business needs.',
              style: AppStyle.caption,
            ),
            const SizedBox(height: 20),

            _buildSearchBar(),
            const SizedBox(height: 16),

            if (categories.isEmpty)
              const SkeletonLoading(height: 44, borderRadius: 12)
            else
              _buildCategoryChips(),
            const SizedBox(height: 20),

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
