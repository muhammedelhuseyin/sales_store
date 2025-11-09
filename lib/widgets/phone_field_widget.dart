import 'package:flutter/material.dart';
import 'package:country_picker/country_picker.dart';
import 'package:sales_store/constants/app_constants.dart';

class PhoneFieldWidget extends StatefulWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const PhoneFieldWidget({
    super.key,
    required this.controller,
    this.validator,
  });

  @override
  State<PhoneFieldWidget> createState() => _PhoneFieldWidgetState();
}

class _PhoneFieldWidgetState extends State<PhoneFieldWidget> {
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildCountryCodePicker(),
        const SizedBox(width: AppSizes.spacing12),
        Expanded(child: _buildPhoneField()),
      ],
    );
  }

  Widget _buildCountryCodePicker() {
    return GestureDetector(
      onTap: _showCountryPicker,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSizes.spacing12,
          horizontal: AppSizes.spacing16,
        ),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          border: Border.all(color: Colors.grey[400]!),
          borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
        ),
        child: Row(
          children: [
            const Icon(Icons.flag, color: Colors.blue),
            const SizedBox(width: AppSizes.spacing8),
            Text(
              _getCountryCode(),
              style: const TextStyle(
                fontSize: AppSizes.spacing16,
                color: AppColors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Icon(Icons.arrow_drop_down, color: AppColors.black),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: widget.controller,
      keyboardType: TextInputType.phone,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: AppStrings.enterPhone,
        labelStyle: const TextStyle(color: Colors.grey),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),
        prefixIcon: const Icon(Icons.phone, color: Colors.grey),
      ),
      validator: widget.validator,
      onChanged: _onPhoneChanged,
    );
  }

  String _getCountryCode() {
    if (widget.controller.text.isNotEmpty) {
      return widget.controller.text.split(' ')[0];
    }
    return '+90';
  }

  void _showCountryPicker() {
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      onSelect: (Country country) {
        setState(() {
          widget.controller.text = '+${country.phoneCode} ';
          widget.controller.selection = TextSelection.fromPosition(
            TextPosition(offset: widget.controller.text.length),
          );
        });
      },
    );
  }

  void _onPhoneChanged(String value) {
    final parts = value.split(' ');
    if (parts.length > 1) {
      final countryCode = parts.first;
      final numberPart = parts.last;
      if (numberPart.length > 10) {
        final trimmedNumber = numberPart.substring(0, 10);
        widget.controller.text = '$countryCode $trimmedNumber';
        widget.controller.selection = TextSelection.fromPosition(
          TextPosition(offset: widget.controller.text.length),
        );
      }
    }
  }
}