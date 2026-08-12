import 'package:flutter/material.dart';
import '../data/models/product_model.dart';
import '../data/services/api_service.dart';

enum LoadStatus { initial, loading, loaded, error }

/// Owns the product catalog: all products, categories, the active
/// category filter and the active search query. `visibleProducts`
/// is the single source of truth the UI renders from.
class ProductProvider extends ChangeNotifier {
  final ApiService _api;
  ProductProvider({ApiService? api}) : _api = api ?? ApiService();

  LoadStatus status = LoadStatus.initial;
  String? errorMessage;

  List<Product> _allProducts = [];
  List<String> categories = [];

  String? selectedCategory; // null = "all categories"
  String searchQuery = '';

  List<Product> get visibleProducts {
    var list = _allProducts;
    if (selectedCategory != null) {
      list = list.where((p) => p.category == selectedCategory).toList();
    }
    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list.where((p) => p.title.toLowerCase().contains(q)).toList();
    }
    return list;
  }

  Future<void> loadInitialData() async {
    status = LoadStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _api.getProducts(),
        _api.getCategories(),
      ]);
      _allProducts = results[0] as List<Product>;
      categories = results[1] as List<String>;
      status = LoadStatus.loaded;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('ApiException: ', '');
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  void selectCategory(String? category) {
    selectedCategory = category;
    notifyListeners();
  }

  void search(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    selectedCategory = null;
    searchQuery = '';
    notifyListeners();
  }

  Future<void> retry() => loadInitialData();
}
