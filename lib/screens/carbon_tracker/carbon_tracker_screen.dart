import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../constants/colors.dart';
import '../../constants/text_styles.dart';
import '../../services/firebase_service.dart';
import '../../models/carbon_data_model.dart';
import 'add_carbon_activity.dart';

class CarbonTrackerScreen extends StatefulWidget {
  const CarbonTrackerScreen({Key? key}) : super(key: key);

  @override
  State<CarbonTrackerScreen> createState() => _CarbonTrackerScreenState();
}

class _CarbonTrackerScreenState extends State<CarbonTrackerScreen> {
  double todayCarbon = 0.0;
  double weekCarbon = 0.0;
  double monthCarbon = 0.0;
  List<CarbonData> recentActivities = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCarbonData();
  }

  Future<void> _loadCarbonData() async {
    setState(() => isLoading = true);
    
    try {
      final userId = FirebaseService.currentUserId;
      if (userId != null) {
        final snapshot = await FirebaseService.firestore
            .collection(FirebaseService.carbonDataCollection)
            .where('userId', isEqualTo: userId)
            .orderBy('date', descending: true)
            .limit(30)
            .get();

        if (snapshot.docs.isNotEmpty) {
          recentActivities = snapshot.docs
              .map((doc) => CarbonData.fromMap(doc.data()))
              .toList();

          _calculateStats();
        }
      }
    } catch (e) {
      print('Error loading carbon data: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _calculateStats() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekAgo = today.subtract(const Duration(days: 7));
    final monthAgo = DateTime(now.year, now.month - 1, now.day);

    todayCarbon = 0.0;
    weekCarbon = 0.0;
    monthCarbon = 0.0;

    for (var data in recentActivities) {
      final activityDate = DateTime(
        data.date.year,
        data.date.month,
        data.date.day,
      );

      if (activityDate.isAtSameMomentAs(today)) {
        todayCarbon += data.totalCarbon;
      }
      
      if (activityDate.isAfter(weekAgo)) {
        weekCarbon += data.totalCarbon;
      }
      
      if (activityDate.isAfter(monthAgo)) {
        monthCarbon += data.totalCarbon;
      }
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Carbon Footprint Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfoDialog(),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadCarbonData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary Cards
                    _buildSummaryCards(),
                    
                    const SizedBox(height: 24),
                    
                    // Weekly Chart
                    Text('Weekly Overview', style: AppTextStyles.h4),
                    const SizedBox(height: 16),
                    _buildWeeklyChart(),
                    
                    const SizedBox(height: 24),
                    
                    // Category Breakdown
                    Text('Category Breakdown', style: AppTextStyles.h4),
                    const SizedBox(height: 16),
                    _buildCategoryBreakdown(),
                    
                    const SizedBox(height: 24),
                    
                    // Recent Activities
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Recent Activities', style: AppTextStyles.h4),
                        TextButton(
                          onPressed: () {
                            // View all activities
                          },
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildRecentActivities(),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Get.to(() => const AddCarbonActivity());
          if (result == true) {
            _loadCarbonData();
          }
        },
        backgroundColor: AppColors.primaryGreen,
        icon: const Icon(Icons.add),
        label: const Text('Add Activity'),
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'Today',
            value: todayCarbon.toStringAsFixed(1),
            unit: 'kg CO₂',
            color: AppColors.primaryGreen,
            icon: Icons.today,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            title: 'This Week',
            value: weekCarbon.toStringAsFixed(1),
            unit: 'kg CO₂',
            color: AppColors.accentBlue,
            icon: Icons.date_range,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            title: 'This Month',
            value: monthCarbon.toStringAsFixed(1),
            unit: 'kg CO₂',
            color: AppColors.accentOrange,
            icon: Icons.calendar_month,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String unit,
    required Color color,
    required IconData icon,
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
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.h4.copyWith(color: color),
          ),
          Text(unit, style: AppTextStyles.caption),
          const SizedBox(height: 4),
          Text(title, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart() {
    // Get last 7 days data
    final now = DateTime.now();
    final weekData = <double>[];
    final labels = <String>[];

    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final dayStart = DateTime(day.year, day.month, day.day);
      
      double dayCarbon = 0.0;
      for (var data in recentActivities) {
        final activityDate = DateTime(
          data.date.year,
          data.date.month,
          data.date.day,
        );
        if (activityDate.isAtSameMomentAs(dayStart)) {
          dayCarbon += data.totalCarbon;
        }
      }
      
      weekData.add(dayCarbon);
      labels.add(DateFormat('EEE').format(day));
    }

    return Container(
      height: 250,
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
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: (weekData.reduce((a, b) => a > b ? a : b) * 1.2).ceilToDouble(),
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < labels.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        labels[value.toInt()],
                        style: AppTextStyles.caption,
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: AppTextStyles.caption,
                  );
                },
              ),
            ),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          barGroups: weekData.asMap().entries.map((entry) {
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: entry.value,
                  color: AppColors.primaryGreen,
                  width: 20,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdown() {
    double transportation = 0, energy = 0, food = 0, waste = 0;

    for (var data in recentActivities.take(7)) {
      transportation += data.transportationCarbon;
      energy += data.energyCarbon;
      food += data.foodCarbon;
      waste += data.wasteCarbon;
    }

    final total = transportation + energy + food + waste;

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
        children: [
          _buildCategoryItem(
            'Transportation',
            transportation,
            total,
            Icons.directions_car,
            AppColors.accentBlue,
          ),
          const Divider(height: 24),
          _buildCategoryItem(
            'Energy',
            energy,
            total,
            Icons.bolt,
            AppColors.accentOrange,
          ),
          const Divider(height: 24),
          _buildCategoryItem(
            'Food',
            food,
            total,
            Icons.restaurant,
            AppColors.success,
          ),
          const Divider(height: 24),
          _buildCategoryItem(
            'Waste',
            waste,
            total,
            Icons.delete_outline,
            AppColors.danger,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(
    String label,
    double value,
    double total,
    IconData icon,
    Color color,
  ) {
    final percentage = total > 0 ? (value / total * 100) : 0.0;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: AppTextStyles.bodyMedium),
                  Text(
                    '${value.toStringAsFixed(1)} kg',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percentage / 100,
                  backgroundColor: color.withOpacity(0.1),
                  color: color,
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentActivities() {
    if (recentActivities.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            children: [
              Icon(
                Icons.eco_outlined,
                size: 64,
                color: AppColors.grayMedium,
              ),
              const SizedBox(height: 16),
              Text(
                'No activities yet',
                style: AppTextStyles.h5.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Start tracking your carbon footprint',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: recentActivities.take(5).length,
      itemBuilder: (context, index) {
        final activity = recentActivities[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.eco,
                color: AppColors.primaryGreen,
              ),
            ),
            title: Text(
              DateFormat('MMM dd, yyyy').format(activity.date),
              style: AppTextStyles.bodyMedium,
            ),
            subtitle: Text(
              'Total: ${activity.totalCarbon.toStringAsFixed(2)} kg CO₂',
              style: AppTextStyles.caption,
            ),
            trailing: Icon(
              Icons.chevron_right,
              color: AppColors.grayMedium,
            ),
            onTap: () {
              // Show activity details
            },
          ),
        );
      },
    );
  }

  void _showInfoDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('About Carbon Footprint', style: AppTextStyles.h4),
        content: SingleChildScrollView(
          child: Text(
            'Your carbon footprint is the total amount of greenhouse gases '
            '(including carbon dioxide and methane) generated by your actions.\n\n'
            'We calculate it based on:\n'
            '• Transportation\n'
            '• Energy consumption\n'
            '• Food choices\n'
            '• Waste generation\n\n'
            'Track your daily activities to understand and reduce your impact!',
            style: AppTextStyles.bodyMedium,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }
}