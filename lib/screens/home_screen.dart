import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import 'cart_screen.dart';
import 'categories_screen.dart';
import 'profile_screen.dart';
import 'widgets/product_card.dart';
import 'widgets/state_widgets.dart';

/// Root screen after login. Hosts the bottom navigation between
/// Products, Categories, Cart and Profile.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;

  final _tabs = const [
    _ProductsTab(),
    CategoriesScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Kick off initial data loads once, right after first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadInitialData();
      context.read<CartProvider>().loadCart();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      body: IndexedStack(index: _tabIndex, children: _tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: [
          const BottomNavigationBarItem(
              icon: Icon(Icons.storefront_outlined),
              activeIcon: Icon(Icons.storefront),
              label: 'Products'),
          const BottomNavigationBarItem(
              icon: Icon(Icons.category_outlined),
              activeIcon: Icon(Icons.category),
              label: 'Categories'),
          BottomNavigationBarItem(
            icon: Badge(
              label: Text('${cart.totalItemCount}'),
              isLabelVisible: cart.totalItemCount > 0,
              backgroundColor: AppColors.lavenderDark,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            activeIcon: const Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile'),
        ],
      ),
    );
  }
}

class _ProductsTab extends StatefulWidget {
  const _ProductsTab();

  @override
  State<_ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<_ProductsTab> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'NOVA SHOPPING',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              onChanged: products.search,
              decoration: InputDecoration(
                hintText: 'Search products…',
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.lavenderDark),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon:
                            const Icon(Icons.close, color: AppColors.textMuted),
                        onPressed: () {
                          _searchController.clear();
                          products.search('');
                        },
                      ),
              ),
            ),
          ),
          if (products.status == LoadStatus.loaded)
            _CategoryChipRow(products: products),
          Expanded(child: _buildBody(products)),
        ],
      ),
    );
  }

  Widget _buildBody(ProductProvider products) {
    switch (products.status) {
      case LoadStatus.initial:
      case LoadStatus.loading:
        return const LoadingView(message: 'Loading products…');
      case LoadStatus.error:
        return ErrorView(
            message: products.errorMessage ?? 'Unknown error',
            onRetry: products.retry);
      case LoadStatus.loaded:
        final list = products.visibleProducts;
        if (list.isEmpty) {
          return EmptyView(
            message: products.searchQuery.isNotEmpty
                ? 'No products match "${products.searchQuery}"'
                : 'No products in this category',
            icon: Icons.search_off_rounded,
          );
        }
        return RefreshIndicator(
          color: AppColors.lavender,
          onRefresh: products.loadInitialData,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Responsive grid: more columns on wider screens (tablets).
              final crossAxisCount =
                  (constraints.maxWidth / 190).floor().clamp(2, 5);
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
          ),
        );
    }
  }
}

class _CategoryChipRow extends StatelessWidget {
  final ProductProvider products;
  const _CategoryChipRow({required this.products});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        children: [
          _chip(context,
              label: 'All',
              selected: products.selectedCategory == null,
              onTap: () => products.selectCategory(null)),
          ...products.categories.map(
            (c) => _chip(
              context,
              label: c,
              selected: products.selectedCategory == c,
              onTap: () => products.selectCategory(c),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context,
      {required String label,
      required bool selected,
      required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label[0].toUpperCase() + label.substring(1)),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
