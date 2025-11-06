import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_profile.dart';

class SignUpViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  // --- STATE FOR SOCIAL LOGIN ---
  bool _isLoading = false;
  String? _lastLoggedInUserName;

  // --- STATE FOR EMAIL/PASSWORD FORM ---
  String _email = '';
  String? _emailError;
  String _password = '';
  String? _passwordError;

  // --- GETTERS ---
  bool get isLoading => _isLoading;
  String? get lastLoggedInUserName => _lastLoggedInUserName;
  String? get emailError => _emailError;
  String? get passwordError => _passwordError;
  bool get isFormValid =>
      _emailError == null &&
      _passwordError == null &&
      _email.isNotEmpty &&
      _password.isNotEmpty;

  // --- METHODS ---
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // --- Social Login Flow ---
  Future<bool> performSocialLogin(
      Future<UserProfile?> Function() loginMethod) async {
    _setLoading(true);
    final userProfile = await loginMethod();
    if (userProfile == null) {
      _setLoading(false);
      return false;
    }
    final bool backendSuccess =
        await _authService.sendProfileToBackend(userProfile);
    if (backendSuccess) {
      _lastLoggedInUserName = userProfile.name;
    }
    _setLoading(false);
    return backendSuccess;
  }

  // --- Email/Password Form Flow ---
  void setEmail(String value) {
    _email = value;
    if (_email.isEmpty) {
      _emailError = 'Email is required';
    } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(_email)) {
      _emailError = 'Please enter a valid email address';
    } else {
      _emailError = null;
    }
    notifyListeners();
  }

  void setPassword(String value) {
    _password = value;
    if (_password.isEmpty) {
      _passwordError = 'Password is required';
    } else if (_password.length < 8) {
      _passwordError = 'Password must be at least 8 characters long';
    } else {
      _passwordError = null;
    }
    notifyListeners();
  }

  // SIMULATED: This would send the email/password to your backend
  Future<bool> createAccountWithEmail() async {
    if (!isFormValid) return false;
    _setLoading(true);
    print("Simulating account creation for: $_email");
    await Future.delayed(const Duration(seconds: 2));
    // In a real app, you would make an HTTP call to your backend here.
    _lastLoggedInUserName = _email; // For demonstration
    _setLoading(false);
    return true; // Simulate success
  }
}
