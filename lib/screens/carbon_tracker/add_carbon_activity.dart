import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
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

      // Create carbon data
      final carbonData = CarbonData(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: FirebaseService.currentUserId!,
        date: selectedDate,
        transportationCarbon: transportCarbon,
        energyCarbon: energyCarbon,
        foodCarbon: foodCarbon,
        wasteCarbon: wasteCarbon,
        totalCarbon: totalCarbon,
        activities: {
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
      );

      // Save to Firebase
      await FirebaseService.addDocument(
        collection: FirebaseService.carbonDataCollection,
        data: carbonData.toMap(),
      );

      Get.back(result: true);
      Get.snackbar(
        'Success',
        'Activity saved! Total: ${totalCarbon.toStringAsFixed(2)} kg CO₂',
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save activity',
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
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
      appBar: AppBar(
        title: const Text('Add Activity'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.directions_car), text: 'Transport'),
            Tab(icon: Icon(Icons.bolt), text: 'Energy'),
            Tab(icon: Icon(Icons.restaurant), text: 'Food'),
            Tab(icon: Icon(Icons.delete), text: 'Waste'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Date Selector
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: InkWell(
              onTap: () => _selectDate(),
              child: Row(
                children: [
                  Icon(Icons.calendar_today, color: AppColors.primaryGreen),
                  const SizedBox(width: 12),
                  Text(
                    DateFormat('MMM dd, yyyy').format(selectedDate),
                    style: AppTextStyles.bodyMedium,
                  ),
                  const Spacer(),
                  Icon(Icons.arrow_drop_down, color: AppColors.grayMedium),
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

          // Save Button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: isLoading ? null : _saveActivity,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text('Save Activity', style: AppTextStyles.button),
              ),
            ),
          ),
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
                color: AppColors.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Estimated CO₂:', style: AppTextStyles.bodyMedium),
                  Text(
                    '${_calculateTransportCarbon().toStringAsFixed(2)} kg',
                    style: AppTextStyles.h5.copyWith(
                      color: AppColors.primaryGreen,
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
      selectedColor: AppColors.primaryGreen,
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
          
          _buildFoodCounter('Meat', 'meat', Icons.fastfood, AppColors.danger),
          const SizedBox(height: 16),
          _buildFoodCounter('Dairy', 'dairy', Icons.icecream, AppColors.accentBlue),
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
        border: Border.all(color: AppColors.grayLight),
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
            color: AppColors.danger,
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
                color: AppColors.danger.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Estimated CO₂:', style: AppTextStyles.bodyMedium),
                  Text(
                    '${_calculateWasteCarbon().toStringAsFixed(2)} kg',
                    style: AppTextStyles.h5.copyWith(
                      color: AppColors.danger,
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
              primary: AppColors.primaryGreen,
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