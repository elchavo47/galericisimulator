class UserModel {
  final int id;
  final String username;
  final String email;
  final String avatarId;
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
    this.avatarId = 'dealer_01',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: _asInt(json['id']),
        username: (json['username'] ?? '').toString(),
        email: (json['email'] ?? '').toString(),
        balance: _asDouble(json['balance']),
        garageLevel: _asInt(json['garage_level'] ?? json['garageLevel']),
        totalSoldVehicles: _asInt(json['total_sold_vehicles'] ?? json['totalSoldVehicles']),
        reputationScore: _asDouble(json['reputation_score'] ?? json['reputationScore'] ?? 50),
        avatarId: (json['avatar_id'] ?? json['avatarId'] ?? 'dealer_01').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'balance': balance,
        'garage_level': garageLevel,
        'total_sold_vehicles': totalSoldVehicles,
        'reputation_score': reputationScore,
        'avatar_id': avatarId,
      };

  UserModel copyWith({String? avatarId}) => UserModel(
        id: id,
        username: username,
        email: email,
        balance: balance,
        garageLevel: garageLevel,
        totalSoldVehicles: totalSoldVehicles,
        reputationScore: reputationScore,
        avatarId: avatarId ?? this.avatarId,
      );

  int get vehicleLimit => const {0: 3, 1: 15, 2: 25, 3: 40}[garageLevel] ?? 3;
  bool get hasGarage => garageLevel > 0;

  static int _asInt(dynamic value) => value is num ? value.toInt() : int.tryParse('$value') ?? 0;
  static double _asDouble(dynamic value) => value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
}
