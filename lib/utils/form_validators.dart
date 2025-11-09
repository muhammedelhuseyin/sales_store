// lib/utils/form_validators.dart

import 'package:sales_store/constants/app_constants.dart';

class FormValidators {
  // Email Validator
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.emailEmpty;
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return AppStrings.emailInvalid;
    }
    return null;
  }

  // Password Validator
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.passwordEmpty;
    }
    if (value.length < 6) {
      return AppStrings.passwordShort;
    }
    return null;
  }

  // Name Validator
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.nameEmpty;
    }
    return null;
  }

  // Phone Validator
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.phoneEmpty;
    }
    final numberPart = value.split(' ').last;
    if (numberPart.length > 10) {
      return AppStrings.phoneExceed;
    }
    if (!RegExp(r'^\+?[0-9\s]+$').hasMatch(value)) {
      return AppStrings.phoneInvalid;
    }
    return null;
  }
    
  // Confirm Password Validator
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return AppStrings.confirmPasswordEmpty;
    }
    if (value != password) {
      return AppStrings.passwordsNotMatch;
    }
    return null;
  }

  // Generic Required Field Validator
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return "$fieldName cannot be empty.";
    }
    return null;
  }
}