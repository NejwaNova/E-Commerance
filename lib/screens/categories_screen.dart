import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/product_provider.dart';
import 'category_products_screen.dart';
import 'widgets/state_widgets.dart';

/// Lets the user browse by category, each opening a dedicated
/// products-by-category screen.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  // A small set of icons/colors purely for visual variety - falls back
  // to a generic icon for any category not listed here.
  static const _icons = {
    "men's clothing": Icons.checkroom_rounded,
    "women's clothing": Icons.dry_cleaning_rounded,
    'jewelery': Icons.diamond_outlined,
    'electronics': Icons.devices_other_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Categories',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
              ),
            ),
          ),
          Expanded(child: _buildBody(context, products)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, ProductProvider products) {
    switch (products.status) {
      case LoadStatus.initial:
      case LoadStatus.loading:
        return const LoadingView(message: 'Loading categories…');
      case LoadStatus.error:
        return ErrorView(message: products.errorMessage ?? 'Unknown error', onRetry: products.retry);
      case LoadStatus.loaded:
        if (products.categories.isEmpty) {
          return const EmptyView(message: 'No categories available', icon: Icons.category_outlined);
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: products.categories.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final category = products.categories[i];
            final label = category[0].toUpperCase() + category.substring(1);
            return Material(
              color: AppColors.lavenderLight,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => CategoryProductsScreen(category: category, title: label)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: Icon(_icons[category] ?? Icons.shopping_bag_outlined, color: AppColors.lavenderDark),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textDark)),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                    ],
                  ),
                ),
              ),
            );
          },
        );
    }
  }
}
