import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../constants/colors.dart';
import '../../constants/text_styles.dart';
import '../../models/challenge_model.dart';
import '../../services/firebase_service.dart';

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({Key? key}) : super(key: key);

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Challenge> allChallenges = SampleChallenges.challenges;
  List<UserChallenge> activeChallenges = [];
  List<UserChallenge> completedChallenges = [];
  int totalPoints = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadUserChallenges();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadUserChallenges() async {
    try {
      final userId = FirebaseService.currentUserId;
      
      // Load active challenges
      final activeSnapshot = await FirebaseService.firestore
          .collection('user_challenges')
          .where('userId', isEqualTo: userId)
          .where('isCompleted', isEqualTo: false)
          .get();
      
      activeChallenges = activeSnapshot.docs
          .map((doc) => UserChallenge.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      
      // Load completed challenges
      final completedSnapshot = await FirebaseService.firestore
          .collection('user_challenges')
          .where('userId', isEqualTo: userId)
          .where('isCompleted', isEqualTo: true)
          .get();
      
      completedChallenges = completedSnapshot.docs
          .map((doc) => UserChallenge.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      
      // Calculate total points
      totalPoints = 0;
      for (var uc in completedChallenges) {
        final challenge = allChallenges.firstWhere(
          (c) => c.id == uc.challengeId,
          orElse: () => allChallenges.first,
        );
        totalPoints += challenge.points;
      }
      
      setState(() => isLoading = false);
    } catch (e) {
      print('Error loading challenges: $e');
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

   return Scaffold(
  backgroundColor: AppColors.background,
  body: NestedScrollView(
    headerSliverBuilder: (context, innerBoxIsScrolled) {
      return [
        SliverAppBar(
          expandedHeight: 200, // Increased height
          floating: false,
          pinned: true,
          backgroundColor: AppColors.primary,
          
        
          
          // FlexibleSpaceBar with proper title positioning
          flexibleSpace: LayoutBuilder(
            builder: (context, constraints) {
              final safeTop = MediaQuery.of(context).padding.top;
              final expandedHeight = constraints.maxHeight;
              
              return FlexibleSpaceBar(
                collapseMode: CollapseMode.parallax,
                titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                expandedTitleScale: 1.5,
                title: AnimatedOpacity(
                  opacity: expandedHeight > 120 ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    'Challenges',
                    style: AppTextStyles.h4.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                  ),
                  child: Stack(
                    children: [
                      // Decorative circles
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
                      
                      // Main title (shows when expanded)
                      Positioned(
                        left: 20,
                        bottom: 70, // Position above tab bar
                        child: AnimatedOpacity(
                          opacity: expandedHeight > 120 ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 200),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Challenges',
                                style: AppTextStyles.h1.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.3),
                                      offset: const Offset(0, 2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                           
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          
          // Tab Bar with proper styling
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(50),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.primary,
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                indicatorSize: TabBarIndicatorSize.label,
                indicatorPadding: const EdgeInsets.all(8),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white.withOpacity(0.7),
                labelStyle: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.grid_view, size: 18),
                        const SizedBox(width: 6),
                        const Text('Available'),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.bolt, size: 18),
                        const SizedBox(width: 6),
                        const Text('Active'),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle, size: 18),
                        const SizedBox(width: 6),
                        const Text('Completed'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    },
    body: TabBarView(
      controller: _tabController,
      children: [
        _buildAvailableChallenges(),
        _buildActiveChallenges(),
        _buildCompletedChallenges(),
      ],
    ),
  ),
);
}

  Widget _buildMiniStat(IconData icon, String value, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.9), size: 18),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: AppTextStyles.bodyMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: Colors.white.withOpacity(0.8),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAvailableChallenges() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: allChallenges.length,
      itemBuilder: (context, index) {
        return _buildModernChallengeCard(allChallenges[index]);
      },
    );
  }

  Widget _buildModernChallengeCard(Challenge challenge) {
    Color difficultyColor;
    switch (challenge.difficulty.toLowerCase()) {
      case 'easy':
        difficultyColor = AppColors.success;
        break;
      case 'medium':
        difficultyColor = AppColors.warning;
        break;
      case 'hard':
        difficultyColor = AppColors.error;
        break;
      default:
        difficultyColor = AppColors.info;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Header
          Container(
            height: 160,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  difficultyColor.withOpacity(0.8),
                  difficultyColor.withOpacity(0.6),
                ],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -50,
                  top: -50,
                  child: Icon(
                    Icons.eco,
                    size: 200,
                    color: Colors.white.withOpacity(0.2),
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      challenge.difficulty,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: difficultyColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Icon(
                    Icons.emoji_events,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  challenge.title,
                  style: AppTextStyles.h5.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                // Description
                Text(
                  challenge.description,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 16),

                // Stats Row
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _buildInfoChip(
                      Icons.access_time,
                      '${challenge.durationDays} days',
                      AppColors.accent,
                    ),
                    _buildInfoChip(
                      Icons.eco,
                      '${challenge.carbonImpact} kg CO₂',
                      AppColors.success,
                    ),
                    _buildInfoChip(
                      Icons.stars,
                      '${challenge.points} pts',
                      AppColors.accentYellow,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Start Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => _startChallenge(challenge),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: difficultyColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Start Challenge',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: AppTextStyles.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveChallenges() {
    if (activeChallenges.isEmpty) {
      return _buildEmptyState(
        Icons.bolt,
        'No Active Challenges',
        'Start a challenge to begin!',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: activeChallenges.length,
      itemBuilder: (context, index) {
        final userChallenge = activeChallenges[index];
        final challenge = allChallenges.firstWhere(
          (c) => c.id == userChallenge.challengeId,
          orElse: () => allChallenges.first,
        );
        return _buildActiveChallengeCard(challenge, userChallenge);
      },
    );
  }

  Widget _buildActiveChallengeCard(Challenge challenge, UserChallenge userChallenge) {
    final progress = userChallenge.progress / 100;
    final daysLeft = challenge.durationDays - 
        DateTime.now().difference(userChallenge.startDate).inDays;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: AppColors.orangeGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.bolt, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      challenge.title,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$daysLeft days left',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Progress Bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    '${userChallenge.progress}%',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppColors.gray200,
                  color: AppColors.primary,
                  minHeight: 10,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showChallengeDetails(challenge),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text('View Details'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _updateProgress(userChallenge, challenge),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text('Update'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedChallenges() {
    if (completedChallenges.isEmpty) {
      return _buildEmptyState(
        Icons.emoji_events,
        'No Completed Challenges',
        'Complete challenges to earn points!',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: completedChallenges.length,
      itemBuilder: (context, index) {
        final userChallenge = completedChallenges[index];
        final challenge = allChallenges.firstWhere(
          (c) => c.id == userChallenge.challengeId,
          orElse: () => allChallenges.first,
        );
        return _buildCompletedChallengeCard(challenge, userChallenge);
      },
    );
  }

  Widget _buildCompletedChallengeCard(
    Challenge challenge,
    UserChallenge userChallenge,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.check_circle,
              color: AppColors.success,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  challenge.title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  userChallenge.endDate != null
                      ? 'Completed ${DateTime.now().difference(userChallenge.endDate!).inDays} days ago'
                      : 'Completed',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  Icon(Icons.stars, color: AppColors.accentYellow, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    '+${challenge.points}',
                    style: AppTextStyles.h5.copyWith(
                      color: AppColors.accentYellow,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                'points',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.gray200,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 50, color: AppColors.gray400),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: AppTextStyles.h5.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showChallengeDetails(Challenge challenge) {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.gray300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(challenge.title, style: AppTextStyles.h3),
                    const SizedBox(height: 8),
                    Text(
                      challenge.description,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Tasks to Complete', style: AppTextStyles.h5),
                    const SizedBox(height: 12),
                    ...challenge.tasks.map((task) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                size: 20,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  task,
                                  style: AppTextStyles.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startChallenge(Challenge challenge) async {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Start Challenge?', style: AppTextStyles.h4),
        content: Text(
          'Ready to start "${challenge.title}"?',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // Save to Firebase
                await FirebaseService.firestore
                    .collection('user_challenges')
                    .add({
                  'userId': FirebaseService.currentUserId!,
                  'challengeId': challenge.id,
                  'startDate': DateTime.now().toIso8601String(),
                  'isCompleted': false,
                  'progress': 0,
                  'completedTasks': [],
                });

                Get.back();
                Get.snackbar(
                  'Success',
                  'Challenge started! Good luck! 🌱',
                  backgroundColor: AppColors.success,
                  colorText: Colors.white,
                  icon: const Icon(Icons.check_circle, color: Colors.white),
                  snackPosition: SnackPosition.TOP,
                  margin: const EdgeInsets.all(20),
                  borderRadius: 12,
                );

                _loadUserChallenges();
                _tabController.animateTo(1);
              } catch (e) {
                Get.snackbar(
                  'Error',
                  'Failed to start challenge',
                  backgroundColor: AppColors.error,
                  colorText: Colors.white,
                );
              }
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateProgress(UserChallenge userChallenge, Challenge challenge) async {
    final progressController = TextEditingController(
      text: userChallenge.progress.toString(),
    );

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Update Progress', style: AppTextStyles.h4),
        content: TextField(
          controller: progressController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Progress (%)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newProgress = int.tryParse(progressController.text) ?? 0;
              
              try {
                // Update in Firebase
                await FirebaseService.firestore
                    .collection('user_challenges')
                    .doc(userChallenge.id)
                    .update({
                  'progress': newProgress.clamp(0, 100),
                  'isCompleted': newProgress >= 100,
                  'endDate': newProgress >= 100
                      ? DateTime.now().toIso8601String()
                      : null,
                });

                // If completed, update user points
                if (newProgress >= 100) {
                  final userId = FirebaseService.currentUserId;
                  final userDoc = await FirebaseService.getUserDocument(userId!);
                  final currentPoints = userDoc.get('totalPoints') ?? 0;
                  final completedCount = userDoc.get('challengesCompleted') ?? 0;

                  await FirebaseService.firestore
                      .collection('users')
                      .doc(userId)
                      .update({
                    'totalPoints': currentPoints + challenge.points,
                    'challengesCompleted': completedCount + 1,
                  });
                }

                Get.back();
                Get.snackbar(
                  'Success',
                  newProgress >= 100
                      ? 'Challenge completed! 🎉'
                      : 'Progress updated!',
                  backgroundColor: AppColors.success,
                  colorText: Colors.white,
                );

                _loadUserChallenges();
              } catch (e) {
                Get.snackbar(
                  'Error',
                  'Failed to update progress',
                  backgroundColor: AppColors.error,
                  colorText: Colors.white,
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}