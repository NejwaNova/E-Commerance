import 'package:flutter/material.dart';
import '../data/models/cart_item_model.dart';
import '../data/models/product_model.dart';
import '../data/services/storage_service.dart';

/// Owns the shopping cart. Every mutation immediately persists to
/// local storage so the cart survives an app restart.
class CartProvider extends ChangeNotifier {
  final StorageService _storage;
  CartProvider({StorageService? storage}) : _storage = storage ?? StorageService();

  // Keyed by product id for O(1) lookups when adding/incrementing.
  final Map<int, CartItem> _items = {};
  bool isLoaded = false;

  List<CartItem> get items => _items.values.toList();
  int get totalItemCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice =>
      _items.values.fold(0.0, (sum, item) => sum + item.subtotal);
  bool get isEmpty => _items.isEmpty;

  Future<void> loadCart() async {
    final saved = await _storage.loadCart();
    _items.clear();
    for (final item in saved) {
      _items[item.product.id] = item;
    }
    isLoaded = true;
    notifyListeners();
  }

  Future<void> _persist() => _storage.saveCart(_items.values.toList());

  void addToCart(Product product, {int quantity = 1}) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += quantity;
    } else {
      _items[product.id] = CartItem(product: product, quantity: quantity);
    }
    _persist();
    notifyListeners();
  }

  void increment(int productId) {
    final item = _items[productId];
    if (item == null) return;
    item.quantity++;
    _persist();
    notifyListeners();
  }

  void decrement(int productId) {
    final item = _items[productId];
    if (item == null) return;
    if (item.quantity <= 1) {
      _items.remove(productId);
    } else {
      item.quantity--;
    }
    _persist();
    notifyListeners();
  }

  void removeFromCart(int productId) {
    _items.remove(productId);
    _persist();
    notifyListeners();
  }

  int quantityOf(int productId) => _items[productId]?.quantity ?? 0;

  void clearCart() {
    _items.clear();
    _persist();
    notifyListeners();
  }
}
