// lib/screens/help_and_support_screen.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sales_store/constants/app_constants.dart';

class HelpAndSupportScreen extends StatelessWidget {
  const HelpAndSupportScreen({Key? key}) : super(key: key);

  static const String _email = 'mlahasayn@gmail.com';
  static const String _phoneNumber = '+90 535 732 56 08';
  static const String _website = 'https://g.co/kgs/kYWoyPc';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3F2),
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacing16,
            vertical: AppSizes.spacing20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: AppSizes.spacing28),
              _buildSectionTitle('طرق التواصل معنا'),
              const SizedBox(height: AppSizes.spacing16),
              _buildSupportOption(
                context,
                icon: Icons.email_rounded,
                title: 'البريد الإلكتروني',
                subtitle: _email,
                color: AppColors.primary,
                onTap: () => _sendEmail(context),
              ),
              const SizedBox(height: AppSizes.spacing12),
              _buildSupportOption(
                context,
                icon: Icons.phone_rounded,
                title: 'اتصل بنا',
                subtitle: _phoneNumber,
                color: Colors.blue,
                onTap: () => _launchPhone(context),
              ),
              const SizedBox(height: AppSizes.spacing12),
              _buildSupportOption(
                context,
                icon: Icons.language_rounded,
                title: 'زيارة موقعنا',
                subtitle: 'اضغط هنا',
                color: Colors.green,
                onTap: () => _openSupportPage(context),
              ),
              const SizedBox(height: AppSizes.spacing32),
              _buildFAQSection(),
              const SizedBox(height: AppSizes.spacing20),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(context) {
    return AppBar(
      backgroundColor: const Color(0xFFFFF3F2),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: Colors.black87,
          size: AppSizes.iconMedium,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'المساعدة والدعم',
        style: TextStyle(
          color: Colors.black87,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.spacing20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.1),
            AppColors.primary.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSizes.spacing12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                ),
                child: const Icon(
                  Icons.help_outline_rounded,
                  color: AppColors.primary,
                  size: AppSizes.iconMedium,
                ),
              ),
              const SizedBox(width: AppSizes.spacing16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'كيف يمكننا مساعدتك؟',
                      style: TextStyle(
                        fontSize: AppSizes.fontMedium,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacing4),
                    Text(
                      'نحن هنا لمساعدتك 24/7',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildSupportOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacing16,
            vertical: AppSizes.spacing14,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
            border: Border.all(
              color: color.withOpacity(0.1),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSizes.spacing10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(AppSizes.radius10),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: AppSizes.iconMedium,
                ),
              ),
              const SizedBox(width: AppSizes.spacing16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: AppSizes.fontMedium,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacing4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: color.withOpacity(0.5),
                size: AppSizes.iconMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFAQSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('الأسئلة الشائعة'),
        const SizedBox(height: AppSizes.spacing16),
        _buildFAQItem(
          'كيف أتمكن من تغيير كلمة المرور؟',
          'يمكنك تغيير كلمة المرور من خلال الذهاب إلى الإعدادات ثم اختيار خيار الحساب والأمان.',
        ),
        const SizedBox(height: AppSizes.spacing12),
        _buildFAQItem(
          'كيف أتابع طلبي؟',
          'يمكنك متابعة طلبك من خلال القائمة الرئيسية واختيار "طلباتي" لمشاهدة حالة جميع طلباتك.',
        ),
        const SizedBox(height: AppSizes.spacing12),
        _buildFAQItem(
          'كيف أحذف حسابي؟',
          'لحذف حسابك، يرجى التواصل مع فريق الدعم الخاص بنا عبر البريد الإلكتروني.',
        ),
      ],
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.spacing14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        border: Border.all(
          color: Colors.grey.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: AppSizes.spacing12),
              Expanded(
                child: Text(
                  question,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spacing10),
          Padding(
            padding: const EdgeInsets.only(left: AppSizes.spacing16),
            child: Text(
              answer,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendEmail(BuildContext context) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: _email,
      queryParameters: {
        'subject': 'دعم وتساؤلات',
        'body': 'السلام عليكم ورحمة الله وبركاته\n\n',
      },
    );

    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      } else {
        if (context.mounted) {
          _showErrorDialog(context, 'لم يتمكن من فتح البريد الإلكتروني');
        }
      }
    } catch (e) {
      if (context.mounted) {
        _showErrorDialog(context, 'حدث خطأ أثناء محاولة فتح البريد الإلكتروني');
      }
    }
  }

  Future<void> _launchPhone(BuildContext context) async {
    final Uri phoneLaunchUri = Uri(
      scheme: 'tel',
      path: _phoneNumber,
    );

    try {
      if (await canLaunchUrl(phoneLaunchUri)) {
        await launchUrl(phoneLaunchUri);
      } else {
        if (context.mounted) {
          _showErrorDialog(context, 'لم يتمكن من فتح تطبيق الهاتف');
        }
      }
    } catch (e) {
      if (context.mounted) {
        _showErrorDialog(context, 'حدث خطأ أثناء محاولة فتح الهاتف');
      }
    }
  }

  Future<void> _openSupportPage(BuildContext context) async {
    final Uri websiteUri = Uri.parse(_website);

    try {
      if (await canLaunchUrl(websiteUri)) {
        await launchUrl(
          websiteUri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        if (context.mounted) {
          _showErrorDialog(context, 'لم يتمكن من فتح الموقع الإلكتروني');
        }
      }
    } catch (e) {
      if (context.mounted) {
        _showErrorDialog(context, 'حدث خطأ أثناء محاولة فتح الموقع');
      }
    }
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
          ),
          child: Container(
            padding: const EdgeInsets.all(AppSizes.spacing20),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSizes.spacing12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                  ),
                  child: const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.red,
                    size: AppSizes.iconMedium,
                  ),
                ),
                const SizedBox(height: AppSizes.spacing16),
                const Text(
                  'حدث خطأ',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: AppSizes.spacing12),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSizes.spacing20),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spacing32,
                      vertical: AppSizes.spacing12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusMedium),
                    ),
                  ),
                  child: const Text(
                    'حسناً',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}