import 'package:flutter/material.dart';
import '../core/constants/admin_constants.dart';
import '../core/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool isLoading = false;
  String? error;

  Future<bool> login(String email, String password) async {
    try {
      isLoading = true;
      error = null;
      notifyListeners();

      // Admin email validation
      if (!adminEmails.contains(email)) {
        throw Exception('You are not authorized as admin');
      }

      await _authService.login(email, password);
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  bool get isLoggedIn => _authService.currentUser != null;

  Future<void> logout() async {
    await _authService.logout();
    notifyListeners();
  }
}
