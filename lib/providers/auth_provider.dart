import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/local_storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final LocalStorageService _storage = LocalStorageService();

  String? _token;
  UserModel? _user;
  bool _loading = false;

  String? get token => _token;
  UserModel? get user => _user;
  bool get loading => _loading;
  bool get isLoggedIn => _token != null;

  Future<void> loadSession() async {
    _token = await _storage.getToken();

    if (_token != null) {
      try {
        final result = await _authService.me(_token!);
        _user = UserModel.fromJson(result['data'] ?? result);
      } catch (_) {
        await logout();
      }
    }
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    _loading = true;
    notifyListeners();

    try {
      final result = await _authService.login(
        username: username,
        password: password,
      );

      if (result['success'] == true) {
        final token = result['data']?['token'] ?? result['token'];
        final userJson = result['data']?['user'] ?? result['user'];

        _token = token;
        _user = UserModel.fromJson(userJson);
        await _storage.saveToken(token);
      }

      return result;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refreshProfile() async {
    if (_token == null) return;
    final result = await _authService.profile(_token!);
    _user = UserModel.fromJson(result['data'] ?? result);
    notifyListeners();
  }

  Future<void> logout() async {
    if (_token != null) {
      try {
        await _authService.logout(_token!);
      } catch (_) {}
    }

    _token = null;
    _user = null;
    await _storage.clearToken();
    notifyListeners();
  }
}