import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sustainable_living_guide/screens/about/about_screen.dart';
import 'package:sustainable_living_guide/screens/tips/tips_screen.dart';
import '../../constants/colors.dart';
import '../../constants/text_styles.dart';
import '../../services/firebase_service.dart';
import '../../models/user_model.dart';
import '../carbon_tracker/carbon_tracker_screen.dart';
import '../products/products_screen.dart';
import '../challenges/challenges_screen.dart';
import '../recipes/recipes_screen.dart';
import '../tips/tips_screen.dart';
import '../about/about_screen.dart';
import '../help_support/help_support_screen.dart';

class ModernHomeDashboard extends StatefulWidget {
  const ModernHomeDashboard({Key? key}) : super(key: key);

  @override
  State<ModernHomeDashboard> createState() => _ModernHomeDashboardState();
}

class _ModernHomeDashboardState extends State<ModernHomeDashboard> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  UserModel? currentUser;
  bool isLoading = true;
  
  // Stats
  double carbonSaved = 0.0;
  int challengesCompleted = 0;
  int totalPoints = 0;
  int ecoScore = 0;
  int activeDays = 0;
  
  // Stream subscriptions
  StreamSubscription? _userStreamSubscription;
  StreamSubscription? _carbonDataSubscription;
  StreamSubscription? _challengesSubscription;

  @override
  void initState() {
    super.initState();
    print('🚀 ModernHomeDashboard Started');
    _initializeData();
  }

  @override
  void dispose() {
    _userStreamSubscription?.cancel();
    _carbonDataSubscription?.cancel();
    _challengesSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initializeData() async {
    print('📥 Initializing dashboard data...');
    await _loadUserData();
    _setupRealtimeListeners();
  }

  Future<void> _loadUserData() async {
    try {
      print('👤 Loading user data...');
      final userId = FirebaseService.currentUserId;
      print('User ID: $userId');
      
      if (userId != null) {
        // Try multiple methods to get user data
        await _tryGetUserData(userId);
        await _calculateActiveDays();
        await _calculateTotalCarbon();
        await _calculateChallengesCompleted();
        await _syncUserStats();
      }
    } catch (e) {
      print('❌ Error loading user data: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
      _printCurrentState();
    }
  }

  Future<void> _tryGetUserData(String userId) async {
    try {
      // Method 1: Direct Firestore fetch
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      
      print('📄 User document exists: ${userDoc.exists}');
      
      if (userDoc.exists) {
        final userData = userDoc.data();
        print('📊 Raw user data: $userData');
        _updateUserDataFromMap(userData!);
      } else {
        print('⚠️ User document not found, creating default...');
        await _createDefaultUser(userId);
      }
    } catch (e) {
      print('❌ Error in tryGetUserData: $e');
    }
  }

  Future<void> _createDefaultUser(String userId) async {
    try {
      // Use FirebaseAuth to get current user info
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) return;
      
      final defaultUser = {
        'uid': userId,
        'name': firebaseUser.displayName ?? 'Eco Warrior',
        'email': firebaseUser.email ?? '',
        'profileImage': '',
        'carbonFootprint': 0.0,
        'challengesCompleted': 0,
        'totalPoints': 0,
        'ecoScore': 100,
        'createdAt': DateTime.now().toIso8601String(),
        'lastLoginAt': DateTime.now().toIso8601String(),
        'achievements': [],
        'settings': {},
      };
      
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .set(defaultUser);
      
      print('✅ Default user created');
      _updateUserDataFromMap(defaultUser);
    } catch (e) {
      print('❌ Error creating default user: $e');
    }
  }

  void _updateUserDataFromMap(Map<String, dynamic> userData) {
    try {
      print('🔄 Parsing user data...');
      
      // Parse with safe defaults
      final name = userData['name']?.toString() ?? 'Eco Warrior';
      final email = userData['email']?.toString() ?? '';
      final profileImage = userData['profileImage']?.toString();
      
      // Parse numbers safely
      double parseDouble(dynamic value) {
        if (value == null) return 0.0;
        if (value is num) return value.toDouble();
        if (value is String) {
          final parsed = double.tryParse(value);
          return parsed ?? 0.0;
        }
        return 0.0;
      }
      
      int parseInt(dynamic value) {
        if (value == null) return 0;
        if (value is num) return value.toInt();
        if (value is String) {
          final parsed = int.tryParse(value);
          return parsed ?? 0;
        }
        return 0;
      }
      
      final carbon = parseDouble(userData['carbonFootprint']);
      final challenges = parseInt(userData['challengesCompleted']);
      final points = parseInt(userData['totalPoints']);
      final score = parseInt(userData['ecoScore']);
      
      // Parse achievements
      List<String> achievements = [];
      if (userData['achievements'] is List) {
        achievements = List<String>.from(
          userData['achievements'].map((item) => item.toString())
        );
      }
      
      // Parse dates
      DateTime createdAt;
      try {
        createdAt = DateTime.parse(userData['createdAt'].toString());
      } catch (e) {
        createdAt = DateTime.now();
      }
      
      DateTime? lastLoginAt;
      try {
        if (userData['lastLoginAt'] != null) {
          lastLoginAt = DateTime.parse(userData['lastLoginAt'].toString());
        }
      } catch (e) {
        lastLoginAt = null;
      }
      
      // Update state
      if (mounted) {
        setState(() {
          currentUser = UserModel(
            uid: FirebaseService.currentUserId ?? userData['uid']?.toString() ?? '',
            name: name,
            email: email,
            profileImage: profileImage,
            carbonFootprint: carbon,
            challengesCompleted: challenges,
            totalPoints: points,
            ecoScore: score,
            createdAt: createdAt,
            lastLoginAt: lastLoginAt,
            achievements: achievements,
            settings: userData['settings'] ?? {},
          );
          carbonSaved = carbon;
          challengesCompleted = challenges;
          totalPoints = points;
          ecoScore = score;
        });
      }
      
      print('✅ User data updated successfully');
      print('   Name: $name');
      print('   Carbon: $carbon kg');
      print('   Challenges: $challenges');
      print('   Points: $points');
      print('   Eco Score: $score%');
      
    } catch (e) {
      print('❌ Error parsing user data: $e');
      print('Stack trace: ${e.toString()}');
    }
  }

  void _setupRealtimeListeners() {
    final userId = FirebaseService.currentUserId;
    if (userId == null) {
      print('⚠️ No user ID for realtime listeners');
      return;
    }
    
    print('🔔 Setting up realtime listeners...');
    
    // User data listener
    _userStreamSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .snapshots()
        .listen((snapshot) {
      print('👤 User data updated from stream');
      if (snapshot.exists) {
        _updateUserDataFromMap(snapshot.data()!);
      }
    }, onError: (error) {
      print('❌ User stream error: $error');
    });
    
    // Carbon data listener
    _carbonDataSubscription = FirebaseFirestore.instance
        .collection('carbon_data')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen((snapshot) {
      print('🌿 Carbon data updated: ${snapshot.docs.length} activities');
      _calculateTotalCarbonFromSnapshot(snapshot);
      _calculateActiveDaysFromSnapshot(snapshot);
    }, onError: (error) {
      print('❌ Carbon stream error: $error');
    });
    
    // Challenges listener
    _challengesSubscription = FirebaseFirestore.instance
        .collection('user_challenges')
        .where('userId', isEqualTo: userId)
        .where('isCompleted', isEqualTo: true)
        .snapshots()
        .listen((snapshot) {
      print('🏆 Challenges updated: ${snapshot.docs.length} completed');
      if (mounted) {
        setState(() {
          challengesCompleted = snapshot.docs.length;
        });
      }
    }, onError: (error) {
      print('❌ Challenges stream error: $error');
    });
  }

  Future<void> _calculateActiveDays() async {
    try {
      final userId = FirebaseService.currentUserId;
      if (userId == null) return;
      
      final snapshot = await FirebaseFirestore.instance
          .collection('carbon_data')
          .where('userId', isEqualTo: userId)
          .get();
      
      _calculateActiveDaysFromSnapshot(snapshot);
    } catch (e) {
      print('❌ Error calculating active days: $e');
    }
  }

  void _calculateActiveDaysFromSnapshot(QuerySnapshot snapshot) {
    try {
      final uniqueDates = <String>{};
      
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final dateStr = data['date'];
        
        if (dateStr != null) {
          try {
            final date = DateTime.parse(dateStr.toString());
            final dateKey = '${date.year}-${date.month}-${date.day}';
            uniqueDates.add(dateKey);
          } catch (e) {
            print('📅 Error parsing date: $e');
          }
        }
      }
      
      if (mounted) {
        setState(() {
          activeDays = uniqueDates.length;
        });
      }
      
      print('📅 Active days calculated: ${uniqueDates.length}');
    } catch (e) {
      print('❌ Error in calculateActiveDaysFromSnapshot: $e');
    }
  }

  Future<void> _calculateTotalCarbon() async {
    try {
      final userId = FirebaseService.currentUserId;
      if (userId == null) return;
      
      final snapshot = await FirebaseFirestore.instance
          .collection('carbon_data')
          .where('userId', isEqualTo: userId)
          .get();
      
      _calculateTotalCarbonFromSnapshot(snapshot);
    } catch (e) {
      print('❌ Error calculating total carbon: $e');
    }
  }

  void _calculateTotalCarbonFromSnapshot(QuerySnapshot snapshot) {
    try {
      double totalCarbon = 0.0;
      
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final carbon = data['totalCarbon'];
        if (carbon != null) {
          totalCarbon += (carbon is num ? carbon.toDouble() : double.tryParse(carbon.toString()) ?? 0.0);
        }
      }
      
      if (totalCarbon != carbonSaved) {
        if (mounted) {
          setState(() {
            carbonSaved = totalCarbon;
          });
        }
        print('🌿 Total carbon calculated: $totalCarbon kg');
        
        // Auto-update user document
        _updateUserCarbon(totalCarbon);
      }
    } catch (e) {
      print('❌ Error in calculateTotalCarbonFromSnapshot: $e');
    }
  }

  Future<void> _updateUserCarbon(double totalCarbon) async {
    try {
      final userId = FirebaseService.currentUserId;
      if (userId == null) return;
      
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .update({
            'carbonFootprint': totalCarbon,
            'lastCarbonUpdate': FieldValue.serverTimestamp(),
          });
      
      print('✅ Updated user carbon in Firestore: $totalCarbon kg');
    } catch (e) {
      print('❌ Error updating user carbon: $e');
    }
  }

  Future<void> _calculateChallengesCompleted() async {
    try {
      final userId = FirebaseService.currentUserId;
      if (userId == null) return;
      
      final snapshot = await FirebaseFirestore.instance
          .collection('user_challenges')
          .where('userId', isEqualTo: userId)
          .where('isCompleted', isEqualTo: true)
          .get();
      
      if (mounted) {
        setState(() {
          challengesCompleted = snapshot.docs.length;
        });
      }
      
      print('🏆 Challenges completed: ${snapshot.docs.length}');
    } catch (e) {
      print('❌ Error calculating challenges: $e');
    }
  }

  Future<void> _syncUserStats() async {
    try {
      final userId = FirebaseService.currentUserId;
      if (userId == null) return;
      
      print('🔄 Syncing user stats...');
      
      // Calculate points based on carbon saved
      final calculatedPoints = (carbonSaved * 10).toInt();
      
      // Calculate eco score (0-100)
      final calculatedEcoScore = carbonSaved > 0 
          ? (100 - (carbonSaved / 10).clamp(0, 100)).toInt()
          : 100;
      
      // Update user document
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .update({
            'carbonFootprint': carbonSaved,
            'challengesCompleted': challengesCompleted,
            'totalPoints': calculatedPoints,
            'ecoScore': calculatedEcoScore,
            'lastSync': FieldValue.serverTimestamp(),
          });
      
      // Update local state
      if (mounted) {
        setState(() {
          totalPoints = calculatedPoints;
          ecoScore = calculatedEcoScore;
        });
      }
      
      print('✅ User stats synced:');
      print('   Points: $calculatedPoints');
      print('   Eco Score: $calculatedEcoScore%');
      
    } catch (e) {
      print('❌ Error syncing user stats: $e');
    }
  }

  void _printCurrentState() {
    print('\n📊 ====== CURRENT DASHBOARD STATE ======');
    print('👤 User: ${currentUser?.name ?? "No user"}');
    print('📧 Email: ${currentUser?.email ?? ""}');
    print('🌿 Carbon Saved: $carbonSaved kg');
    print('🏆 Challenges Completed: $challengesCompleted');
    print('⭐ Total Points: $totalPoints');
    print('📈 Eco Score: $ecoScore%');
    print('📅 Active Days: $activeDays');
    print('=====================================\n');
  }

  Future<void> _refreshData() async {
    print('\n🔄 ====== MANUAL REFRESH ======');
    if (mounted) {
      setState(() => isLoading = true);
    }
    
    await _calculateTotalCarbon();
    await _calculateChallengesCompleted();
    await _calculateActiveDays();
    await _syncUserStats();
    
    if (mounted) {
      setState(() => isLoading = false);
    }
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Data refreshed successfully!'),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.primary,
      ),
    );
    
    _printCurrentState();
  }

  void _showUserStats() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Your Statistics'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStatRow('Name', currentUser?.name ?? 'User'),
                _buildStatRow('Email', currentUser?.email ?? ''),
                _buildStatRow('Carbon Saved', '${carbonSaved.toStringAsFixed(1)} kg'),
                _buildStatRow('Challenges Completed', '$challengesCompleted'),
                _buildStatRow('Total Points', '$totalPoints'),
                _buildStatRow('Eco Score', '$ecoScore%'),
                _buildStatRow('Active Days', '$activeDays'),
                const SizedBox(height: 16),
                const Text(
                  'How to improve:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text('• Add more carbon activities'),
                const Text('• Complete eco-challenges'),
                const Text('• Buy eco-friendly products'),
                const Text('• Share with friends'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _refreshData();
              },
              child: const Text('Refresh'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              const SizedBox(height: 20),
              Text(
                'Loading your eco-stats...',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Making the planet greener 🌱',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: _buildModernDrawer(),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.small(
            onPressed: _showUserStats,
            backgroundColor: AppColors.accent,
            child: const Icon(Icons.analytics),
            tooltip: 'View Stats',
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            onPressed: _refreshData,
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.refresh),
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: AppColors.primary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            _buildModernAppBar(),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  _buildWelcomeCard(),
                  _buildStatsGrid(),
                  _buildFeaturesSection(),
                  _buildRecentActivity(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      floating: false,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        background: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
          child: Stack(
            children: [
              Positioned(
                right: -50,
                top: -50,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
              Positioned(
                left: -30,
                bottom: -30,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.eco, // Leaf icon
                              size: 40,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome back! 👋',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  currentUser?.name ?? 'Eco Warrior',
                                  style: AppTextStyles.h3.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  currentUser?.email ?? '',
                                  style: AppTextStyles.caption.copyWith(
                                    color: Colors.white.withOpacity(0.8),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.refresh, color: Colors.white, size: 28),
                            onPressed: _refreshData,
                            tooltip: 'Refresh',
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: ecoScore / 100,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        color: Colors.white,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Eco Score: $ecoScore%',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${carbonSaved.toStringAsFixed(1)} kg CO₂ saved',
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.menu, color: Colors.white),
        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      actions: [
        IconButton(
          icon: Badge(
            label: const Text('3'),
            child: const Icon(Icons.notifications_outlined, color: Colors.white),
          ),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildModernDrawer() {
    return Drawer(
      backgroundColor: AppColors.surface,
      child: Column(
        children: [
          // Drawer Header
          Container(
            height: 220,
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
            ),
            child: SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.eco,
                      size: 40,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    currentUser?.name ?? 'Eco Warrior',
                    style: AppTextStyles.h4.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currentUser?.email ?? '',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Level ${(totalPoints / 100).floor() + 1}',
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Menu Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                // Main Sections
                _buildDrawerSection('MAIN'),
                _buildDrawerItem(
                  icon: Icons.home,
                  title: 'Home',
                  isActive: true,
                  onTap: () => Navigator.pop(context),
                ),
                _buildDrawerItem(
                  icon: Icons.eco,
                  title: 'Carbon Tracker',
                  subtitle: '${carbonSaved.toStringAsFixed(0)} kg',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CarbonTrackerScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.shopping_bag,
                  title: 'Eco Products',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProductsScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.emoji_events,
                  title: 'Challenges',
                  subtitle: '$challengesCompleted completed',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ChallengesScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.restaurant_menu,
                  title: 'Recipes',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RecipesScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.lightbulb_outline,
                  title: 'Tips & Tricks',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TipsScreen(),
                      ),
                    );
                  },
                ),
                
                // Support Section
                _buildDrawerSection('SUPPORT'),
                _buildDrawerItem(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HelpSupportScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.info_outline,
                  title: 'About App',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AboutScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.settings,
                  title: 'Settings',
                  onTap: () {
                    Navigator.pop(context);
                    _showSettingsDialog();
                  },
                ),
              ],
            ),
          ),

          // Logout Button - Fixed with proper navigation
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  // Close drawer first
                  Navigator.pop(context);
                  
                  // Show confirmation dialog
                  bool confirm = await showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Logout'),
                      content: const Text('Are you sure you want to logout?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Logout'),
                        ),
                      ],
                    ),
                  ) ?? false;
                  
                  if (confirm) {
                    await FirebaseService.signOut();
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/login',
                      (route) => false,
                    );
                  }
                },
                icon: const Icon(Icons.logout, size: 20),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildDrawerSection(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        title,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    String? subtitle,
    bool isActive = false,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary.withOpacity(0.1) : AppColors.gray100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: isActive ? AppColors.primary : AppColors.textSecondary,
          size: 22,
        ),
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primary,
              ),
            )
          : null,
      trailing: isActive ? null : const Icon(Icons.chevron_right, color: AppColors.gray400),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.darkGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowDark,
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.eco,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Impact',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${carbonSaved.toStringAsFixed(1)} kg CO₂ Saved',
                      style: AppTextStyles.h3.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildQuickStat('Days', '$activeDays', Icons.calendar_today),
                Container(width: 1, height: 40, color: Colors.white.withOpacity(0.2)),
                _buildQuickStat('Challenges', '$challengesCompleted', Icons.emoji_events),
                Container(width: 1, height: 40, color: Colors.white.withOpacity(0.2)),
                _buildQuickStat('Points', '$totalPoints', Icons.stars),
              ],
            ),
          ),
          if (currentUser?.achievements.isNotEmpty ?? false) ...[
            const SizedBox(height: 16),
            Text(
              'Recent Achievements',
              style: AppTextStyles.bodySmall.copyWith(
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: currentUser!.achievements
                    .take(3)
                    .map((achievement) => Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            achievement,
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickStat(String label, String value, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.h5.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.3,
        children: [
          _buildStatCard(
            'Carbon Saved',
            '${carbonSaved.toStringAsFixed(1)} kg',
            Icons.cloud_outlined,
            AppColors.primary,
          ),
          _buildStatCard(
            'Total Points',
            '$totalPoints',
            Icons.stars,
            AppColors.accentYellow,
          ),
          _buildStatCard(
            'Eco Score',
            '$ecoScore%',
            Icons.trending_up,
            AppColors.accent,
          ),
          _buildStatCard(
            'Challenges',
            '$challengesCompleted',
            Icons.emoji_events,
            AppColors.accentPurple,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withOpacity(0.7)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: Colors.white, size: 32),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTextStyles.h3.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesSection() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Access',
            style: AppTextStyles.h4.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              _buildFeatureCard(
                'Track Carbon',
                Icons.eco,
                AppColors.primary,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CarbonTrackerScreen(),
                    ),
                  );
                },
              ),
              _buildFeatureCard(
                'Eco Products',
                Icons.shopping_bag,
                AppColors.accent,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProductsScreen(),
                    ),
                  );
                },
              ),
              _buildFeatureCard(
                'Challenges',
                Icons.emoji_events,
                AppColors.accentPurple,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ChallengesScreen(),
                    ),
                  );
                },
              ),
              _buildFeatureCard(
                'My Stats',
                Icons.bar_chart,
                AppColors.accentYellow,
                _showUserStats,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('carbon_data')
          .where('userId', isEqualTo: FirebaseService.currentUserId)
          .orderBy('date', descending: true)
          .limit(3)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final activities = snapshot.data!.docs;

        if (activities.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.eco_outlined,
                    size: 48,
                    color: AppColors.gray400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No activities yet',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CarbonTrackerScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    child: const Text('Start Tracking'),
                  ),
                ],
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Activities',
                    style: AppTextStyles.h4.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CarbonTrackerScreen(),
                        ),
                      );
                    },
                    child: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...activities.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return _buildActivityItem(
                  data['totalCarbon']?.toString() ?? '0.0',
                  data['date'] != null
                      ? DateTime.parse(data['date'])
                      : DateTime.now(),
                  data['category']?.toString() ?? 'General',
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActivityItem(String carbon, DateTime date, String category) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.eco,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Carbon Saved',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${date.day}/${date.month}/${date.year} • $category',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$carbon kg',
            style: AppTextStyles.h5.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      )
    );
  }

  void _showComingSoonDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Coming Soon!'),
          content: const Text('This feature is under development and will be available soon.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Settings'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('App Settings', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildSettingItem('Notifications', Icons.notifications, true),
                _buildSettingItem('Dark Mode', Icons.dark_mode, false),
                _buildSettingItem('Auto-sync Data', Icons.sync, true),
                _buildSettingItem('Location Services', Icons.location_on, false),
                const SizedBox(height: 16),
                const Text('Account', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('Edit Profile'),
                  onTap: () {
                    Navigator.pop(context);
                    // Navigate to profile edit
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.security),
                  title: const Text('Privacy & Security'),
                  onTap: () {
                    Navigator.pop(context);
                    // Navigate to privacy
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSettingItem(String title, IconData icon, bool value) {
    return SwitchListTile(
      title: Text(title),
      secondary: Icon(icon),
      value: value,
      onChanged: (bool value) {
        // Handle setting change
      },
    );
  }
}