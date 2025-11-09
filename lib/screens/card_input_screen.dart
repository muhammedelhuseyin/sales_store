// lib/screens/card_input_screen.dart

import 'package:flutter/material.dart';
import 'package:flutterme_credit_card/flutterme_credit_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sales_store/constants/app_constants.dart';

class CardInputScreen extends StatefulWidget {
  const CardInputScreen({Key? key}) : super(key: key);

  @override
  State<CardInputScreen> createState() => _CardInputScreenState();
}

class _CardInputScreenState extends State<CardInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController();
  final _expiryDateController = TextEditingController();
  final _cardHolderNameController = TextEditingController();
  final _cvvController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryDateController.dispose();
    _cardHolderNameController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _isLoading ? () async => false : null,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.enterCardInfo),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spacing16),
            child: Column(
              children: [
                _buildCreditCard(),
                const SizedBox(height: AppSizes.spacing20),
                _buildForm(),
                const SizedBox(height: AppSizes.spacing20),
                _buildSaveButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCreditCard() {
    return FMCreditCard(
      number: _cardNumberController.text,
      numberMaskType: FMMaskType.first4Last4,
      cvv: _cvvController.text,
      cvvMaskType: FMMaskType.full,
      validThru: _expiryDateController.text,
      validThruMaskType: FMMaskType.none,
      holder: _cardHolderNameController.text,
      color: AppColors.primary,
      borderRadius: const BorderRadius.all(
        Radius.circular(AppSizes.spacing15),
      ),
      boxShadow: const [
        BoxShadow(
          color: Colors.black26,
          offset: Offset(0, 4),
          blurRadius: 10.0,
        )
      ],
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          FMHolderField(
            controller: _cardHolderNameController,
            cursorColor: Colors.blue,
            decoration: const InputDecoration(
              labelText: AppStrings.cardHolder,
              hintText: "",
            ),
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: AppSizes.spacing20),
          FMNumberField(
            controller: _cardNumberController,
            cursorColor: Colors.blue,
            decoration: const InputDecoration(
              labelText: AppStrings.cardNumber,
              hintText: AppStrings.cardNumberHint,
            ),
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: AppSizes.spacing20),
          Row(
            children: [
              Flexible(
                child: FMValidThruField(
                  controller: _expiryDateController,
                  cursorColor: Colors.blue,
                  decoration: const InputDecoration(
                    labelText: AppStrings.validThru,
                    hintText: AppStrings.validThruHint,
                  ),
                  onChanged: (value) => setState(() {}),
                ),
              ),
              const SizedBox(width: AppSizes.spacing10),
              Flexible(
                child: FMCvvField(
                  controller: _cvvController,
                  cursorColor: Colors.blue,
                  decoration: const InputDecoration(
                    labelText: AppStrings.cvv,
                    hintText: AppStrings.cvvHint,
                  ),
                  onChanged: (value) => setState(() {}),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    if (_isLoading) {
      return const CircularProgressIndicator();
    }

    return ElevatedButton(
      onPressed: _handleSaveCard,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        padding: const EdgeInsets.symmetric(
          horizontal: 32,
          vertical: AppSizes.spacing16,
        ),
      ),
      child: const Text(
        AppStrings.saveCardInfo,
        style: TextStyle(fontSize: 16, color: AppColors.white),
      ),
    );
  }

  Future<void> _handleSaveCard() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      await _saveCardInfo();
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveCardInfo() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        if (mounted) {
          _showSnackBar(AppStrings.userNotLoggedIn, isError: true);
        }
        return;
      }

      final userDoc = FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid);

      if ((await userDoc.get()).exists) {
        await userDoc.update({
          'card_number': _cardNumberController.text.replaceAll(' ', ''),
          'expiry_date': _expiryDateController.text,
          'cvv': _cvvController.text,
          'holder_name': _cardHolderNameController.text,
        });

        if (mounted) {
          _showSnackBar(AppStrings.cardInfoUpdated);
          Navigator.pop(context);
        }
      } else {
        if (mounted) {
          _showSnackBar(AppStrings.userNotFound, isError: true);
        }
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('${AppStrings.errorUpdatingCard}: $e', isError: true);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error : Icons.check_circle,
              color: AppColors.white,
            ),
            const SizedBox(width: AppSizes.spacing10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: AppColors.white),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? AppColors.primary : Colors.green,
        action: SnackBarAction(
          label: AppStrings.dismiss,
          textColor: AppColors.white,
          onPressed: () {},
        ),
      ),
    );
  }
}