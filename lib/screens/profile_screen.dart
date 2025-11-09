// lib/screens/profile_screen.dart

import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sales_store/screens/personal_info_screen.dart';
import 'package:sales_store/screens/settings_screen.dart';
import 'package:sales_store/screens/confirmed_orders_screen.dart';
import 'package:sales_store/constants/app_constants.dart';
import 'package:sales_store/utils/dialog_helper.dart';

class ProfileScreen extends StatefulWidget {
  final String userId;

  const ProfileScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _googleSignIn = GoogleSignIn();
  final _picker = ImagePicker();
  String _profileImageUrl = '';
  bool _isUploadingImage = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3F2),
      appBar: _buildAppBar(),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(widget.userId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text(AppStrings.errorLoadingData));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text(AppStrings.userNotFound));
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;
          return _buildProfileBody(userData);
        },
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFFFF3F2),
      title: const Text(
        AppStrings.profile,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
      centerTitle: true,
      elevation: 0,
    );
  }

  Widget _buildProfileBody(Map<String, dynamic> userData) {
    final name = userData['name'] ?? AppStrings.unknownUser;
    final jobTitle = userData['job_title'] ?? AppStrings.noJobTitle;
    final currentProfileImageUrl = userData['profile_image'] ?? '';

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: AppSizes.spacing20),
          _buildProfileImage(currentProfileImageUrl),
          const SizedBox(height: AppSizes.spacing15),
          _buildUserInfo(name, jobTitle),
          const SizedBox(height: AppSizes.spacing25),
          _buildVerificationStatus(),
          const SizedBox(height: AppSizes.spacing25),
          _buildMenuList(),
          const SizedBox(height: AppSizes.spacing20),
        ],
      ),
    );
  }

  Widget _buildProfileImage(String currentImageUrl) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.2),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: CircleAvatar(
  radius: 52,
  backgroundImage: _profileImageUrl.isNotEmpty
      ? FileImage(File(_profileImageUrl))
      : (currentImageUrl.isNotEmpty
          ? NetworkImage(currentImageUrl)
          : null),
  child: _profileImageUrl.isEmpty && currentImageUrl.isEmpty
      ? Icon(
          Icons.person_rounded,
          size: 60,
          color: AppColors.primary.withOpacity(0.5),
        )
      : null,
),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: _isUploadingImage ? null : _pickImage,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.4),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: _isUploadingImage
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.white,
                        ),
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.edit,
                      color: AppColors.white,
                      size: 20,
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserInfo(String name, String jobTitle) {
    return Column(
      children: [
        Text(
          name,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          jobTitle,
          style: TextStyle(
            color: AppColors.primary.withOpacity(0.7),
            fontSize: 15,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildVerificationStatus() {
    return FutureBuilder<User?>(
      future: FirebaseAuth.instance.currentUser != null
          ? Future.value(FirebaseAuth.instance.currentUser)
          : null,
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox.shrink();
        }
        if (authSnapshot.hasError || authSnapshot.data == null) {
          return const SizedBox.shrink();
        }

        final user = authSnapshot.data!;
        final isVerified = user.emailVerified;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacing16),
          child: Container(
            padding: const EdgeInsets.all(AppSizes.spacing16),
            decoration: BoxDecoration(
              color: isVerified
                  ? Colors.green.withOpacity(0.1)
                  : AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
              border: Border.all(
                color: isVerified
                    ? Colors.green.withOpacity(0.3)
                    : AppColors.primary.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isVerified ? Icons.verified_user : Icons.info_outline,
                  color: isVerified ? Colors.green : AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: AppSizes.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isVerified
                            ? AppStrings.accountVerified
                            : AppStrings.accountNotVerified,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isVerified ? Colors.green : AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isVerified
                            ? 'حسابك آمن ومحقق'
                            : 'يرجى التحقق من بريدك الإلكتروني',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isVerified)
                  ElevatedButton.icon(
                    onPressed: () => _sendVerificationEmail(user),
                    icon: const Icon(Icons.mail_outline, size: 18),
                    label: const Text(
                      AppStrings.verifyEmail,
                      style: TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusLarge),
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

  Widget _buildMenuList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacing16),
      child: Column(
        children: [
          _buildMenuCard(
            icon: Icons.settings_rounded,
            title: AppStrings.settings,
            subtitle: 'تخصيص إعداداتك',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      SettingsScreen(userId: widget.userId),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildMenuCard(
            icon: Icons.person_outline_rounded,
            title: AppStrings.personalInfo,
            subtitle: 'معلوماتك الشخصية',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      PersonalInfoScreen(userId: widget.userId),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildMenuCard(
            icon: Icons.shopping_bag_rounded,
            title: AppStrings.myPurchases,
            subtitle: 'طلباتك المؤكدة',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ConfirmedOrdersScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Divider(
            color: AppColors.primary.withOpacity(0.2),
            thickness: 2,
          ),
          const SizedBox(height: 12),
          _buildMenuCard(
            icon: Icons.logout_rounded,
            title: AppStrings.logOut,
            subtitle: 'تسجيل الخروج من الحساب',
            onTap: _confirmLogout,
            isDangerous: true,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    bool isDangerous = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacing16,
            vertical: AppSizes.spacing15,
          ),
          decoration: BoxDecoration(
            color: isDangerous
                ? Colors.red.withOpacity(0.05)
                : AppColors.white,
            borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
            border: Border.all(
              color: isDangerous
                  ? Colors.red.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.1),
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDangerous
                      ? Colors.red.withOpacity(0.15)
                      : AppColors.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: isDangerous ? Colors.red : AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSizes.spacing16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDangerous
                            ? Colors.red
                            : Colors.black87,
                      ),
                    ),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[500],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: isDangerous
                    ? Colors.red.withOpacity(0.5)
                    : Colors.grey.withOpacity(0.5),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendVerificationEmail(User user) async {
    try {
      await user.sendEmailVerification();
      if (mounted) {
        DialogHelper.showSuccess(
          context,
          AppStrings.emailSent,
          AppStrings.checkEmailVerification,
        );
      }
    } catch (e) {
      if (mounted) {
        DialogHelper.showError(
          context,
          AppStrings.error,
          AppStrings.failedToSendEmail,
        );
      }
    }
  }

  void _confirmLogout() {
    DialogHelper.showWarning(
      context,
      AppStrings.confirmLogout,
      AppStrings.confirmLogoutDesc,
      btnOkText: AppStrings.logOut,
      btnCancelText: AppStrings.cancel,
      onOkPress: _handleLogout,
      onCancelPress: () {},
    );
  }

  Future<void> _handleLogout() async {
    try {
      if (await _googleSignIn.isSignedIn()) {
        await _googleSignIn.signOut();
      }
      await FirebaseAuth.instance.signOut();

      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    } catch (e) {
      if (mounted) {
        DialogHelper.showError(
          context,
          AppStrings.error,
          AppStrings.failedToLogout,
        );
      }
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _profileImageUrl = image.path;
        _isUploadingImage = true;
      });

      // محاكاة تأخير التحميل
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        setState(() {
          _isUploadingImage = false;
        });
      }
    }
  }
}