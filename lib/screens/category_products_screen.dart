import 'package:flutter/material.dart';
import '../data/models/product_model.dart';
import '../data/services/api_service.dart';
import 'widgets/product_card.dart';
import 'widgets/state_widgets.dart';

/// Shows all products within one category (reached from CategoriesScreen).
class CategoryProductsScreen extends StatefulWidget {
  final String category;
  final String title;
  const CategoryProductsScreen({super.key, required this.category, required this.title});

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  final _api = ApiService();
  late Future<List<Product>> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.getProductsByCategory(widget.category);
  }

  void _retry() {
    setState(() => _future = _api.getProductsByCategory(widget.category));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<List<Product>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView(message: 'Loading products…');
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: snapshot.error.toString().replaceFirst('ApiException: ', ''),
              onRetry: _retry,
            );
          }
          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return const EmptyView(message: 'No products in this category yet', icon: Icons.inventory_2_outlined);
          }
          return LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = (constraints.maxWidth / 190).floor().clamp(2, 5);
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: 0.62,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, i) => ProductCard(product: list[i]),
              );
            },
          );
        },
      ),
    );
  }
}
