class AppConstants {
  // App Info
  static const String appName = 'Sustainable Living Guide';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Live Green, Live Better';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String carbonDataCollection = 'carbon_data';
  static const String challengesCollection = 'challenges';
  static const String userChallengesCollection = 'user_challenges';
  static const String productsCollection = 'products';
  static const String recipesCollection = 'recipes';
  static const String activitiesCollection = 'activities';
  
  // Date Formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'MMM dd, yyyy hh:mm a';
  
  // Limits
  static const int maxNameLength = 50;
  static const int maxDescriptionLength = 500;
  static const int minPasswordLength = 6;
  
  // Pagination
  static const int pageSize = 20;
  static const int initialLoadSize = 10;
  
  // Carbon Calculation Values (kg CO2)
  static const double carPerKm = 0.12;
  static const double busPerKm = 0.05;
  static const double trainPerKm = 0.04;
  static const double electricityPerKwh = 0.5;
  static const double gasPerUnit = 2.0;
  static const double meatPerServing = 3.5;
  static const double dairyPerServing = 1.5;
  static const double vegetablePerServing = 0.5;
  static const double wastePerKg = 0.5;
  
  // Categories
  static const List<String> transportModes = [
    'Car',
    'Bus',
    'Train',
    'Bike',
    'Walk',
  ];
  
  static const List<String> productCategories = [
    'Reusable',
    'Organic',
    'Energy Efficient',
    'Zero Waste',
    'Recycled',
  ];
  
  static const List<String> challengeCategories = [
    'Waste Reduction',
    'Energy',
    'Food',
    'Transportation',
    'Shopping',
  ];
  
  static const List<String> recipCategories = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snacks',
    'Desserts',
  ];
  
  // Difficulty Levels
  static const List<String> difficultyLevels = [
    'Easy',
    'Medium',
    'Hard',
  ];
  
  // URLs
  static const String supportEmail = 'support@sustainableliving.com';
  static const String websiteUrl = 'https://www.sustainableliving.com';
  static const String privacyPolicyUrl = 'https://www.sustainableliving.com/privacy';
  static const String termsUrl = 'https://www.sustainableliving.com/terms';
  
  // Error Messages
  static const String networkError = 'Network error. Please check your connection.';
  static const String genericError = 'Something went wrong. Please try again.';
  static const String authError = 'Authentication failed. Please try again.';
  
  // Success Messages
  static const String loginSuccess = 'Welcome back!';
  static const String registerSuccess = 'Account created successfully!';
  static const String updateSuccess = 'Updated successfully!';
  static const String deleteSuccess = 'Deleted successfully!';
  
  // Animation Durations (milliseconds)
  static const int shortAnimationDuration = 200;
  static const int mediumAnimationDuration = 300;
  static const int longAnimationDuration = 500;
  
  // Local Storage Keys
  static const String keyTheme = 'theme_mode';
  static const String keyLanguage = 'language';
  static const String keyNotifications = 'notifications_enabled';
  static const String keyOnboardingShown = 'onboarding_shown';
  
  // Eco Score Ranges
  static const int ecoScoreExcellent = 80;
  static const int ecoScoreGood = 60;
  static const int ecoScoreFair = 40;
  
  // Achievement Points
  static const int firstActivityPoints = 10;
  static const int completeChallengePoints = 50;
  static const int weekStreakPoints = 30;
  static const int carbon100kgPoints = 100;
  
  // Placeholder Image URLs
  static const String placeholderImage = 'https://via.placeholder.com/300x300/2ECC71/FFFFFF?text=Image';
  static const String placeholderProfile = 'https://via.placeholder.com/150x150/3498DB/FFFFFF?text=User';
  
  // Default Values
  static const double defaultCarbonGoal = 100.0; // kg per month
  static const int defaultChallengesGoal = 5; // challenges per month
}

// App Routes
class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String carbonTracker = '/carbon-tracker';
  static const String products = '/products';
  static const String challenges = '/challenges';
  static const String profile = '/profile';
  static const String settings = '/settings';
}

// Status Enums
enum LoadingStatus {
  initial,
  loading,
  loaded,
  error,
}

enum ChallengeStatus {
  notStarted,
  active,
  completed,
  expired,
}

enum TransportMode {
  car,
  bus,
  train,
  bike,
  walk,
}

// Extension Methods
extension TransportModeExtension on TransportMode {
  String get displayName {
    switch (this) {
      case TransportMode.car:
        return 'Car';
      case TransportMode.bus:
        return 'Bus';
      case TransportMode.train:
        return 'Train';
      case TransportMode.bike:
        return 'Bike';
      case TransportMode.walk:
        return 'Walk';
    }
  }

  double get carbonPerKm {
    switch (this) {
      case TransportMode.car:
        return AppConstants.carPerKm;
      case TransportMode.bus:
        return AppConstants.busPerKm;
      case TransportMode.train:
        return AppConstants.trainPerKm;
      case TransportMode.bike:
      case TransportMode.walk:
        return 0.0;
    }
  }
}