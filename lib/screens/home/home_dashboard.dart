import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constants/colors.dart';
import '../../constants/text_styles.dart';
import '../../services/firebase_service.dart';

class HomeDashboard extends StatefulWidget {  // <-- Yeh CHANGE karo
  final Function(int) onTabChange;

  const HomeDashboard({Key? key, required this.onTabChange}) : super(key: key);

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  String userName = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseService.currentUser;
    if (user != null) {
      final doc = await FirebaseService.getUserDocument(user.uid);
      if (doc.exists) {
        setState(() {
          userName = doc.get('name') ?? 'User';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Custom App Bar
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              backgroundColor: AppColors.primaryGreen,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'Hello, $userName',
                  style: AppTextStyles.h4.copyWith(color: Colors.white),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {},
                ),
              ],
            ),

            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Card
                    _buildWelcomeCard(),
                    
                    const SizedBox(height: 24),
                    
                    // Quick Stats
                    _buildQuickStats(),
                    
                    const SizedBox(height: 24),
                    
                    // Features Grid
                    Text(
                      'Features',
                      style: AppTextStyles.h4,
                    ),
                    const SizedBox(height: 16),
                    _buildFeaturesGrid(),
                    
                    const SizedBox(height: 24),
                    
                    // Recent Activity
                    Text(
                      'Recent Activity',
                      style: AppTextStyles.h4,
                    ),
                    const SizedBox(height: 16),
                    _buildRecentActivity(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.greenGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.eco,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Your Sustainability Score',
                  style: AppTextStyles.h5.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '85%',
            style: AppTextStyles.h1.copyWith(
              color: Colors.white,
              fontSize: 48,
            ),
          ),
          Text(
            'Great job! Keep it up! 🌱',
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.co2_outlined,
            title: 'Carbon Saved',
            value: '245',
            unit: 'kg',
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.emoji_events,
            title: 'Challenges',
            value: '12',
            unit: 'completed',
            color: AppColors.accentOrange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required String unit,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(value, style: AppTextStyles.h3.copyWith(color: color)),
          Text(unit, style: AppTextStyles.caption),
          const SizedBox(height: 4),
          Text(title, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }

  Widget _buildFeaturesGrid() {
    final features = [
      {
        'icon': Icons.calculate_outlined,
        'title': 'Carbon Tracker',
        'color': AppColors.primaryGreen,
        'route': 1,
      },
      {
        'icon': Icons.shopping_bag_outlined,
        'title': 'Eco Products',
        'color': AppColors.accentBlue,
        'route': 2,
      },
      {
        'icon': Icons.emoji_events_outlined,
        'title': 'Challenges',
        'color': AppColors.accentOrange,
        'route': 3,
      },
      {
        'icon': Icons.restaurant_menu,
        'title': 'Recipes',
        'color': AppColors.success,
        'route': null,
      },
      {
        'icon': Icons.tips_and_updates,
        'title': 'Tips',
        'color': AppColors.warning,
        'route': null,
      },
      {
        'icon': Icons.people_outline,
        'title': 'Community',
        'color': AppColors.accentPurple,
        'route': null,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: features.length,
      itemBuilder: (context, index) {
        final feature = features[index];
        return _buildFeatureCard(
          icon: feature['icon'] as IconData,
          title: feature['title'] as String,
          color: feature['color'] as Color,
          onTap: () {
            if (feature['route'] != null) {
              // Navigate using bottom nav
              widget.onTabChange(feature['route'] as int);  // <-- Yeh CHANGE karo
            } else {
              Get.snackbar(
                'Coming Soon',
                '${feature['title']} feature will be available soon!',
                backgroundColor: AppColors.info,
                colorText: Colors.white,
              );
            }
          },
        );
      },
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 8,
              offset: const Offset(0, 2),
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
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    final activities = [
      {
        'icon': Icons.check_circle,
        'title': 'Completed "Plastic-Free Week"',
        'time': '2 hours ago',
        'color': AppColors.success,
      },
      {
        'icon': Icons.shopping_bag,
        'title': 'Purchased eco-friendly product',
        'time': '1 day ago',
        'color': AppColors.accentBlue,
      },
      {
        'icon': Icons.co2,
        'title': 'Reduced carbon by 5kg',
        'time': '2 days ago',
        'color': AppColors.primaryGreen,
      },
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: activities.length,
      itemBuilder: (context, index) {
        final activity = activities[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (activity['color'] as Color).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                activity['icon'] as IconData,
                color: activity['color'] as Color,
              ),
            ),
            title: Text(
              activity['title'] as String,
              style: AppTextStyles.bodyMedium,
            ),
            subtitle: Text(
              activity['time'] as String,
              style: AppTextStyles.caption,
            ),
          ),
        );
      },
    );
  }
}