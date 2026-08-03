enum VehicleStatus { owned, selling, sold }

VehicleStatus statusFromString(String s) {
  switch (s) {
    case 'selling':
      return VehicleStatus.selling;
    case 'sold':
      return VehicleStatus.sold;
    default:
      return VehicleStatus.owned;
  }
}

class VehicleModel {
  final int id;
  final int ownerId;
  final String brand;
  final String model;
  final int year;
  final double purchasePrice;
  double currentValue;
  final int mileage;
  final String color;
  final String fuelType;
  final String transmission;
  int conditionScore;
  VehicleStatus status;
  final String? imageUrl;

  // Ekspertiz bilgisi (client-side, satın alırken bilinen)
  bool hasNormalInspection;
  bool hasFullInspection;
  List<String> knownIssues;
  List<String> hiddenIssues; // sadece full ekspertizde ortaya çıkar

  VehicleModel({
    required this.id,
    required this.ownerId,
    required this.brand,
    required this.model,
    required this.year,
    required this.purchasePrice,
    required this.currentValue,
    required this.mileage,
    required this.color,
    required this.fuelType,
    required this.transmission,
    required this.conditionScore,
    required this.status,
    this.imageUrl,
    this.hasNormalInspection = false,
    this.hasFullInspection = false,
    List<String>? knownIssues,
    List<String>? hiddenIssues,
  })  : knownIssues = knownIssues ?? [],
        hiddenIssues = hiddenIssues ?? [];

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'],
      ownerId: json['owner_id'],
      brand: json['brand'],
      model: json['model'],
      year: json['year'],
      purchasePrice: (json['purchase_price'] ?? 0).toDouble(),
      currentValue: (json['current_value'] ?? 0).toDouble(),
      mileage: json['mileage'] ?? 0,
      color: json['color'] ?? 'Beyaz',
      fuelType: json['fuel_type'] ?? 'benzin',
      transmission: json['transmission'] ?? 'manuel',
      conditionScore: json['condition_score'] ?? 50,
      status: statusFromString(json['status'] ?? 'owned'),
      imageUrl: json['image_url'],
    );
  }

  String get fullName => "$brand $model";

  double get profit => currentValue - purchasePrice;
  double get profitPercent =>
      purchasePrice == 0 ? 0 : (profit / purchasePrice) * 100;
}
