import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  UserModel? _user;
  String? _token;
  AuthStatus _status = AuthStatus.unknown;
  bool _loading = false;
  String? _errorMessage;
  bool _serverReachable = true;

  UserModel? get user => _user;
  String? get token => _token;
  AuthStatus get status => _status;
  bool get loading => _loading;
  String? get errorMessage => _errorMessage;
  bool get serverReachable => _serverReachable;
  ApiService get api => _api;

  Future<void> bootstrap() async {
    _serverReachable = await _api.pingServer();

    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(AppConstants.keyToken);
    final savedUser = prefs.getString(AppConstants.keyUser);

    if (savedToken != null && savedUser != null) {
      _token = savedToken;
      _api.setToken(savedToken);
      _user = UserModel.fromJson(jsonDecode(savedUser));
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> register(String username, String email, String password) async {
    _setLoading(true);
    try {
      final res = await _api.register(username, email, password);
      await _persistSession(res['token'], res['user']);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('ApiException: ', '');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      final res = await _api.login(email, password);
      await _persistSession(res['token'], res['user']);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('ApiException: ', '');
      _setLoading(false);
      return false;
    }
  }

  Future<void> _persistSession(String token, Map<String, dynamic> userJson) async {
    _token = token;
    _api.setToken(token);
    _user = UserModel.fromJson(userJson);
    _status = AuthStatus.authenticated;
    _errorMessage = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyToken, token);
    await prefs.setString(AppConstants.keyUser, jsonEncode(userJson));
    notifyListeners();
  }

  Future<void> updateLocalUser(UserModel updated) async {
    _user = updated;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyUser, jsonEncode(updated.toJson()));
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    _status = AuthStatus.unauthenticated;
    _api.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyToken);
    await prefs.remove(AppConstants.keyUser);
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }
}
