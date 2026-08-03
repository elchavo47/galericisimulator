class UserModel {
  final int id;
  final String username;
  final String email;
  double balance;
  int garageLevel;
  int totalSoldVehicles;
  double reputationScore;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.balance,
    required this.garageLevel,
    required this.totalSoldVehicles,
    required this.reputationScore,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      balance: (json['balance'] ?? 0).toDouble(),
      garageLevel: json['garage_level'] ?? 0,
      totalSoldVehicles: json['total_sold_vehicles'] ?? 0,
      reputationScore: (json['reputation_score'] ?? 50).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'balance': balance,
      'garage_level': garageLevel,
      'total_sold_vehicles': totalSoldVehicles,
      'reputation_score': reputationScore,
    };
  }

  int get vehicleLimit {
    const limits = {0: 3, 1: 15, 2: 25, 3: 40};
    return limits[garageLevel] ?? 3;
  }

  bool get hasGarage => garageLevel > 0;
}
