// lib/config/app_theme.dart

import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:sales_store/constants/app_constants.dart';

class AppTheme {
  // Text Styles
  static const TextStyle splashTitle = TextStyle(
    color: AppColors.white,
    fontSize: AppSizes.fontXLarge,
    fontWeight: FontWeight.bold,
    fontStyle: FontStyle.italic,
  );

  static const TextStyle onboardingTitle = TextStyle(
    fontSize: AppSizes.fontLarge,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle onboardingBody = TextStyle(
    fontSize: AppSizes.fontMedium,
    color: AppColors.textSecondary,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: AppSizes.fontMedium,
    color: AppColors.white,
  );

  // Button Styles
  static ButtonStyle primaryButton = ElevatedButton.styleFrom(
    minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
    backgroundColor: AppColors.primary,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
    ),
  );

  // Dots Decorator (for IntroductionScreen)
  static DotsDecorator dotsDecorator = DotsDecorator(
    size: const Size.square(10),
    activeSize: const Size(20, 10),
    activeColor: AppColors.primary,
    color: AppColors.textLight,
    spacing: const EdgeInsets.symmetric(horizontal: AppSizes.spacing4),
    activeShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
    ),
  );

  // Page Decoration (for IntroductionScreen)
  static PageDecoration pageDecoration = const PageDecoration(
    titleTextStyle: onboardingTitle,
    bodyTextStyle: onboardingBody,
    pageColor: AppColors.background,
    imagePadding: EdgeInsets.zero,
  );
}