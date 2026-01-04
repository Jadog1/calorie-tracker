import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

/// Provider class for managing authentication state
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  /// Current authenticated user
  User? get user => _user;

  /// Loading state indicator
  bool get isLoading => _isLoading;

  /// Error message, if any
  String? get errorMessage => _errorMessage;

  /// Whether a user is currently authenticated
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    // Listen to auth state changes
    _authService.authStateChanges.listen((User? user) {
      _user = user;
      notifyListeners();
    });

    // Initialize with current user
    _user = _authService.getCurrentUser();
  }

  /// Sign up a new user
  Future<void> signUp({required String email, required String password}) async {
    _setLoading(true);
    _clearError();

    try {
      _user = await _authService.signUp(email: email, password: password);
      notifyListeners();
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      _setLoading(false);
    }
  }

  /// Sign in an existing user
  Future<void> signIn({required String email, required String password}) async {
    _setLoading(true);
    _clearError();

    try {
      _user = await _authService.signIn(email: email, password: password);
      notifyListeners();
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      _setLoading(false);
    }
  }

  /// Sign out the current user
  Future<void> signOut() async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.signOut();
      _user = null;
      notifyListeners();
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      _setLoading(false);
    }
  }

  /// Clear any error messages
  void clearError() {
    _clearError();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
