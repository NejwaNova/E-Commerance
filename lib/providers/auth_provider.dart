import 'package:flutter/material.dart';
import '../data/models/user_model.dart';
import '../data/services/api_service.dart';
import '../data/services/storage_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Holds login/session state for the whole app.
/// The Fake Store API's /auth/login only returns a token (no user id),
/// so after logging in we fetch the full user list and match the
/// username to get a proper profile for the Profile screen.
class AuthProvider extends ChangeNotifier {
  final ApiService _api;
  final StorageService _storage;

  AuthProvider({ApiService? api, StorageService? storage})
      : _api = api ?? ApiService(),
        _storage = storage ?? StorageService();

  AuthStatus status = AuthStatus.unknown;
  bool isLoading = false;
  String? errorMessage;
  String? token;
  AppUser? currentUser;

  /// Call once on app start to restore a saved session.
  Future<void> tryAutoLogin() async {
    final session = await _storage.loadSession();
    if (session == null) {
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    token = session['token'] as String;
    try {
      currentUser = await _api.getUserById(session['userId'] as int);
      status = AuthStatus.authenticated;
    } catch (_) {
      // Token exists locally but profile fetch failed (e.g. offline).
      // Still let the user in - profile screen can retry later.
      status = AuthStatus.authenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final fetchedToken = await _api.login(username, password);

      // Find the matching user so we have profile data to show.
      final users = await _api.getUsers();
      final matched = users.firstWhere(
        (u) => u.username == username,
        orElse: () => users.first,
      );

      await _storage.saveSession(
        token: fetchedToken,
        username: username,
        userId: matched.id,
      );

      token = fetchedToken;
      currentUser = matched;
      status = AuthStatus.authenticated;
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('ApiException: ', '');
      isLoading = false;
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _storage.clearSession();
    token = null;
    currentUser = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
