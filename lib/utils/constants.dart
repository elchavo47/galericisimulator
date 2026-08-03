class AppConstants {
  // === SUNUCU AYARLARI ===
  // Backend domain: glockios.space
  static const String domain = "glockios.space";
  static const String baseUrl = "https://glockios.space/api";

  static const String appName = "OTOCEP : Sim";

  // Oyun ayarları
  static const double startingBalance = 1000000;
  static const double garageOpenCost = 10000000;

  static const double normalInspectionCost = 5000;
  static const double fullInspectionCost = 15000;

  static const Map<int, int> garageLevelLimits = {
    0: 3,
    1: 15,
    2: 25,
    3: 40,
  };

  static const Map<int, double> garageLevelCosts = {
    1: 10000000,
    2: 25000000,
    3: 50000000,
  };

  // SharedPreferences keys
  static const String keyToken = "auth_token";
  static const String keyUser = "auth_user";
}
