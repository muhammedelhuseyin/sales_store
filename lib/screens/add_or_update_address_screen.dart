// lib/screens/add_or_update_address_screen.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_store/constants/app_constants.dart';
import 'package:sales_store/utils/dialog_helper.dart';

class AddOrUpdateAddressScreen extends StatefulWidget {
  final String? name;
  final String? phone;
  final String? address;

  const AddOrUpdateAddressScreen({
    Key? key,
    this.name,
    this.phone,
    this.address,
  }) : super(key: key);

  @override
  State<AddOrUpdateAddressScreen> createState() =>
      _AddOrUpdateAddressScreenState();
}

class _AddOrUpdateAddressScreenState extends State<AddOrUpdateAddressScreen> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _phoneController = TextEditingController(text: widget.phone);
    _addressController = TextEditingController(text: widget.address);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  bool _validateInputs() {
    if (_nameController.text.isEmpty) {
      DialogHelper.showError(
        context,
        AppStrings.error,
        AppStrings.fullNameRequired,
      );
      return false;
    }

    if (_phoneController.text.isEmpty ||
        !RegExp(r'^\d+$').hasMatch(_phoneController.text)) {
      DialogHelper.showError(
        context,
        AppStrings.error,
        AppStrings.validPhoneRequired,
      );
      return false;
    }

    if (_addressController.text.isEmpty) {
      DialogHelper.showError(
        context,
        AppStrings.error,
        AppStrings.addressRequired,
      );
      return false;
    }

    return true;
  }

  Future<void> _saveAddress() async {
    if (!_validateInputs()) return;

    setState(() => _isSaving = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'address': _addressController.text.trim(),
        }, SetOptions(merge: true));

        if (mounted) {
          Navigator.pop(context, true);
        }
      }
    } catch (error) {
      if (mounted) {
        DialogHelper.showError(
          context,
          AppStrings.error,
          AppStrings.failedToSaveAddress,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.addOrUpdateAddress),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.spacing20),
        child: Column(
          children: [
            _buildTextField(
              controller: _nameController,
              label: AppStrings.fullName,
              keyboardType: TextInputType.name,
            ),
            const SizedBox(height: AppSizes.spacing20),
            _buildTextField(
              controller: _phoneController,
              label: AppStrings.mobileNumber,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: AppSizes.spacing20),
            _buildTextField(
              controller: _addressController,
              label: AppStrings.address,
              keyboardType: TextInputType.streetAddress,
              maxLines: 3,
            ),
            const SizedBox(height: AppSizes.spacing30),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: label,
      ),
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: _isSaving ? null : _saveAddress,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        minimumSize: Size(MediaQuery.of(context).size.width, 50),
      ),
      child: _isSaving
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
              ),
            )
          : const Text(
              AppStrings.saveAddress,
              style: TextStyle(color: AppColors.white),
            ),
    );
  }
}