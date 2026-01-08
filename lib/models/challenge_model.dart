class Challenge {
  final String id;
  final String title;
  final String description;
  final String category;
  final int durationDays;
  final int points;
  final double carbonImpact;
  final List<String> tasks;
  final String difficulty;
  final String imageUrl;
  
  Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.durationDays,
    required this.points,
    required this.carbonImpact,
    required this.tasks,
    required this.difficulty,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'durationDays': durationDays,
      'points': points,
      'carbonImpact': carbonImpact,
      'tasks': tasks,
      'difficulty': difficulty,
      'imageUrl': imageUrl,
    };
  }

  factory Challenge.fromMap(Map<String, dynamic> map) {
    return Challenge(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      durationDays: map['durationDays'] ?? 0,
      points: map['points'] ?? 0,
      carbonImpact: (map['carbonImpact'] ?? 0).toDouble(),
      tasks: List<String>.from(map['tasks'] ?? []),
      difficulty: map['difficulty'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
    );
  }
}

class UserChallenge {
  final String id;
  final String userId;
  final String challengeId;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isCompleted;
  final int progress;
  final List<String> completedTasks;

  UserChallenge({
    required this.id,
    required this.userId,
    required this.challengeId,
    required this.startDate,
    this.endDate,
    this.isCompleted = false,
    this.progress = 0,
    required this.completedTasks,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'challengeId': challengeId,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'isCompleted': isCompleted,
      'progress': progress,
      'completedTasks': completedTasks,
    };
  }

  factory UserChallenge.fromMap(Map<String, dynamic> map) {
    return UserChallenge(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      challengeId: map['challengeId'] ?? '',
      startDate: DateTime.parse(map['startDate']),
      endDate: map['endDate'] != null ? DateTime.parse(map['endDate']) : null,
      isCompleted: map['isCompleted'] ?? false,
      progress: map['progress'] ?? 0,
      completedTasks: List<String>.from(map['completedTasks'] ?? []),
    );
  }
}

// Sample Challenges
class SampleChallenges {
  static List<Challenge> get challenges => [
    Challenge(
      id: '1',
      title: 'Plastic-Free Week',
      description: 'Avoid single-use plastic for 7 days',
      category: 'Waste Reduction',
      durationDays: 7,
      points: 100,
      carbonImpact: 5.0,
      tasks: [
        'Use reusable shopping bags',
        'Bring your own water bottle',
        'Avoid plastic packaging',
        'Use metal/glass containers',
        'Say no to plastic straws',
        'Buy products in bulk',
        'Use reusable produce bags',
      ],
      difficulty: 'Medium',
      imageUrl: 'https://via.placeholder.com/400x200/E74C3C/FFFFFF?text=Plastic-Free',
    ),
    Challenge(
      id: '2',
      title: 'Meatless Monday',
      description: 'Go vegetarian every Monday for 4 weeks',
      category: 'Food',
      durationDays: 28,
      points: 150,
      carbonImpact: 15.0,
      tasks: [
        'Week 1: Try plant-based meals',
        'Week 2: Explore veggie recipes',
        'Week 3: Share meals with friends',
        'Week 4: Calculate carbon saved',
      ],
      difficulty: 'Easy',
      imageUrl: 'https://via.placeholder.com/400x200/2ECC71/FFFFFF?text=Meatless+Monday',
    ),
    Challenge(
      id: '3',
      title: 'Energy Saver Challenge',
      description: 'Reduce energy consumption by 20%',
      category: 'Energy',
      durationDays: 14,
      points: 120,
      carbonImpact: 10.0,
      tasks: [
        'Turn off unused lights',
        'Unplug devices when not in use',
        'Use energy-efficient appliances',
        'Adjust thermostat settings',
        'Use natural light during day',
        'Air dry clothes',
        'Take shorter showers',
      ],
      difficulty: 'Medium',
      imageUrl: 'https://via.placeholder.com/400x200/F39C12/FFFFFF?text=Energy+Saver',
    ),
    Challenge(
      id: '4',
      title: 'Zero Waste Weekend',
      description: 'Produce zero waste for 2 days',
      category: 'Waste Reduction',
      durationDays: 2,
      points: 80,
      carbonImpact: 3.0,
      tasks: [
        'Compost food scraps',
        'Use only reusable items',
        'Recycle properly',
        'Avoid disposable products',
      ],
      difficulty: 'Hard',
      imageUrl: 'https://via.placeholder.com/400x200/9B59B6/FFFFFF?text=Zero+Waste',
    ),
    Challenge(
      id: '5',
      title: 'Public Transport Month',
      description: 'Use public transport instead of car',
      category: 'Transportation',
      durationDays: 30,
      points: 200,
      carbonImpact: 25.0,
      tasks: [
        'Plan routes with public transport',
        'Walk or bike for short distances',
        'Carpool when possible',
        'Track miles saved',
      ],
      difficulty: 'Medium',
      imageUrl: 'https://via.placeholder.com/400x200/3498DB/FFFFFF?text=Public+Transport',
    ),
    Challenge(
      id: '6',
      title: 'Eco-Shopping Challenge',
      description: 'Buy only sustainable products',
      category: 'Shopping',
      durationDays: 21,
      points: 130,
      carbonImpact: 8.0,
      tasks: [
        'Research eco-friendly brands',
        'Check product certifications',
        'Buy local products',
        'Avoid fast fashion',
        'Choose quality over quantity',
      ],
      difficulty: 'Easy',
      imageUrl: 'https://via.placeholder.com/400x200/27AE60/FFFFFF?text=Eco+Shopping',
    ),
  ];
}