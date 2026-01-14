import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../constants/colors.dart';
import '../../constants/text_styles.dart';
import '../../services/firebase_service.dart';
import '../../models/user_model.dart';
import '../auth/login_screen.dart';
import '../privacy_policy/privacy_policy_screen.dart';
import '../about/about_screen.dart';
import '../help_support/help_support_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  UserModel? currentUser;
  bool isLoading = true;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    print('🔄 ProfileScreen: Initializing...');
    _loadUserData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  DateTime _parseFirebaseTimestamp(dynamic timestamp) {
    try {
      if (timestamp == null) return DateTime.now();
      
      if (timestamp is Timestamp) {
        return timestamp.toDate();
      } else if (timestamp is String) {
        return DateTime.parse(timestamp);
      } else if (timestamp is Map) {
        if (timestamp.containsKey('_seconds')) {
          return DateTime.fromMillisecondsSinceEpoch(
            timestamp['_seconds'] * 1000,
          );
        }
      }
      
      return DateTime.now();
    } catch (e) {
      print('⚠️ Error parsing timestamp: $e');
      return DateTime.now();
    }
  }

  Future<void> _loadUserData() async {
    try {
      final userId = FirebaseService.currentUserId;
      print('👤 User ID: $userId');
      
      if (userId == null) {
        print('❌ No user ID found');
        return;
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      print('📄 User document exists: ${userDoc.exists}');

      if (userDoc.exists) {
        final userData = userDoc.data();
        print('📊 Raw user data from Firestore: $userData');
        
        if (userData != null) {
          final name = userData['name']?.toString() ?? 'User';
          final email = userData['email']?.toString() ?? '';
          final profileImage = userData['profileImage']?.toString();
          
          print('✅ Parsed data - Name: $name, Email: $email');
          
          setState(() {
            currentUser = UserModel(
              uid: userId,
              name: name,
              email: email,
              profileImage: profileImage,
              carbonFootprint: (userData['carbonFootprint'] ?? 0).toDouble(),
              challengesCompleted: userData['challengesCompleted'] ?? 0,
              totalPoints: userData['totalPoints'] ?? 0,
              ecoScore: userData['ecoScore'] ?? 0,
              createdAt: _parseFirebaseTimestamp(userData['createdAt']),
              lastLoginAt: userData['lastLoginAt'] != null 
                  ? _parseFirebaseTimestamp(userData['lastLoginAt'])
                  : null,
              achievements: userData['achievements'] is List
                  ? List<String>.from(userData['achievements'])
                  : [],
              settings: userData['settings'] is Map
                  ? Map<String, dynamic>.from(userData['settings'])
                  : {},
            );
          });
          
          print('🎉 User loaded successfully: ${currentUser!.name}');
          print('📅 Created at: ${currentUser!.createdAt}');
        }
      } else {
        print('⚠️ User document does not exist in Firestore');
        final authUser = FirebaseService.currentUser;
        if (authUser != null) {
          final displayName = authUser.displayName ?? authUser.email?.split('@')[0] ?? 'User';
          setState(() {
            currentUser = UserModel(
              uid: userId,
              name: displayName,
              email: authUser.email ?? '',
              createdAt: DateTime.now(),
            );
          });
          print('✅ Using auth user name: $displayName');
        }
      }
      _animationController.forward();
    } catch (e) {
      print('❌ Error loading user data: $e');
      print('Stack trace: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
      print('🏁 User loading completed');
    }
  }

  Future<void> _refreshData() async {
    print('🔄 Refreshing user data...');
    setState(() => isLoading = true);
    await _loadUserData();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Text('Profile refreshed successfully!'),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: AppColors.primary,
        margin: EdgeInsets.all(16),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    print('🏗️ Building ProfileScreen UI...');
    print('📱 Current user name: ${currentUser?.name}');
    print('📱 Current user email: ${currentUser?.email}');

    if (isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Loading your profile...',
                style: AppTextStyles.h4.copyWith(color: AppColors.textPrimary),
              ),
              SizedBox(height: 8),
              Text(
                'Please wait a moment',
                style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildModernAppBar(),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  _buildStatsCards(),
                  const SizedBox(height: 24),
                  _buildMenuSection(),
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
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16), // Padding reduce kiya
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start, // Change from center to start
                        children: [
                          Container(
                            width: 60, // Size reduce kiya
                            height: 60,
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
                              size: 30, // Icon size reduce kiya
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Your Profile 👤',
                                  style: AppTextStyles.bodySmall.copyWith( // bodyMedium se bodySmall kar diya
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                // User Name
                                Text(
                                  currentUser?.name?.toUpperCase() ?? 'USER',
                                  style: TextStyle( // Custom style use karo
                                    fontSize: 20, // Font size reduce kiya
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  currentUser?.email ?? '',
                                  style: AppTextStyles.caption.copyWith(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 12, // Font size reduce kiya
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.refresh, color: Colors.white, size: 24), // Size reduce kiya
                            onPressed: _refreshData,
                            tooltip: 'Refresh',
                            padding: const EdgeInsets.all(4), // Padding reduce kiya
                          ),
                        ],
                      ),
                      const SizedBox(height: 8), // Space reduce kiya
                      // Edit button with smaller size
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.edit, color: Colors.white, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                'Edit Profile',
                                style: AppTextStyles.caption.copyWith(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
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
        icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit, color: Colors.white, size: 24),
          onPressed: () => _showEditProfile(),
        ),
      ],
    );
  }
  Widget _buildStatsCards() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              icon: Icons.emoji_events_rounded,
              value: '${currentUser?.challengesCompleted ?? 0}',
              label: 'Challenges',
              gradient: LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.star_rounded,
              value: '${currentUser?.totalPoints ?? 0}',
              label: 'Points',
              gradient: LinearGradient(
                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.eco_rounded,
              value: '${currentUser?.ecoScore ?? 0}',
              label: 'Eco Score',
              gradient: AppColors.primaryGradient,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Gradient gradient,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          SizedBox(height: 12),
          Text(
            value,
            style: AppTextStyles.h3.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMenuItem(
            Icons.person_outline_rounded,
            'Edit Profile',
            () => _showEditProfile(),
            gradient: LinearGradient(colors: [Color(0xFF667eea), Color(0xFF764ba2)]),
          ),
          _buildDivider(),
          _buildMenuItem(
            Icons.notifications_outlined,
            'Notifications',
            () {},
            gradient: LinearGradient(colors: [Color(0xFFf093fb), Color(0xFFF5576C)]),
          ),
          _buildDivider(),
          _buildMenuItem(
            Icons.settings_outlined,
            'Settings',
            () => _showSettingsDialog(),
            gradient: LinearGradient(colors: [Color(0xFF4facfe), Color(0xFF00f2fe)]),
          ),
          _buildDivider(),
          _buildMenuItem(
            Icons.security_rounded,
            'Privacy Policy',
            () => Get.to(() => const PrivacyPolicyScreen()),
            gradient: LinearGradient(colors: [Color(0xFF43e97b), Color(0xFF38f9d7)]),
          ),
          _buildDivider(),
          _buildMenuItem(
            Icons.help_outline_rounded,
            'Help & Support',
            () => Get.to(() => const HelpSupportScreen()),
            gradient: LinearGradient(colors: [Color(0xFFfa709a), Color(0xFFfee140)]),
          ),
          _buildDivider(),
          _buildMenuItem(
            Icons.info_outline_rounded,
            'About',
            () => Get.to(() => const AboutScreen()),
            gradient: LinearGradient(colors: [Color(0xFF30cfd0), Color(0xFF330867)]),
          ),
          _buildDivider(),
          _buildMenuItem(
            Icons.logout_rounded,
            'Logout',
            () => _logout(),
            gradient: LinearGradient(colors: [Color(0xFFff6b6b), Color(0xFFee5a6f)]),
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title,
    VoidCallback onTap, {
    required Gradient gradient,
    bool isLast = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(title == 'Edit Profile' ? 24 : 0),
        bottom: Radius.circular(isLast ? 24 : 0),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: gradient.colors.first.withOpacity(0.3),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.gray100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.gray400,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Divider(
        height: 1,
        thickness: 1,
        color: AppColors.gray100,
      ),
    );
  }

  void _showEditProfile() {
    final nameController = TextEditingController(text: currentUser?.name);
    
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          padding: EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.edit_rounded, color: Colors.white, size: 32),
              ),
              SizedBox(height: 24),
              Text(
                'Edit Profile',
                style: AppTextStyles.h3.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.gray50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  controller: nameController,
                  style: AppTextStyles.bodyLarge,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    hintText: 'Enter your name',
                    prefixIcon: Icon(Icons.person_rounded, color: AppColors.primary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: AppColors.gray50,
                  ),
                ),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.gray50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.email_rounded, color: AppColors.textSecondary, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Email Address',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      currentUser?.email ?? 'Not available',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Email cannot be changed',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.4),
                            blurRadius: 12,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () async {
                          final newName = nameController.text.trim();
                          print('💾 Saving new name: $newName');
                          
                          if (newName.isNotEmpty) {
                            try {
                              final userId = FirebaseService.currentUserId;
                              if (userId != null) {
                                await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(userId)
                                    .update({'name': newName});
                                
                                print('✅ Name updated in Firestore');
                                
                                setState(() {
                                  currentUser = currentUser?.copyWith(name: newName);
                                });
                                
                                Get.back();
                                Get.snackbar(
                                  'Success',
                                  'Profile updated successfully',
                                  backgroundColor: AppColors.success,
                                  colorText: Colors.white,
                                  icon: Icon(Icons.check_circle, color: Colors.white),
                                  snackPosition: SnackPosition.BOTTOM,
                                  margin: EdgeInsets.all(16),
                                  borderRadius: 12,
                                );
                              }
                            } catch (e) {
                              print('❌ Error updating profile: $e');
                              Get.snackbar(
                                'Error',
                                'Failed to update profile',
                                backgroundColor: AppColors.error,
                                colorText: Colors.white,
                                icon: Icon(Icons.error, color: Colors.white),
                                snackPosition: SnackPosition.BOTTOM,
                                margin: EdgeInsets.all(16),
                                borderRadius: 12,
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Save Changes',
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSettingsDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          padding: EdgeInsets.all(28),
          constraints: BoxConstraints(maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.settings_rounded, color: Colors.white, size: 24),
                  ),
                  SizedBox(width: 16),
                  Text(
                    'Settings',
                    style: AppTextStyles.h3.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'App Preferences',
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 16),
                      _buildSettingItem('Push Notifications', Icons.notifications_rounded, true),
                      _buildSettingItem('Dark Mode', Icons.dark_mode_rounded, false),
                      _buildSettingItem('Auto-sync Data', Icons.sync_rounded, true),
                      _buildSettingItem('Location Services', Icons.location_on_rounded, false),
                      
                      SizedBox(height: 24),
                      Text(
                        'Quick Links',
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 12),
                      _buildQuickLink(Icons.security_rounded, 'Privacy Policy', () {
                        Get.back();
                        Get.to(() => const PrivacyPolicyScreen());
                      }),
                      _buildQuickLink(Icons.help_outline_rounded, 'Help & Support', () {
                        Get.back();
                        Get.to(() => const HelpSupportScreen());
                      }),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Get.back(),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    backgroundColor: AppColors.gray100,
                  ),
                  child: Text(
                    'Close',
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickLink(IconData icon, String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.gray400, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem(String title, IconData icon, bool value) {
    return StatefulBuilder(
      builder: (context, setState) {
        return Container(
          margin: EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.gray50,
            borderRadius: BorderRadius.circular(14),
          ),
          child: SwitchListTile(
            title: Text(
              title,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            secondary: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: value ? AppColors.primary.withOpacity(0.1) : AppColors.gray200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: value ? AppColors.primary : AppColors.gray400,
                size: 20,
              ),
            ),
            value: value,
            activeColor: AppColors.primary,
            onChanged: (bool newValue) {
              setState(() {});
              Get.snackbar(
                title,
                '${newValue ? 'Enabled' : 'Disabled'}',
                backgroundColor: AppColors.primary,
                colorText: Colors.white,
                icon: Icon(
                  newValue ? Icons.check_circle : Icons.cancel,
                  color: Colors.white,
                ),
                snackPosition: SnackPosition.BOTTOM,
                margin: EdgeInsets.all(16),
                borderRadius: 12,
                duration: Duration(seconds: 2),
              );
            },
          ),
        );
      },
    );
  }

  void _logout() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          padding: EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFff6b6b), Color(0xFFee5a6f)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.logout_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              SizedBox(height: 24),
              Text(
                'Logout',
                style: AppTextStyles.h3.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Are you sure you want to logout from your account?',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        backgroundColor: AppColors.gray100,
                      ),
                      child: Text(
                        'Cancel',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFff6b6b), Color(0xFFee5a6f)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFFff6b6b).withOpacity(0.4),
                            blurRadius: 12,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () async {
                          try {
                            await FirebaseService.signOut();
                            Get.offAll(() => const LoginScreen());
                          } catch (e) {
                            Get.snackbar(
                              'Error',
                              'Failed to logout',
                              backgroundColor: AppColors.error,
                              colorText: Colors.white,
                              icon: Icon(Icons.error, color: Colors.white),
                              snackPosition: SnackPosition.BOTTOM,
                              margin: EdgeInsets.all(16),
                              borderRadius: 12,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Logout',
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}