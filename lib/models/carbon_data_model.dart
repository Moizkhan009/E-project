class CarbonData {
  final String id;
  final String userId;
  final DateTime date;
  final double transportationCarbon;
  final double energyCarbon;
  final double foodCarbon;
  final double wasteCarbon;
  final double totalCarbon;
  final Map<String, dynamic> activities;

  CarbonData({
    required this.id,
    required this.userId,
    required this.date,
    required this.transportationCarbon,
    required this.energyCarbon,
    required this.foodCarbon,
    required this.wasteCarbon,
    required this.totalCarbon,
    required this.activities,
  });

  // Calculate total carbon
  static double calculateTotal({
    required double transportation,
    required double energy,
    required double food,
    required double waste,
  }) {
    return transportation + energy + food + waste;
  }

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'date': date.toIso8601String(),
      'transportationCarbon': transportationCarbon,
      'energyCarbon': energyCarbon,
      'foodCarbon': foodCarbon,
      'wasteCarbon': wasteCarbon,
      'totalCarbon': totalCarbon,
      'activities': activities,
    };
  }

  // Create from Map
  factory CarbonData.fromMap(Map<String, dynamic> map) {
    return CarbonData(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      date: DateTime.parse(map['date']),
      transportationCarbon: (map['transportationCarbon'] ?? 0).toDouble(),
      energyCarbon: (map['energyCarbon'] ?? 0).toDouble(),
      foodCarbon: (map['foodCarbon'] ?? 0).toDouble(),
      wasteCarbon: (map['wasteCarbon'] ?? 0).toDouble(),
      totalCarbon: (map['totalCarbon'] ?? 0).toDouble(),
      activities: map['activities'] ?? {},
    );
  }

  // Copy with
  CarbonData copyWith({
    String? id,
    String? userId,
    DateTime? date,
    double? transportationCarbon,
    double? energyCarbon,
    double? foodCarbon,
    double? wasteCarbon,
    double? totalCarbon,
    Map<String, dynamic>? activities,
  }) {
    return CarbonData(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      transportationCarbon: transportationCarbon ?? this.transportationCarbon,
      energyCarbon: energyCarbon ?? this.energyCarbon,
      foodCarbon: foodCarbon ?? this.foodCarbon,
      wasteCarbon: wasteCarbon ?? this.wasteCarbon,
      totalCarbon: totalCarbon ?? this.totalCarbon,
      activities: activities ?? this.activities,
    );
  }
}

// Carbon calculation constants
class CarbonConstants {
  // Transportation (kg CO2 per km)
  static const double carPerKm = 0.12;
  static const double busPerKm = 0.05;
  static const double trainPerKm = 0.04;
  static const double bikePerKm = 0.0;
  static const double walkPerKm = 0.0;
  
  // Energy (kg CO2 per kWh)
  static const double electricityPerKwh = 0.5;
  static const double gasPerUnit = 2.0;
  
  // Food (kg CO2 per serving)
  static const double meatPerServing = 3.5;
  static const double dairyPerServing = 1.5;
  static const double vegetablePerServing = 0.5;
  static const double fruitPerServing = 0.3;
  
  // Waste (kg CO2 per kg)
  static const double wastePerKg = 0.5;
  static const double recyclingPerKg = 0.1;
}