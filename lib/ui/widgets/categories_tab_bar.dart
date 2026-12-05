import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:evently_c21_online/core/extensions/widget_extension.dart';
import 'package:evently_c21_online/data/models/category_model.dart';
import 'package:flutter/material.dart';

class CategoriesTabBar extends StatelessWidget {
  final List<CategoryModel> categories;
  final CategoryModel selectedCategory;
  final ValueChanged<CategoryModel> onCategorySelected;
  final EdgeInsetsGeometry? padding;

  const CategoriesTabBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding ?? EdgeInsets.zero,
        itemCount: categories.length,
        separatorBuilder: (_, __) => 10.horizontalSpacing,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category.id == selectedCategory.id;
          return InkWell(
            onTap: () => onCategorySelected(category),
            borderRadius: BorderRadius.circular(24),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? context.colors.primary
                    : context.colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isSelected
                      ? context.colors.primary
                      : context.colors.outline,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    category.icon,
                    size: 20,
                    color: isSelected
                        ? context.colors.onPrimary
                        : context.colors.primary,
                  ),
                  8.horizontalSpacing,
                  Text(
                    category.getLocalizedName(context),
                    style: context.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
