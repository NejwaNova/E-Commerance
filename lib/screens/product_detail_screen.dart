import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../data/models/product_model.dart';
import '../data/services/api_service.dart';
import '../providers/cart_provider.dart';
import 'widgets/state_widgets.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _api = ApiService();
  late Future<Product> _future;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _future = _api.getProductById(widget.productId);
  }

  void _retry() {
    setState(() => _future = _api.getProductById(widget.productId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: FutureBuilder<Product>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView(message: 'Loading product…');
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: snapshot.error.toString().replaceFirst('ApiException: ', ''),
              onRetry: _retry,
            );
          }
          final product = snapshot.data!;
          return _buildContent(context, product);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, Product product) {
    final cart = context.watch<CartProvider>();

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 280,
                  color: AppColors.lavenderLight,
                  padding: const EdgeInsets.all(24),
                  child: Image.network(
                    product.image,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.image_not_supported_outlined, size: 64, color: AppColors.textMuted),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.lavenderLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          product.category.toUpperCase(),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.lavenderDark),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        product.title,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                          const SizedBox(width: 4),
                          Text('${product.rating}', style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(width: 4),
                          Text('(${product.ratingCount} reviews)', style: const TextStyle(color: AppColors.textMuted)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.lavenderDark),
                      ),
                      const SizedBox(height: 18),
                      const Text('Description', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textDark)),
                      const SizedBox(height: 6),
                      Text(
                        product.description,
                        style: const TextStyle(color: AppColors.textMuted, height: 1.5),
                      ),
                      if (cart.quantityOf(product.id) > 0) ...[
                        const SizedBox(height: 16),
                        Text(
                          '${cart.quantityOf(product.id)} already in your cart',
                          style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                _QuantitySelector(
                  quantity: _quantity,
                  onChanged: (q) => setState(() => _quantity = q),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.read<CartProvider>().addToCart(product, quantity: _quantity);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Added $_quantity × ${product.title} to cart'),
                          backgroundColor: AppColors.lavenderDark,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      setState(() => _quantity = 1);
                    },
                    icon: const Icon(Icons.add_shopping_cart_rounded),
                    label: const Text('Add to Cart'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  final int quantity;
  final ValueChanged<int> onChanged;
  const _QuantitySelector({required this.quantity, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.lavenderLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.remove, color: AppColors.lavenderDark),
            onPressed: quantity > 1 ? () => onChanged(quantity - 1) : null,
          ),
          Text('$quantity', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          IconButton(
            icon: const Icon(Icons.add, color: AppColors.lavenderDark),
            onPressed: () => onChanged(quantity + 1),
          ),
        ],
      ),
    );
  }
}
