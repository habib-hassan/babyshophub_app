import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  UserModel? _user;
  String? _token;

  UserModel? get user => _user;
  String? get token => _token;

  // ==========================================
  // REGISTER
  // ==========================================
  Future<void> register(String name, String email, String password, String confirmPassword) async {
    // Optional: You can check passwords before sending to API
    if (password != confirmPassword) {
      throw "Passwords do not match";
    }

    final response = await _authRepository.register(name, email, password, confirmPassword);

    if (response.containsKey("token")) {
      _token = response["token"];
      _user = UserModel.fromJson(response["user"]);

      await _saveToLocalStorage();
      notifyListeners();
    } else {
      throw response["message"] ?? "Registration failed";
    }
  }

  // ==========================================
  // LOGIN
  // ==========================================
  Future<void> login(String email, String password) async {
    final response = await _authRepository.login(email, password);

    if (response.containsKey("token")) {
      _token = response["token"];
      _user = UserModel.fromJson(response["user"]);

      await _saveToLocalStorage();
      notifyListeners();
    } else {
      throw response["message"] ?? "Login failed";
    }
  }

  // ==========================================
  // LOGOUT
  // ==========================================
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    _token = null;
    _user = null;

    notifyListeners();
  }

  // ==========================================
  // SAVE SESSION
  // ==========================================
  Future<void> _saveToLocalStorage() async {
    final prefs = await SharedPreferences.getInstance();

    if (_token != null) prefs.setString("token", _token!);
    if (_user != null) prefs.setString("user", jsonEncode(_user!.toJson()));
  }

  // ==========================================
  // LOAD SESSION
  // ==========================================
  Future<void> loadUserFromLocalStorage() async {
    final prefs = await SharedPreferences.getInstance();

    final savedToken = prefs.getString("token");
    final savedUser = prefs.getString("user");

    if (savedToken != null && savedUser != null) {
      _token = savedToken;
      _user = UserModel.fromJson(jsonDecode(savedUser));
    }

    notifyListeners();
  }
}
