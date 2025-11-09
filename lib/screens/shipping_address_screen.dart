// lib/screens/shipping_address_screen.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lottie/lottie.dart';
import 'package:sales_store/screens/order_confirm_screen.dart';
import 'package:sales_store/screens/add_or_update_address_screen.dart';
import 'package:sales_store/widgets/container_button_modal.dart';
import 'package:sales_store/constants/app_constants.dart';

class ShippingAddress extends StatefulWidget {
  const ShippingAddress({super.key});

  @override
  State<ShippingAddress> createState() => _ShippingAddressState();
}

class _ShippingAddressState extends State<ShippingAddress> {
  final _auth = FirebaseAuth.instance;

  String? _name;
  String? _phone;
  String? _address;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAddress();
  }

  Future<void> _fetchAddress() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          setState(() {
            _name = userDoc.data()?['name'];
            _phone = userDoc.data()?['phone'];
            _address = userDoc.data()?['address'];
            _isLoading = false;
          });
        } else {
          setState(() => _isLoading = false);
        }
      }
    } catch (error) {
      setState(() => _isLoading = false);
      debugPrint("Error fetching address: $error");
    }
  }

  Future<void> _navigateToAddOrUpdateAddress() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddOrUpdateAddressScreen(
          name: _name,
          phone: _phone,
          address: _address,
        ),
      ),
    );

    if (result == true) {
      _fetchAddress();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.shippingAddress),
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.black,
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spacing20),
            child: _address != null
                ? _buildAddressCard()
                : _buildEmptyState(),
          ),
        ),
      ),
    );
  }

  Widget _buildAddressCard() {
    return Column(
      children: [
        Card(
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.spacing10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spacing15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _name ?? AppStrings.noName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSizes.spacing10),
                Text(
                  _phone ?? AppStrings.noPhone,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: AppSizes.spacing10),
                Text(
                  _address ?? AppStrings.noAddress,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: AppSizes.spacing20),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                    ),
                    onPressed: _navigateToAddOrUpdateAddress,
                    child: const Text(
                      AppStrings.changeAddress,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSizes.spacing20),
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const OrderConfirmScreen(),
              ),
            );
          },
          child: ContainerButtonModal(
            itext: AppStrings.confirmOrder,
            containerWidth: MediaQuery.of(context).size.width,
            bgColor: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        const SizedBox(height: AppSizes.spacing20),
        Lottie.asset(
          'images/emptyy.json',
          width: 500,
          height: 300,
          fit: BoxFit.cover,
        ),
        const SizedBox(height: AppSizes.spacing50),
        const Text(
          AppStrings.addEmailMessage,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 25,
          ),
        ),
        const SizedBox(height: AppSizes.spacing50),
        InkWell(
          onTap: _navigateToAddOrUpdateAddress,
          child: ContainerButtonModal(
            itext: AppStrings.addAddress,
            containerWidth: MediaQuery.of(context).size.width,
            bgColor: AppColors.primary,
          ),
        ),
      ],
    );
  }
}