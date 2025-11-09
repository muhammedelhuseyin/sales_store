// lib/screens/signup_screen.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sales_store/screens/login_screen.dart';
import 'package:sales_store/widgets/custom_text_field.dart';
import 'package:sales_store/widgets/custom_buttons.dart';
import 'package:sales_store/widgets/phone_field_widget.dart';
import 'package:sales_store/utils/form_validators.dart';
import 'package:sales_store/constants/app_constants.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<bool> _emailExists(String email) async {
    try {
      final signInMethods = await FirebaseAuth.instance.fetchSignInMethodsForEmail(email);
      return signInMethods.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    // Check if email already exists
    bool emailAlreadyExists = await _emailExists(email);
    if (emailAlreadyExists) {
      setState(() => _isLoading = false);
      _showError(AppStrings.emailInUse);
      return;
    }

    try {
      // Create user with email and password
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Store user data in Firestore
      await FirebaseFirestore.instance.collection('users').doc(userCredential.user?.uid).set({
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': email,
        'uid': userCredential.user?.uid,
      });

      // Send verification email
      await userCredential.user?.sendEmailVerification();

      if (mounted) {
        _showSuccessDialog();
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _isLoading = false);
      String errorMessage;
      if (e.code == 'weak-password') {
        errorMessage = AppStrings.weakPassword;
      } else {
        errorMessage = e.message ?? AppStrings.unexpectedError;
      }
      if (mounted) {
        _showError(errorMessage);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        _showError(AppStrings.unexpectedError);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.accountCreated),
        content: const Text(AppStrings.accountCreatedMessage),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
            child: const Text(AppStrings.ok),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 100),
                Image.asset(AppImages.loginLogo),
                const SizedBox(height: AppSizes.spacing60),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacing25),
                  child: _buildSignupForm(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSignupForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Name Field
          CustomTextField(
            controller: _nameController,
            labelText: AppStrings.enterName,
            prefixIcon: Icons.person,
            validator: FormValidators.validateName,
          ),
          const SizedBox(height: AppSizes.spacing15),

          // Phone Field
          PhoneFieldWidget(
            controller: _phoneController,
            validator: FormValidators.validatePhone,
          ),
          const SizedBox(height: AppSizes.spacing15),

          // Email Field
          CustomTextField(
            controller: _emailController,
            labelText: AppStrings.enterEmail,
            prefixIcon: Icons.email,
            keyboardType: TextInputType.emailAddress,
            validator: FormValidators.validateEmail,
          ),
          const SizedBox(height: AppSizes.spacing15),

          // Password Field
          CustomTextField(
            controller: _passwordController,
            labelText: AppStrings.enterPassword,
            prefixIcon: Icons.lock,
            obscureText: !_isPasswordVisible,
            validator: FormValidators.validatePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () {
                setState(() => _isPasswordVisible = !_isPasswordVisible);
              },
            ),
          ),
          const SizedBox(height: AppSizes.spacing15),

          // Confirm Password Field
          CustomTextField(
            controller: _confirmPasswordController,
            labelText: AppStrings.confirmPassword,
            prefixIcon: Icons.lock,
            obscureText: !_isConfirmPasswordVisible,
            validator: (value) => FormValidators.validateConfirmPassword(
              value,
              _passwordController.text,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () {
                setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible);
              },
            ),
          ),
          const SizedBox(height: AppSizes.spacing25),

          // Sign Up Button
          PrimaryButton(
            text: AppStrings.signUp,
            onPressed: _registerUser,
            isLoading: _isLoading,
          ),
          const SizedBox(height: AppSizes.spacing25),

          // Login Link
          _buildLoginLink(),
        ],
      ),
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          AppStrings.alreadyHaveAccount,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppSizes.fontMedium,
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
          },
          child: const Text(
            AppStrings.login,
            style: TextStyle(
              color: AppColors.primary,
              fontSize: AppSizes.fontMedium,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}