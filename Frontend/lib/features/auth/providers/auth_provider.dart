import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../../../core/services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();

  UserModel? _user;

  bool _isLoading = false;
  bool _isAuthenticated = false;

  String? _error;

  UserModel? get user => _user;

  bool get isLoading => _isLoading;

  bool get isAuthenticated => _isAuthenticated;

  String? get error => _error;

  Future<bool> login({
    required String email,
    required String password,
    String? role,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _repository.login(
        email: email,
        password: password,
        role: role,
      );

      final token = response['token']?.toString();

      if (token == null || token.isEmpty) {
        throw Exception(
          'Login successful but token was not received',
        );
      }

      await StorageService.saveToken(token);

      final userData = response['user'];

      if (userData is Map<String, dynamic>) {
        _user = UserModel.fromJson(userData);

        await StorageService.saveUser(
          jsonEncode(_user!.toJson()),
        );
      }

      _isAuthenticated = true;

      _setLoading(false);

      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');

      _isAuthenticated = false;

      _setLoading(false);

      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String phone = '',
    String schoolName = '',
    String className = '',
    String rollNumber = '',
    String academicYear = '',
  }) async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _repository.register(
        name: name,
        email: email,
        password: password,
        role: role,
        phone: phone,
        schoolName: schoolName,
        className: className,
        rollNumber: rollNumber,
        academicYear: academicYear,
      );

      final token = response['token']?.toString();

      if (token != null && token.isNotEmpty) {
        await StorageService.saveToken(token);
      }

      final userData = response['user'];

      if (userData is Map<String, dynamic>) {
        _user = UserModel.fromJson(userData);

        await StorageService.saveUser(
          jsonEncode(_user!.toJson()),
        );
      }

      _isAuthenticated = token != null;

      _setLoading(false);

      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');

      _setLoading(false);

      return false;
    }
  }

  Future<void> checkAuth() async {
    _setLoading(true);

    try {
      final token = await StorageService.getToken();

      if (token == null || token.isEmpty) {
        _isAuthenticated = false;
        _setLoading(false);
        return;
      }

      final savedUser = await StorageService.getUser();

      if (savedUser != null) {
        final decoded = jsonDecode(savedUser);

        _user = UserModel.fromJson(
          Map<String, dynamic>.from(decoded),
        );

        _isAuthenticated = true;
      } else {
        final response = await _repository.getCurrentUser();

        final userData = response['user'];

        if (userData is Map<String, dynamic>) {
          _user = UserModel.fromJson(userData);

          await StorageService.saveUser(
            jsonEncode(_user!.toJson()),
          );

          _isAuthenticated = true;
        }
      }
    } catch (_) {
      await logout();
    }

    _setLoading(false);
  }

  Future<void> logout() async {
    await StorageService.clear();

    _user = null;
    _isAuthenticated = false;
    _error = null;

    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
