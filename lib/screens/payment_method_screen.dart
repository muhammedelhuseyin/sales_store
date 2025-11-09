// lib/screens/payment_method_screen.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sales_store/screens/card_input_screen.dart';
import 'package:sales_store/screens/shipping_address_screen.dart';
import 'package:sales_store/widgets/container_button_modal.dart';
import 'package:sales_store/constants/app_constants.dart';
import 'package:sales_store/utils/dialog_helper.dart';

class PaymentMethodScreen extends StatefulWidget {
  final int totalPrice;

  const PaymentMethodScreen({
    Key? key,
    required this.totalPrice,
  }) : super(key: key);

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  int _type = 1;
  Map<String, dynamic>? _creditCardData;
  bool _isLoading = true;
  String? _userId;

  static const int _shippingFee = 45;

  @override
  void initState() {
    super.initState();
    _initializeUserId();
  }

  Future<void> _initializeUserId() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        setState(() => _userId = user.uid);
        await _fetchCreditCardData(user.uid);
      } else {
        debugPrint(AppStrings.noUserSignedIn);
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("Error while retrieving User ID: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchCreditCardData(String userId) async {
    try {
      final userSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      if (userSnapshot.exists) {
        setState(() {
          _creditCardData = userSnapshot.data() as Map<String, dynamic>?;
          _isLoading = false;
        });

        if (_creditCardData?['card_number'] == null) {
          debugPrint("Warning: 'card_number' field is missing in user data.");
        }
      } else {
        debugPrint("No document found for userId: $userId");
        setState(() => _isLoading = false);
      }
    } catch (error) {
      debugPrint("Error fetching credit card data: $error");
      setState(() => _isLoading = false);
    }
  }

  void _handleRadio(Object? value) {
    if (value == 2 || value == 3) {
      DialogHelper.showInfo(
        context,
        AppStrings.optionInDevelopment,
        AppStrings.optionInDevelopmentDesc,
      );
    } else {
      setState(() => _type = value as int);
    }
  }

  Future<void> _handleConfirmPayment() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('totalPrice', widget.totalPrice + _shippingFee);
      
      if (_userId != null) {
        await prefs.setString('userName', "User Name Placeholder");
      }

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ShippingAddress(),
          ),
        );
      }
    } catch (e) {
      debugPrint("Error saving payment data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.paymentMethod),
        leading: const BackButton(),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spacing20),
            child: Column(
              children: [
                const SizedBox(height: AppSizes.spacing20),
                _buildPaymentOption(
                  size: size,
                  value: 2,
                  label: AppStrings.amazonPay,
                  imagePath: "images/amazon.png",
                  showEditButton: false,
                ),
                const SizedBox(height: AppSizes.spacing15),
                _buildPaymentOption(
                  size: size,
                  value: 1,
                  label: AppStrings.creditCard,
                  imagePath: "images/master.png",
                  showEditButton: true,
                  isCreditCardOption: true,
                ),
                const SizedBox(height: AppSizes.spacing15),
                _buildPaymentOption(
                  size: size,
                  value: 3,
                  label: AppStrings.paypal,
                  imagePath: "images/paypal.png",
                  showEditButton: false,
                ),
                const SizedBox(height: AppSizes.spacing30),
                _buildSummary(),
                const SizedBox(height: AppSizes.spacing30),
                InkWell(
                  onTap: _handleConfirmPayment,
                  child: ContainerButtonModal(
                    itext: AppStrings.confirmPayment,
                    containerWidth: size.width,
                    bgColor: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOption({
    required Size size,
    required int value,
    required String label,
    required String imagePath,
    required bool showEditButton,
    bool isCreditCardOption = false,
  }) {
    final isSelected = _type == value;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacing10),
      width: size.width,
      height: 130,
      margin: const EdgeInsets.only(right: AppSizes.spacing20),
      decoration: BoxDecoration(
        border: Border.all(
          width: isSelected ? 1.5 : 0.5,
          color: isSelected ? AppColors.primary : Colors.grey,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
        color: AppColors.white,
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.2),
                  spreadRadius: 3,
                  blurRadius: 5,
                ),
              ]
            : [],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Radio(
                value: value,
                groupValue: _type,
                onChanged: _handleRadio,
                activeColor: AppColors.primary,
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? AppColors.black : Colors.grey,
                ),
              ),
              const Spacer(),
              Image.asset(imagePath, width: 50, height: 50),
              if (showEditButton) _buildEditButton(),
            ],
          ),
          if (isCreditCardOption) _buildCreditCardInfo(),
        ],
      ),
    );
  }

  Widget _buildEditButton() {
    return TextButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) =>  CardInputScreen()),
        );
      },
      child: const Text(
        AppStrings.edit,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildCreditCardInfo() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.only(left: 50, top: 10),
        child: CircularProgressIndicator(),
      );
    }

    if (_creditCardData != null) {
      return Padding(
        padding: const EdgeInsets.only(
          left: AppSizes.spacing10,
          top: AppSizes.spacing10,
          right: AppSizes.spacing10,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppSizes.spacing10),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(AppSizes.spacing5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.credit_card, size: 16, color: Colors.grey),
                  const SizedBox(width: AppSizes.spacing8),
                  Text(
                    _getMaskedCardNumber(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.spacing5),
              Row(
                children: [
                  const Icon(Icons.date_range, size: 16, color: Colors.grey),
                  const SizedBox(width: AppSizes.spacing8),
                  Text(
                    "${AppStrings.expiry}: ${_creditCardData!['expiry_date'] ?? 'N/A'}",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return const Padding(
      padding: EdgeInsets.only(left: AppSizes.spacing10, top: AppSizes.spacing10),
      child: Text(
        AppStrings.noCardDataFound,
        style: TextStyle(fontSize: 12, color: AppColors.primary),
      ),
    );
  }

  String _getMaskedCardNumber() {
    final cardNumber = _creditCardData!['card_number'];
    if (cardNumber != null && cardNumber.length >= 4) {
      return "**** **** **** ${cardNumber.substring(cardNumber.length - 4)}";
    }
    return 'N/A';
  }

  Widget _buildSummary() {
    return Column(
      children: [
        _buildSummaryRow(
          AppStrings.subTotal,
          "TL ${widget.totalPrice}",
        ),
        _buildSummaryRow(
          AppStrings.shippingFee,
          "TL $_shippingFee",
        ),
        const Divider(),
        _buildSummaryRow(
          AppStrings.totalPayment,
          "TL ${widget.totalPrice + _shippingFee}",
          isBold: true,
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: isBold ? AppColors.black : Colors.grey,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: isBold ? AppColors.primary : AppColors.black,
          ),
        ),
      ],
    );
  }
}