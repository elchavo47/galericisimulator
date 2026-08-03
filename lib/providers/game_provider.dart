import 'package:flutter/material.dart';
import '../models/vehicle_model.dart';
import '../models/inspection_model.dart';
import '../services/api_service.dart';

class GameProvider extends ChangeNotifier {
  final ApiService api;

  GameProvider(this.api);

  List<VehicleModel> _myVehicles = [];
  List<VehicleModel> _marketVehicles = [];
  bool _loadingVehicles = false;
  bool _loadingMarket = false;
  String? _error;

  List<VehicleModel> get myVehicles => _myVehicles;
  List<VehicleModel> get marketVehicles => _marketVehicles;
  bool get loadingVehicles => _loadingVehicles;
  bool get loadingMarket => _loadingMarket;
  String? get error => _error;

  double get totalPortfolioValue =>
      _myVehicles.fold(0, (sum, v) => sum + v.currentValue);

  double get totalProfit =>
      _myVehicles.fold(0, (sum, v) => sum + v.profit);

  Future<void> fetchMyVehicles() async {
    _loadingVehicles = true;
    _error = null;
    notifyListeners();
    try {
      final res = await api.getMyVehicles();
      final list = (res as List).map((e) => VehicleModel.fromJson(e)).toList();
      _myVehicles = list;
    } catch (e) {
      _error = e.toString().replaceAll('ApiException: ', '');
    } finally {
      _loadingVehicles = false;
      notifyListeners();
    }
  }

  Future<void> fetchMarket() async {
    _loadingMarket = true;
    notifyListeners();
    try {
      final res = await api.getMarketListings();
      final list = (res as List).map((e) => VehicleModel.fromJson(e)).toList();
      _marketVehicles = list;
    } catch (e) {
      _error = e.toString().replaceAll('ApiException: ', '');
    } finally {
      _loadingMarket = false;
      notifyListeners();
    }
  }

  Future<({bool success, String? error})> buyVehicle(
      Map<String, dynamic> payload) async {
    try {
      await api.buyVehicle(payload);
      await fetchMyVehicles();
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: e.toString().replaceAll('ApiException: ', ''));
    }
  }

  Future<({bool success, String? error})> sellVehicle(
      int vehicleId, double price) async {
    try {
      await api.sellVehicle(vehicleId, price);
      await fetchMyVehicles();
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: e.toString().replaceAll('ApiException: ', ''));
    }
  }

  Future<({bool success, InspectionResult? result, String? error})>
      inspectVehicle(int vehicleId, InspectionType type) async {
    try {
      final typeStr = type == InspectionType.full ? 'full' : 'normal';
      final res = await api.inspectVehicle(vehicleId, typeStr);

      final inspection = res['inspection'] ?? res;
      final parts = <InspectionPart>[];
      if (inspection['details'] != null) {
        (inspection['details'] as Map).forEach((key, value) {
          parts.add(InspectionPart(
            name: key.toString(),
            status: value['problem']?.toString() ?? 'Sağlam',
            severity: _severityFromString(value['severity']?.toString()),
          ));
        });
      }

      final hidden = <String>[];
      if (inspection['hidden_issues'] != null) {
        final h = inspection['hidden_issues'];
        if (h is String) hidden.add(h);
        if (h is List) hidden.addAll(h.map((e) => e.toString()));
      }

      final result = InspectionResult(
        vehicleId: vehicleId,
        type: type,
        overallScore: inspection['overall_score'] ?? 50,
        parts: parts,
        hiddenIssues: hidden,
        date: DateTime.now(),
      );

      return (success: true, result: result, error: null);
    } catch (e) {
      return (
        success: false,
        result: null,
        error: e.toString().replaceAll('ApiException: ', '')
      );
    }
  }

  int _severityFromString(String? s) {
    switch (s) {
      case 'yüksek':
        return 3;
      case 'orta':
        return 2;
      case 'düşük':
        return 1;
      default:
        return 0;
    }
  }

  Future<({bool success, String? error})> upgradeGarage(int level) async {
    try {
      await api.upgradeGarage(level);
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: e.toString().replaceAll('ApiException: ', ''));
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
