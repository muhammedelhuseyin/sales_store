// lib/screens/order_success_screen.dart

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:sales_store/screens/confirmed_orders_screen.dart';
import 'package:sales_store/screens/navigation_screen.dart';
import 'package:sales_store/widgets/container_button_modal.dart';
import 'package:sales_store/constants/app_constants.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildSuccessMessage(),
          const SizedBox(height: AppSizes.spacing40),
          _buildContinueShoppingButton(context),
          _buildGoToOrdersButton(context),
        ],
      ),
    );
  }

  Widget _buildSuccessMessage() {
    return Column(
      children: [
        Lottie.asset(
          'images/sec.json',
          width: 200,
          height: 200,
          fit: BoxFit.cover,
        ),
        const SizedBox(height: AppSizes.spacing15),
        const Text(
          AppStrings.success,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: AppSizes.spacing20),
        const Text(
          AppStrings.orderWillBeDelivered,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.black,
          ),
        ),
        const Text(
          AppStrings.thankYou,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildContinueShoppingButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.spacing20),
      child: InkWell(
        onTap: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const NavigationScreen(),
            ),
          );
        },
        child: ContainerButtonModal(
          itext: AppStrings.continueShopping,
          containerWidth: MediaQuery.of(context).size.width,
          bgColor: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildGoToOrdersButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacing20),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ConfirmedOrdersScreen(),
            ),
          );
        },
        child: ContainerButtonModal(
          itext: AppStrings.goToConfirmedProducts,
          containerWidth: MediaQuery.of(context).size.width,
          bgColor: AppColors.primary,
        ),
      ),
    );
  }
}