class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? profileImage;
  final double carbonFootprint;
  final int challengesCompleted;
  final int totalPoints;
  final int ecoScore;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final List<String> achievements;
  final Map<String, dynamic> settings;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.profileImage,
    this.carbonFootprint = 0.0,
    this.challengesCompleted = 0,
    this.totalPoints = 0,
    this.ecoScore = 0,
    required this.createdAt,
    this.lastLoginAt,
    this.achievements = const [],
    this.settings = const {},
  });

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'profileImage': profileImage ?? '',
      'carbonFootprint': carbonFootprint,
      'challengesCompleted': challengesCompleted,
      'totalPoints': totalPoints,
      'ecoScore': ecoScore,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'achievements': achievements,
      'settings': settings,
    };
  }

  // Create from Map
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      profileImage: map['profileImage'],
      carbonFootprint: (map['carbonFootprint'] ?? 0).toDouble(),
      challengesCompleted: map['challengesCompleted'] ?? 0,
      totalPoints: map['totalPoints'] ?? 0,
      ecoScore: map['ecoScore'] ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      lastLoginAt: map['lastLoginAt'] != null
          ? DateTime.parse(map['lastLoginAt'])
          : null,
      achievements: map['achievements'] != null
          ? List<String>.from(map['achievements'])
          : [],
      settings: map['settings'] ?? {},
    );
  }

  // Copy with
  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? profileImage,
    double? carbonFootprint,
    int? challengesCompleted,
    int? totalPoints,
    int? ecoScore,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    List<String>? achievements,
    Map<String, dynamic>? settings,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      carbonFootprint: carbonFootprint ?? this.carbonFootprint,
      challengesCompleted: challengesCompleted ?? this.challengesCompleted,
      totalPoints: totalPoints ?? this.totalPoints,
      ecoScore: ecoScore ?? this.ecoScore,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      achievements: achievements ?? this.achievements,
      settings: settings ?? this.settings,
    );
  }

  // To JSON
  String toJson() {
    return '{'
        '"uid": "$uid",'
        '"name": "$name",'
        '"email": "$email",'
        '"carbonFootprint": $carbonFootprint,'
        '"challengesCompleted": $challengesCompleted,'
        '"totalPoints": $totalPoints,'
        '"ecoScore": $ecoScore'
        '}';
  }
}

// User Statistics
class UserStatistics {
  final double totalCarbonSaved;
  final double averageDailyCarbon;
  final int activeDays;
  final int totalActivities;
  final Map<String, double> categoryBreakdown;

  UserStatistics({
    required this.totalCarbonSaved,
    required this.averageDailyCarbon,
    required this.activeDays,
    required this.totalActivities,
    required this.categoryBreakdown,
  });

  Map<String, dynamic> toMap() {
    return {
      'totalCarbonSaved': totalCarbonSaved,
      'averageDailyCarbon': averageDailyCarbon,
      'activeDays': activeDays,
      'totalActivities': totalActivities,
      'categoryBreakdown': categoryBreakdown,
    };
  }

  factory UserStatistics.fromMap(Map<String, dynamic> map) {
    return UserStatistics(
      totalCarbonSaved: (map['totalCarbonSaved'] ?? 0).toDouble(),
      averageDailyCarbon: (map['averageDailyCarbon'] ?? 0).toDouble(),
      activeDays: map['activeDays'] ?? 0,
      totalActivities: map['totalActivities'] ?? 0,
      categoryBreakdown:
          Map<String, double>.from(map['categoryBreakdown'] ?? {}),
    );
  }
}

// Achievement
class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int points;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.points,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'points': points,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
    };
  }

  factory Achievement.fromMap(Map<String, dynamic> map) {
    return Achievement(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      icon: map['icon'] ?? '',
      points: map['points'] ?? 0,
      isUnlocked: map['isUnlocked'] ?? false,
      unlockedAt: map['unlockedAt'] != null
          ? DateTime.parse(map['unlockedAt'])
          : null,
    );
  }
}

// Sample Achievements
class SampleAchievements {
  static List<Achievement> get achievements => [
    Achievement(
      id: '1',
      title: 'First Step',
      description: 'Complete your first carbon tracking activity',
      icon: '🌱',
      points: 10,
    ),
    Achievement(
      id: '2',
      title: 'Eco Warrior',
      description: 'Complete 5 challenges',
      icon: '⚔️',
      points: 50,
    ),
    Achievement(
      id: '3',
      title: 'Carbon Saver',
      description: 'Save 100kg of CO2',
      icon: '💚',
      points: 100,
    ),
    Achievement(
      id: '4',
      title: 'Week Streak',
      description: 'Track activities for 7 consecutive days',
      icon: '🔥',
      points: 30,
    ),
    Achievement(
      id: '5',
      title: 'Product Explorer',
      description: 'View 20 eco-friendly products',
      icon: '🛍️',
      points: 20,
    ),
  ];
}