/// All Fake Store API endpoints live here so nothing else in the app
/// hardcodes a URL string. If the API ever changes, this is the only
/// file that needs to change.
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://fakestoreapi.com';

  static const String products = '$baseUrl/products';
  static const String categories = '$baseUrl/products/categories';
  static String productsByCategory(String category) =>
      '$baseUrl/products/category/$category';
  static String productById(int id) => '$baseUrl/products/$id';

  static const String login = '$baseUrl/auth/login';
  static const String users = '$baseUrl/users';
  static String userById(int id) => '$baseUrl/users/$id';
}
