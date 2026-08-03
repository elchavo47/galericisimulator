import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier with WidgetsBindingObserver {
  final ApiService _api = ApiService();
  UserModel? _user;
  String? _token;
  AuthStatus _status = AuthStatus.unknown;
  bool _loading = false;
  bool _refreshing = false;
  String? _errorMessage;
  bool _serverReachable = true;
  DateTime? _lastRefresh;

  AuthProvider() { WidgetsBinding.instance.addObserver(this); }
  UserModel? get user => _user;
  String? get token => _token;
  AuthStatus get status => _status;
  bool get loading => _loading;
  bool get refreshing => _refreshing;
  String? get errorMessage => _errorMessage;
  bool get serverReachable => _serverReachable;
  ApiService get api => _api;

  Future<void> bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(AppConstants.keyToken);
    final savedUser = prefs.getString(AppConstants.keyUser);
    if (savedToken == null) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    _token = savedToken;
    _api.setToken(savedToken);
    if (savedUser != null) {
      try { _user = UserModel.fromJson(jsonDecode(savedUser)); } catch (_) {}
    }
    _status = AuthStatus.authenticated;
    notifyListeners();
    _serverReachable = await _api.pingServer();
    await refreshProfile(force: true, silent: true);
  }

  Future<bool> register(String username, String email, String password) async => _authenticate(() => _api.register(username, email, password));
  Future<bool> login(String email, String password) async => _authenticate(() => _api.login(email, password));

  Future<bool> _authenticate(Future<dynamic> Function() request) async {
    _setLoading(true);
    try {
      final res = await request();
      await _persistSession(res['token'].toString(), Map<String, dynamic>.from(res['user']));
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('ApiException: ', '');
      return false;
    } finally { _setLoading(false); }
  }

  Future<void> refreshProfile({bool force = false, bool silent = false}) async {
    if (_token == null || _refreshing) return;
    if (!force && _lastRefresh != null && DateTime.now().difference(_lastRefresh!) < const Duration(seconds: 20)) return;
    _refreshing = true;
    if (!silent) notifyListeners();
    try {
      final res = await _api.getCurrentUser();
      final raw = res is Map && res['user'] is Map ? res['user'] : res;
      if (raw is Map) {
        _user = UserModel.fromJson(Map<String, dynamic>.from(raw));
        _lastRefresh = DateTime.now();
        await _saveUser();
      }
    } catch (e) {
      if (!silent) _errorMessage = e.toString();
    } finally {
      _refreshing = false;
      notifyListeners();
    }
  }

  Future<void> setAvatar(String avatarId) async {
    if (_user == null) return;
    final old = _user!;
    _user = old.copyWith(avatarId: avatarId);
    notifyListeners();
    try {
      final res = await _api.updateAvatar(avatarId);
      if (res is Map && res['user'] is Map) _user = UserModel.fromJson(Map<String, dynamic>.from(res['user']));
      await _saveUser();
    } catch (_) {
      _user = old;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> _persistSession(String token, Map<String, dynamic> userJson) async {
    _token = token; _api.setToken(token); _user = UserModel.fromJson(userJson);
    _status = AuthStatus.authenticated; _errorMessage = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyToken, token);
    await _saveUser();
    notifyListeners();
  }

  Future<void> _saveUser() async {
    if (_user == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyUser, jsonEncode(_user!.toJson()));
  }

  Future<void> updateLocalUser(UserModel updated) async { _user = updated; await _saveUser(); notifyListeners(); }
  Future<void> logout() async {
    _token = null; _user = null; _status = AuthStatus.unauthenticated; _api.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyToken); await prefs.remove(AppConstants.keyUser); notifyListeners();
  }
  void clearError() { _errorMessage = null; notifyListeners(); }
  void _setLoading(bool value) { _loading = value; notifyListeners(); }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _status == AuthStatus.authenticated) refreshProfile(force: true, silent: true);
  }
  @override
  void dispose() { WidgetsBinding.instance.removeObserver(this); super.dispose(); }
}
