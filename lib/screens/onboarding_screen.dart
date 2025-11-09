// lib/screens/onboarding_screen.dart

import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:sales_store/screens/login_screen.dart';
import 'package:sales_store/constants/app_constants.dart';
import 'package:sales_store/config/app_theme.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return IntroductionScreen(
      globalBackgroundColor: AppColors.background,
      pages: [
        _buildPage(
          AppStrings.onboarding1Title,
          AppStrings.onboarding1Body,
          AppImages.onboarding1,
          context,
        ),
        _buildPage(
          AppStrings.onboarding2Title,
          AppStrings.onboarding2Body,
          AppImages.onboarding2,
          context,
        ),
        _buildFinalPage(context),
      ],
      showSkipButton: false,
      showDoneButton: false,
      showBackButton: true,
      back: const Icon(Icons.arrow_back_ios, color: AppColors.primary),
      next: const Icon(Icons.arrow_forward_ios, color: AppColors.primary),
      dotsDecorator: AppTheme.dotsDecorator,
    );
  }

  // بناء صفحة عادية
  PageViewModel _buildPage(
    String title,
    String body,
    String imagePath,
    BuildContext context,
  ) {
    return PageViewModel(
      title: "",
      bodyWidget: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: AppSizes.spacing60),
            _buildAnimatedImage(imagePath, context),
            const SizedBox(height: AppSizes.spacing30),
            Text(
              title,
              style: AppTheme.onboardingTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.spacing15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacing20),
              child: Text(
                body,
                style: AppTheme.onboardingBody,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
      decoration: AppTheme.pageDecoration,
    );
  }

  // بناء الصفحة الأخيرة مع الزر
  PageViewModel _buildFinalPage(BuildContext context) {
    return PageViewModel(
      title: "",
      bodyWidget: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              AppStrings.onboarding3Title,
              style: AppTheme.onboardingTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.spacing15),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSizes.spacing20),
              child: Text(
                AppStrings.onboarding3Body,
                style: AppTheme.onboardingBody,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSizes.spacing25),
            _buildAnimatedImage(AppImages.onboarding3, context),
            const SizedBox(height: AppSizes.spacing40),
            _buildStartButton(context),
          ],
        ),
      ),
      decoration: AppTheme.pageDecoration,
    );
  }

  // صورة متحركة
  Widget _buildAnimatedImage(String path, BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: AppSizes.animationDuration),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 30),
            child: child,
          ),
        );
      },
      child: Image.asset(
        path,
        width: MediaQuery.of(context).size.width * 0.65,
      ),
    );
  }

  // زر البداية
  Widget _buildStartButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      },
      style: AppTheme.primaryButton,
      child: const Text(
        AppStrings.startShopping,
        style: AppTheme.buttonText,
      ),
    );
  }
}