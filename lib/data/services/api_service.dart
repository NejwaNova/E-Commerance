import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';

/// Thrown for any failed API call so the UI layer can show a friendly
/// message instead of a raw exception.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

/// Thin wrapper around every Fake Store API call the app needs.
/// Nothing else in the app should call `http` directly - this keeps
/// all networking logic in one testable place.
class ApiService {
  final http.Client _client;
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<dynamic> _get(String url) async {
    try {
      final response = await _client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      }
      throw ApiException('Server error (${response.statusCode})');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Could not connect. Check your internet connection.');
    }
  }

  // ---------- Products ----------

  Future<List<Product>> getProducts() async {
    final data = await _get(ApiConstants.products) as List;
    return data.map((e) => Product.fromJson(e)).toList();
  }

  Future<Product> getProductById(int id) async {
    final data = await _get(ApiConstants.productById(id));
    return Product.fromJson(data);
  }

  Future<List<String>> getCategories() async {
    final data = await _get(ApiConstants.categories) as List;
    return data.map((e) => e.toString()).toList();
  }

  Future<List<Product>> getProductsByCategory(String category) async {
    final data =
        await _get(ApiConstants.productsByCategory(category)) as List;
    return data.map((e) => Product.fromJson(e)).toList();
  }

  // ---------- Auth ----------

  /// Fake Store API's /auth/login only returns a token, no user data.
  /// Returns the token on success or throws ApiException on failure.
  ///
  /// Note: different deployments of this API have been observed to return
  /// either 200 or 201 on a successful login, so we treat the whole 2xx
  /// range as success rather than checking for exactly 200.
  Future<String> login(String username, String password) async {
    try {
      final response = await _client
          .post(
            Uri.parse(ApiConstants.login),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(const Duration(seconds: 15));

      final isSuccess = response.statusCode >= 200 && response.statusCode < 300;

      if (isSuccess) {
        final data = jsonDecode(response.body);
        final token = data is Map<String, dynamic> ? data['token'] as String? : null;
        if (token == null) throw ApiException('Invalid response from server.');
        return token;
      }

      // Surface whatever the server actually said, when it said anything -
      // much easier to debug than a generic "invalid credentials" message.
      String? serverMessage;
      try {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          serverMessage = (data['message'] ?? data['error']) as String?;
        }
      } catch (_) {
        // Response body wasn't JSON - ignore and fall back below.
      }

      if (response.statusCode == 401 || response.statusCode == 400) {
        throw ApiException(serverMessage ?? 'Invalid username or password.');
      }
      throw ApiException(serverMessage ?? 'Server error (${response.statusCode}). Please try again.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Could not connect. Check your internet connection.');
    }
  }

  // ---------- Users ----------

  Future<List<AppUser>> getUsers() async {
    final data = await _get(ApiConstants.users) as List;
    return data.map((e) => AppUser.fromJson(e)).toList();
  }

  Future<AppUser> getUserById(int id) async {
    final data = await _get(ApiConstants.userById(id));
    return AppUser.fromJson(data);
  }
}
