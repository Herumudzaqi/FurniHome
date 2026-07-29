import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  User? get currentUser => _authService.currentUser;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      await _authService.login(email, password);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _setLoading(true);
    try {
      await _authService.register(name, email, password);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    notifyListeners();
  }

  Future<bool> changePassword(String oldPassword, String newPassword) async {
    _setLoading(true);
    try {
      bool reauthenticated = await _authService.reauthenticate(oldPassword);
      if (!reauthenticated) {
        _errorMessage = 'Password lama salah.';
        _setLoading(false);
        return false;
      }
      
      await _authService.updatePassword(newPassword);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<String> getUserRole() async {
    final user = _authService.currentUser;
    if (user != null) {
      try {
        final profile = await FirestoreService().getUserProfile(user.uid);
        return profile?.role ?? 'user';
      } catch (e) {
        return 'user';
      }
    }
    return 'user';
  }
  
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
