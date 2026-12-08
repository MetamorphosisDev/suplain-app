import 'package:flutter/material.dart';

import 'package:suplain_application/api/services/category_service.dart';
import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';

class CategorySection extends StatefulWidget {
  final Function(String?) onCategorySelected;

  const CategorySection({super.key, required this.onCategorySelected});

  @override
  State<CategorySection> createState() => _CategorySectionState();
}

class _CategorySectionState extends State<CategorySection> {
  List categories = [];
  String? selectedCategoryId;
  bool isLoading = true;
  String? errorMessage;

  Widget buildSkeleton() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        separatorBuilder: (context, index) {
          return const SizedBox(width: AppStyle.space2);
        },
        itemBuilder: (context, index) {
          return const SkeletonLoading(
            height: 44,
            width: 80,
            borderRadius: AppStyle.radiusMd,
          );
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    getCategories();
  }

  Future<void> getCategories() async {
    try {
      final response = await CategoriesService.getAllCategories();

      if (!mounted) return;

      setState(() {
        if (response is List) {
          categories = response;
        } else {
          categories = response['data'] ?? [];
        }
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Failed to load categories';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return buildSkeleton();
    }

    if (errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppStyle.space2),
        child: Text(
          errorMessage!,
          style: AppStyle.bodySm.copyWith(color: AppStyle.textSecondary),
        ),
      );
    }

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) {
          return const SizedBox(width: AppStyle.space2);
        },
        itemBuilder: (context, index) {
          String? id;
          String name;

          if (index == 0) {
            id = null;
            name = 'Semua';
          } else {
            id = categories[index - 1]['id'].toString();
            name = categories[index - 1]['name'].toString();
          }

          final isSelected = selectedCategoryId == id;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategoryId = id;
              });

              widget.onCategorySelected(id);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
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
                style: AppStyle.bodySmEmphasis.copyWith(
                  color: isSelected ? AppStyle.white : AppStyle.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
