import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
    // Load user challenges from Firebase
    // For demo, using empty lists
    setState(() {
      totalPoints = completedChallenges.fold(
        0,
        (sum, uc) {
          final challenge = allChallenges.firstWhere(
            (c) => c.id == uc.challengeId,
            orElse: () => allChallenges.first,
          );
          return sum + challenge.points;
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 180,
              floating: false,
              pinned: true,
              backgroundColor: AppColors.primaryGreen,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text('Challenges'),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatItem(
                                icon: Icons.emoji_events,
                                value: '$totalPoints',
                                label: 'Points',
                              ),
                              _buildStatItem(
                                icon: Icons.bolt,
                                value: '${activeChallenges.length}',
                                label: 'Active',
                              ),
                              _buildStatItem(
                                icon: Icons.check_circle,
                                value: '${completedChallenges.length}',
                                label: 'Completed',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                tabs: const [
                  Tab(text: 'Available'),
                  Tab(text: 'Active'),
                  Tab(text: 'Completed'),
                ],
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

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.h4.copyWith(color: Colors.white),
        ),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildAvailableChallenges() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: allChallenges.length,
      itemBuilder: (context, index) {
        return _buildChallengeCard(allChallenges[index]);
      },
    );
  }

  Widget _buildActiveChallenges() {
    if (activeChallenges.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 64,
              color: AppColors.grayMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'No active challenges',
              style: AppTextStyles.h5.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start a challenge to begin!',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: activeChallenges.length,
      itemBuilder: (context, index) {
        final userChallenge = activeChallenges[index];
        final challenge = allChallenges.firstWhere(
          (c) => c.id == userChallenge.challengeId,
        );
        return _buildActiveChallengeCard(challenge, userChallenge);
      },
    );
  }

  Widget _buildCompletedChallenges() {
    if (completedChallenges.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 64,
              color: AppColors.grayMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'No completed challenges yet',
              style: AppTextStyles.h5.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: completedChallenges.length,
      itemBuilder: (context, index) {
        final userChallenge = completedChallenges[index];
        final challenge = allChallenges.firstWhere(
          (c) => c.id == userChallenge.challengeId,
        );
        return _buildCompletedChallengeCard(challenge, userChallenge);
      },
    );
  }

  Widget _buildChallengeCard(Challenge challenge) {
    Color difficultyColor;
    switch (challenge.difficulty.toLowerCase()) {
      case 'easy':
        difficultyColor = AppColors.success;
        break;
      case 'medium':
        difficultyColor = AppColors.warning;
        break;
      case 'hard':
        difficultyColor = AppColors.danger;
        break;
      default:
        difficultyColor = AppColors.info;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () => _showChallengeDetails(challenge),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Container(
                height: 160,
                width: double.infinity,
                color: AppColors.grayLight,
                child: CachedNetworkImage(
                  imageUrl: challenge.imageUrl,
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) => Container(
                    color: AppColors.primaryGreen.withOpacity(0.1),
                    child: Icon(
                      Icons.eco,
                      size: 64,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Difficulty
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          challenge.title,
                          style: AppTextStyles.h5,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: difficultyColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          challenge.difficulty,
                          style: AppTextStyles.caption.copyWith(
                            color: difficultyColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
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

                  const SizedBox(height: 12),

                  // Stats
                  Row(
                    children: [
                      _buildChipInfo(
                        Icons.access_time,
                        '${challenge.durationDays} days',
                      ),
                      const SizedBox(width: 8),
                      _buildChipInfo(
                        Icons.eco,
                        '${challenge.carbonImpact} kg CO₂',
                      ),
                      const SizedBox(width: 8),
                      _buildChipInfo(
                        Icons.stars,
                        '${challenge.points} pts',
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Start Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _startChallenge(challenge),
                      child: const Text('Start Challenge'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveChallengeCard(Challenge challenge, UserChallenge userChallenge) {
    final progress = userChallenge.progress / 100;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(challenge.title, style: AppTextStyles.h5),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.accentOrange.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.bolt,
                    color: AppColors.accentOrange,
                    size: 20,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppColors.grayLight,
                color: AppColors.primaryGreen,
                minHeight: 8,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              '${userChallenge.progress}% Complete',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: () => _showChallengeProgress(challenge, userChallenge),
              child: const Text('View Progress'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedChallengeCard(
    Challenge challenge,
    UserChallenge userChallenge,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                shape: BoxShape.circle,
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
                  Text(challenge.title, style: AppTextStyles.h5),
                  const SizedBox(height: 4),
                  Text(
                    'Completed on ${userChallenge.endDate?.toString().split(' ')[0]}',
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.stars,
                        size: 16,
                        color: AppColors.accentOrange,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${challenge.points} points earned',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.accentOrange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChipInfo(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.grayLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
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
                color: AppColors.grayMedium,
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
                                color: AppColors.primaryGreen,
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
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          Get.back();
                          _startChallenge(challenge);
                        },
                        child: const Text('Start This Challenge'),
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
  }

  void _startChallenge(Challenge challenge) {
    Get.dialog(
      AlertDialog(
        title: Text('Start Challenge?', style: AppTextStyles.h4),
        content: Text(
          'Are you ready to start "${challenge.title}"?',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              // Save to Firebase
              final userChallenge = UserChallenge(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                userId: FirebaseService.currentUserId!,
                challengeId: challenge.id,
                startDate: DateTime.now(),
                completedTasks: [],
              );

              await FirebaseService.addDocument(
                collection: 'user_challenges',
                data: userChallenge.toMap(),
              );

              Get.back();
              Get.snackbar(
                'Success',
                'Challenge started! Good luck! 🌱',
                backgroundColor: AppColors.success,
                colorText: Colors.white,
              );

              setState(() {
                activeChallenges.add(userChallenge);
              });
              _tabController.animateTo(1);
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  void _showChallengeProgress(Challenge challenge, UserChallenge userChallenge) {
    // Show progress tracking screen
    Get.snackbar(
      'Coming Soon',
      'Progress tracking feature will be available soon!',
      backgroundColor: AppColors.info,
      colorText: Colors.white,
    );
  }
}