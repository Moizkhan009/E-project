import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constants/colors.dart';
import '../../constants/text_styles.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Privacy Policy', style: AppTextStyles.h4),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last Updated: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
              style: AppTextStyles.caption.copyWith(color: AppColors.gray500),
            ),
            const SizedBox(height: 24),
            
            _buildSection('1. Information We Collect', [
              '• Personal Information: Name, email address, phone number when you register',
              '• Usage Data: How you use our app and features',
              '• Device Information: Device type, operating system, unique device identifiers',
              '• Location Data: With your permission, to provide location-based features',
              '• Carbon Footprint Data: Your tracked carbon emissions and eco-activities'
            ]),
            
            const SizedBox(height: 20),
            
            _buildSection('2. How We Use Your Information', [
              '• To provide and maintain our services',
              '• To notify you about changes to our services',
              '• To allow you to participate in interactive features',
              '• To provide customer support',
              '• To gather analysis or valuable information to improve our services',
              '• To monitor the usage of our services',
              '• To detect, prevent and address technical issues'
            ]),
            
            const SizedBox(height: 20),
            
            _buildSection('3. Data Security', [
              'We implement appropriate technical and organizational security measures to protect your personal information. However, no method of transmission over the Internet or electronic storage is 100% secure.'
            ]),
            
            const SizedBox(height: 20),
            
            _buildSection('4. Your Data Protection Rights', [
              'You have the right to:',
              '• Access your personal data',
              '• Correct inaccurate data',
              '• Request deletion of your data',
              '• Object to processing of your data',
              '• Request transfer of your data',
              '• Withdraw consent at any time'
            ]),
            
            const SizedBox(height: 20),
            
            _buildSection('5. Third-Party Services', [
              'We may employ third-party companies and individuals to facilitate our services, provide services on our behalf, or assist us in analyzing how our services are used.'
            ]),
            
            const SizedBox(height: 20),
            
            _buildSection('6. Changes to This Policy', [
              'We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page.'
            ]),
            
            const SizedBox(height: 20),
            
            _buildSection('7. Contact Us', [
              'If you have any questions about this Privacy Policy, please contact us:',
              'Email: privacy@sustainableliving.com',
              'Address: 123 Eco Street, Green City, GC 12345'
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<String> content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.h5.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...content.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            item,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.gray700,
            ),
          ),
        )).toList(),
      ],
    );
  }
}