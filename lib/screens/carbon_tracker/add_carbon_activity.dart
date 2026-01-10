import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../constants/colors.dart';
import '../../constants/text_styles.dart';
import '../../services/firebase_service.dart';
import '../../models/carbon_data_model.dart';

class AddCarbonActivity extends StatefulWidget {
  const AddCarbonActivity({Key? key}) : super(key: key);

  @override
  State<AddCarbonActivity> createState() => _AddCarbonActivityState();
}

class _AddCarbonActivityState extends State<AddCarbonActivity>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime selectedDate = DateTime.now();
  bool isLoading = false;

  // Transportation
  String transportMode = 'car';
  double transportDistance = 0.0;
  final transportDistanceController = TextEditingController();

  // Energy
  double electricityUsage = 0.0;
  double gasUsage = 0.0;
  final electricityController = TextEditingController();
  final gasController = TextEditingController();

  // Food
  Map<String, int> foodItems = {
    'meat': 0,
    'dairy': 0,
    'vegetables': 0,
    'fruits': 0,
  };

  // Waste
  double wasteGenerated = 0.0;
  double wasteRecycled = 0.0;
  final wasteController = TextEditingController();
  final recycleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    transportDistanceController.dispose();
    electricityController.dispose();
    gasController.dispose();
    wasteController.dispose();
    recycleController.dispose();
    super.dispose();
  }

  Future<void> _saveActivity() async {
    setState(() => isLoading = true);

    try {
      // Calculate carbon for each category
      final transportCarbon = _calculateTransportCarbon();
      final energyCarbon = _calculateEnergyCarbon();
      final foodCarbon = _calculateFoodCarbon();
      final wasteCarbon = _calculateWasteCarbon();
      
      final totalCarbon = CarbonData.calculateTotal(
        transportation: transportCarbon,
        energy: energyCarbon,
        food: foodCarbon,
        waste: wasteCarbon,
      );

      // ✅ DEBUG: Print calculations
      print('🧮 CALCULATIONS:');
      print('   Transport: $transportCarbon kg');
      print('   Energy: $energyCarbon kg');
      print('   Food: $foodCarbon kg');
      print('   Waste: $wasteCarbon kg');
      print('   TOTAL: $totalCarbon kg');

      // Create carbon data
      final carbonData = {
        'userId': FirebaseService.currentUserId!,
        'date': selectedDate.toIso8601String(),
        'transportationCarbon': transportCarbon,
        'energyCarbon': energyCarbon,
        'foodCarbon': foodCarbon,
        'wasteCarbon': wasteCarbon,
        'totalCarbon': totalCarbon,
        'activities': {
          'transport': {
            'mode': transportMode,
            'distance': transportDistance,
          },
          'energy': {
            'electricity': electricityUsage,
            'gas': gasUsage,
          },
          'food': foodItems,
          'waste': {
            'generated': wasteGenerated,
            'recycled': wasteRecycled,
          },
        },
        'createdAt': DateTime.now().toIso8601String(),
      };

      // ✅ DEBUG: Print data before saving
      print('📤 SAVING TO FIRESTORE:');
      print('   User ID: ${FirebaseService.currentUserId}');
      print('   Date: ${selectedDate.toIso8601String()}');
      print('   Full Data:');
      print('     userId: ${carbonData['userId']}');
      print('     date: ${carbonData['date']}');
      print('     totalCarbon: ${carbonData['totalCarbon']} kg');

      // Save to Firebase
      final docRef = await FirebaseService.firestore
          .collection('carbon_data')
          .add(carbonData);

      // ✅ DEBUG: Print success
      print('✅ SAVED SUCCESSFULLY!');
      print('   Document ID: ${docRef.id}');
      print('   Collection: carbon_data');
      print('   UserId in doc: ${carbonData['userId']}');

      // Show success message
      Get.snackbar(
        'Success',
        'Activity saved! Total: ${totalCarbon.toStringAsFixed(2)} kg CO₂',
        backgroundColor: AppColors.success,
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle, color: Colors.white),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(20),
        borderRadius: 12,
      );

      // ✅ IMPORTANT: Wait 1 second then go back
      await Future.delayed(const Duration(milliseconds: 500));
      Get.back(result: true);

    } catch (e) {
      // ✅ DEBUG: Print error
      print('❌ ERROR SAVING:');
      print('   Error: $e');
      print('   Stack trace: ${e.toString()}');
      
      Get.snackbar(
        'Error',
        'Failed to save activity: $e',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        icon: const Icon(Icons.error, color: Colors.white),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(20),
        borderRadius: 12,
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  double _calculateTransportCarbon() {
    switch (transportMode) {
      case 'car':
        return transportDistance * CarbonConstants.carPerKm;
      case 'bus':
        return transportDistance * CarbonConstants.busPerKm;
      case 'train':
        return transportDistance * CarbonConstants.trainPerKm;
      case 'bike':
        return transportDistance * CarbonConstants.bikePerKm;
      case 'walk':
        return transportDistance * CarbonConstants.walkPerKm;
      default:
        return 0.0;
    }
  }

  double _calculateEnergyCarbon() {
    return (electricityUsage * CarbonConstants.electricityPerKwh) +
        (gasUsage * CarbonConstants.gasPerUnit);
  }

  double _calculateFoodCarbon() {
    return (foodItems['meat']! * CarbonConstants.meatPerServing) +
        (foodItems['dairy']! * CarbonConstants.dairyPerServing) +
        (foodItems['vegetables']! * CarbonConstants.vegetablePerServing) +
        (foodItems['fruits']! * CarbonConstants.fruitPerServing);
  }

  double _calculateWasteCarbon() {
    return (wasteGenerated * CarbonConstants.wastePerKg) -
        (wasteRecycled * CarbonConstants.recyclingPerKg);
  }

  @override
 Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Modern Custom AppBar
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // Header with back button and title
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                            onPressed: () => Get.back(),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Add Activity',
                                style: AppTextStyles.h4.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Track your daily carbon footprint',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Date Selector
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: InkWell(
                      onTap: () => _selectDate(),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.calendar_today,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Activity Date',
                                  style: AppTextStyles.caption.copyWith(
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                ),
                                Text(
                                  DateFormat('EEEE, MMM dd, yyyy').format(selectedDate),
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_drop_down,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Modern Tab Bar
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicatorPadding: const EdgeInsets.all(4),
                      labelColor: AppColors.primary,
                      unselectedLabelColor: Colors.white,
                      labelStyle: AppTextStyles.bodySmall.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      unselectedLabelStyle: AppTextStyles.bodySmall,
                      tabs: [
                        _buildModernTab(Icons.directions_car, 'Transport'),
                        _buildModernTab(Icons.bolt, 'Energy'),
                        _buildModernTab(Icons.restaurant, 'Food'),
                        _buildModernTab(Icons.delete_outline, 'Waste'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTransportationTab(),
                _buildEnergyTab(),
                _buildFoodTab(),
                _buildWasteTab(),
              ],
            ),
          ),

          // Modern Save Button
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadowMedium,
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: isLoading ? null : _saveActivity,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle, color: Colors.white),
                          const SizedBox(width: 12),
                          Text(
                            'Save Activity',
                            style: AppTextStyles.h5.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernTab(IconData icon, String label) {
    return Tab(
      height: 50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }

  Widget _buildTransportationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Select Transport Mode', style: AppTextStyles.h5),
          const SizedBox(height: 16),
          
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildTransportModeChip('car', 'Car', Icons.directions_car),
              _buildTransportModeChip('bus', 'Bus', Icons.directions_bus),
              _buildTransportModeChip('train', 'Train', Icons.train),
              _buildTransportModeChip('bike', 'Bike', Icons.directions_bike),
              _buildTransportModeChip('walk', 'Walk', Icons.directions_walk),
            ],
          ),
          
          const SizedBox(height: 24),
          
          Text('Distance (km)', style: AppTextStyles.h5),
          const SizedBox(height: 16),
          
          TextField(
            controller: transportDistanceController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Enter distance in kilometers',
              prefixIcon: const Icon(Icons.straighten),
              suffixText: 'km',
            ),
            onChanged: (value) {
              setState(() {
                transportDistance = double.tryParse(value) ?? 0.0;
              });
            },
          ),
          
          const SizedBox(height: 16),
          
          if (transportDistance > 0)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Estimated CO₂:', style: AppTextStyles.bodyMedium),
                  Text(
                    '${_calculateTransportCarbon().toStringAsFixed(2)} kg',
                    style: AppTextStyles.h5.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTransportModeChip(String mode, String label, IconData icon) {
    final isSelected = transportMode == mode;
    return FilterChip(
      selected: isSelected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
      onSelected: (selected) {
        setState(() => transportMode = mode);
      },
      selectedColor: AppColors.primary,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
      ),
    );
  }

  Widget _buildEnergyTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Electricity Usage', style: AppTextStyles.h5),
          const SizedBox(height: 16),
          
          TextField(
            controller: electricityController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Enter electricity usage',
              prefixIcon: const Icon(Icons.bolt),
              suffixText: 'kWh',
            ),
            onChanged: (value) {
              setState(() {
                electricityUsage = double.tryParse(value) ?? 0.0;
              });
            },
          ),
          
          const SizedBox(height: 24),
          
          Text('Gas Usage', style: AppTextStyles.h5),
          const SizedBox(height: 16),
          
          TextField(
            controller: gasController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Enter gas usage',
              prefixIcon: const Icon(Icons.local_fire_department),
              suffixText: 'units',
            ),
            onChanged: (value) {
              setState(() {
                gasUsage = double.tryParse(value) ?? 0.0;
              });
            },
          ),
          
          const SizedBox(height: 16),
          
          if (electricityUsage > 0 || gasUsage > 0)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.accentOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Estimated CO₂:', style: AppTextStyles.bodyMedium),
                  Text(
                    '${_calculateEnergyCarbon().toStringAsFixed(2)} kg',
                    style: AppTextStyles.h5.copyWith(
                      color: AppColors.accentOrange,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFoodTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Food Consumption (servings)', style: AppTextStyles.h5),
          const SizedBox(height: 16),
          
          _buildFoodCounter('Meat', 'meat', Icons.fastfood, AppColors.error),
          const SizedBox(height: 16),
          _buildFoodCounter('Dairy', 'dairy', Icons.icecream, AppColors.accent),
          const SizedBox(height: 16),
          _buildFoodCounter('Vegetables', 'vegetables', Icons.eco, AppColors.success),
          const SizedBox(height: 16),
          _buildFoodCounter('Fruits', 'fruits', Icons.apple, AppColors.accentOrange),
          
          const SizedBox(height: 16),
          
          if (_calculateFoodCarbon() > 0)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Estimated CO₂:', style: AppTextStyles.bodyMedium),
                  Text(
                    '${_calculateFoodCarbon().toStringAsFixed(2)} kg',
                    style: AppTextStyles.h5.copyWith(
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFoodCounter(String label, String key, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gray200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppTextStyles.bodyMedium)),
          IconButton(
            onPressed: () {
              if (foodItems[key]! > 0) {
                setState(() => foodItems[key] = foodItems[key]! - 1);
              }
            },
            icon: const Icon(Icons.remove_circle_outline),
            color: AppColors.error,
          ),
          Text(
            '${foodItems[key]}',
            style: AppTextStyles.h5,
          ),
          IconButton(
            onPressed: () {
              setState(() => foodItems[key] = foodItems[key]! + 1);
            },
            icon: const Icon(Icons.add_circle_outline),
            color: AppColors.success,
          ),
        ],
      ),
    );
  }

  Widget _buildWasteTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Waste Generated', style: AppTextStyles.h5),
          const SizedBox(height: 16),
          
          TextField(
            controller: wasteController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Enter waste generated',
              prefixIcon: const Icon(Icons.delete_outline),
              suffixText: 'kg',
            ),
            onChanged: (value) {
              setState(() {
                wasteGenerated = double.tryParse(value) ?? 0.0;
              });
            },
          ),
          
          const SizedBox(height: 24),
          
          Text('Waste Recycled', style: AppTextStyles.h5),
          const SizedBox(height: 16),
          
          TextField(
            controller: recycleController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Enter waste recycled',
              prefixIcon: const Icon(Icons.recycling),
              suffixText: 'kg',
            ),
            onChanged: (value) {
              setState(() {
                wasteRecycled = double.tryParse(value) ?? 0.0;
              });
            },
          ),
          
          const SizedBox(height: 16),
          
          if (wasteGenerated > 0)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Estimated CO₂:', style: AppTextStyles.bodyMedium),
                  Text(
                    '${_calculateWasteCarbon().toStringAsFixed(2)} kg',
                    style: AppTextStyles.h5.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDate) {
      setState(() => selectedDate = picked);
    }
  }
}