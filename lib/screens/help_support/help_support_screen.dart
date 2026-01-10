import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../constants/colors.dart';
import '../../constants/text_styles.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Help & Support', style: AppTextStyles.h4),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.help_outline,
                  size: 40,
                  color: AppColors.primary,
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            Text(
              'How can we help you?',
              style: AppTextStyles.h4.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'Find answers to common questions or get in touch with our support team',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.gray600,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 32),
            
            Text(
              'Frequently Asked Questions',
              style: AppTextStyles.h5.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),
            
            _buildFAQItem(
              'How do I track my carbon footprint?',
              'Go to the Carbon Tracker section and log your daily activities. The app will automatically calculate your carbon emissions based on the data you provide.'
            ),
            
            _buildFAQItem(
              'How are eco points calculated?',
              'Eco points are awarded based on various sustainable activities you perform. Each activity has a point value based on its environmental impact reduction.'
            ),
            
            _buildFAQItem(
              'Can I sync data across multiple devices?',
              'Yes! Your data is securely stored in the cloud. Simply log in with your account on any device to access your data.'
            ),
            
            _buildFAQItem(
              'How do challenges work?',
              'Challenges are time-bound activities that encourage sustainable habits. Complete them to earn bonus points and achievements.'
            ),
            
            _buildFAQItem(
              'Is my data secure?',
              'We take data security seriously. All your personal data is encrypted and stored securely. Read our Privacy Policy for more details.'
            ),
            
            const SizedBox(height: 32),
            
            Text(
              'Contact Support',
              style: AppTextStyles.h5.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),
            
            _buildContactCard(
              Icons.email,
              'Email Support',
              'support@sustainableliving.com',
              () => _launchEmail(),
            ),
            
            _buildContactCard(
              Icons.phone,
              'Phone Support',
              '+1 (555) 123-4567',
              () => _launchPhone(),
            ),
            
            _buildContactCard(
              Icons.chat,
              'Live Chat',
              'Available 9 AM - 6 PM EST',
              () => _openLiveChat(),
            ),
            
            _buildContactCard(
              Icons.forum,
              'Community Forum',
              'Get help from other users',
              () => _openForum(),
            ),
            
            const SizedBox(height: 32),
            
            Text(
              'Quick Links',
              style: AppTextStyles.h5.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),
            
            _buildQuickLink('📖 User Guide'),
            _buildQuickLink('📝 Terms of Service'),
            _buildQuickLink('🔒 Privacy Policy'),
            _buildQuickLink('📢 Feedback'),
            _buildQuickLink('🔄 App Updates'),
            
            const SizedBox(height: 32),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Response Time: We aim to respond to all inquiries within 24 hours during business days.',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.gray600),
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

  Widget _buildFAQItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        collapsedBackgroundColor: AppColors.gray100,
        backgroundColor: AppColors.gray50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        title: Text(
          question,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.gray800,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.gray600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
        trailing: Icon(Icons.chevron_right, color: AppColors.gray400),
        onTap: onTap,
      ),
    );
  }

  Widget _buildQuickLink(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.chevron_right, color: AppColors.primary),
        title: Text(
          text,
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.gray700),
        ),
        onTap: () {},
      ),
    );
  }

  Future<void> _launchEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'support@sustainableliving.com',
    );
    
    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    }
  }

  Future<void> _launchPhone() async {
    final Uri phoneLaunchUri = Uri(
      scheme: 'tel',
      path: '+15551234567',
    );
    
    if (await canLaunchUrl(phoneLaunchUri)) {
      await launchUrl(phoneLaunchUri);
    }
  }

  void _openLiveChat() {
    Get.snackbar(
      'Live Chat',
      'Opening live chat...',
      backgroundColor: AppColors.primary,
      colorText: Colors.white,
    );
  }

  void _openForum() {
    Get.snackbar(
      'Community Forum',
      'Redirecting to community forum...',
      backgroundColor: AppColors.primary,
      colorText: Colors.white,
    );
  }
}