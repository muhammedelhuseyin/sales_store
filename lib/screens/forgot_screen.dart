// lib/screens/forgot_screen.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sales_store/constants/app_constants.dart';
import 'package:sales_store/utils/dialog_helper.dart';
import 'package:sales_store/utils/form_validators.dart';
import 'package:sales_store/widgets/custom_buttons.dart';

class ForgotScreen extends StatefulWidget {
  const ForgotScreen({super.key});

  @override
  State<ForgotScreen> createState() => _ForgotScreenState();
}

class _ForgotScreenState extends State<ForgotScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendPasswordResetEmail() async {
    String email = _emailController.text.trim();

    // التحقق من أن البريد الإلكتروني غير فارغ
    if (email.isEmpty) {
      DialogHelper.showInfo(
        context,
        AppStrings.missingEmail,
        AppStrings.missingEmailDesc,
      );
      return;
    }

    // التحقق من صحة تنسيق البريد الإلكتروني
    String? emailValidation = FormValidators.validateEmail(email);
    if (emailValidation != null) {
      DialogHelper.showWarning(
        context,
        AppStrings.invalidEmailTitle,
        AppStrings.invalidEmailDesc,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // تحقق من وجود البريد الإلكتروني في Firebase
      await FirebaseAuth.instance.fetchSignInMethodsForEmail(email);

      // إرسال رابط إعادة التعيين
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      if (mounted) {
        setState(() => _isLoading = false);
        
        // إظهار رسالة نجاح
        DialogHelper.showSuccess(
          context,
          AppStrings.success,
          AppStrings.passwordResetSent,
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _isLoading = false);
      
      if (e.code == 'user-not-found') {
        DialogHelper.showWarning(
          context,
          AppStrings.userNotFoundTitle,
          AppStrings.userNotFoundDesc,
        );
      } else {
        DialogHelper.showError(
          context,
          AppStrings.error,
          'An error occurred: ${e.message}',
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      
      DialogHelper.showError(
        context,
        AppStrings.unexpectedErrorTitle,
        AppStrings.unexpectedErrorDesc,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.black,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacing15),
          child: Column(
            children: [
              const SizedBox(height: AppSizes.spacing12),
              _buildTitle(),
              const SizedBox(height: AppSizes.spacing60),
              _buildDescription(),
              const SizedBox(height: AppSizes.spacing20),
              _buildEmailField(),
              const SizedBox(height: AppSizes.spacing60),
              _buildSendButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return const Align(
      alignment: Alignment.topLeft,
      child: Text(
        AppStrings.forgotPasswordTitle,
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.bold,
          color: AppColors.black,
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return const Text(
      AppStrings.forgotPasswordDesc,
      style: TextStyle(fontSize: 15),
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: AppStrings.emailAddress,
        suffix: InkWell(
          onTap: () {
            setState(() {
              _emailController.clear();
            });
          },
          child: const Icon(
            CupertinoIcons.multiply,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildSendButton() {
    return PrimaryButton(
      text: AppStrings.sendEmail,
      onPressed: _sendPasswordResetEmail,
      isLoading: _isLoading,
    );
  }
}