// lib/screens/order_confirm_screen.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sales_store/screens/card_input_screen.dart';
import 'package:sales_store/screens/order_success_screen.dart';
import 'package:sales_store/screens/shipping_address_screen.dart';
import 'package:sales_store/constants/app_constants.dart';

class OrderConfirmScreen extends StatefulWidget {
  const OrderConfirmScreen({Key? key}) : super(key: key);

  @override
  State<OrderConfirmScreen> createState() => _OrderConfirmScreenState();
}

class _OrderConfirmScreenState extends State<OrderConfirmScreen> {
  int _totalPrice = 0;
  String _address = AppStrings.loading;
  String _cardNumber = "**** **** **** ****";
  String? _userId;
  String _userName = AppStrings.loading;
  bool _isHomeDeliverySelected = true;

  static const int _shippingFee = 45;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await _fetchUserId();
    await _fetchPrice();
    if (_userId != null) {
      await Future.wait([
        _fetchAddress(),
        _fetchCardNumber(),
      ]);
    }
  }

  Future<void> _fetchUserId() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) setState(() => _userId = user.uid);
  }

  Future<void> _fetchPrice() async {
    final prefs = await SharedPreferences.getInstance();
    final fetchedPrice = prefs.getInt('totalPrice');
    setState(() => _totalPrice = fetchedPrice ?? 0);
  }

  Future<void> _fetchAddress() async {
    if (_userId == null) return;
    try {
      final userSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(_userId)
          .get();

      if (userSnapshot.exists) {
        setState(() {
          _address =
              userSnapshot.get('address') ?? AppStrings.noAddressAvailable;
          _userName = userSnapshot.get('name') ?? AppStrings.noNameAvailable;
        });
      }
    } catch (e) {
      setState(() {
        _address = AppStrings.failedToLoadAddress;
        _userName = AppStrings.failedToLoadName;
      });
    }
  }

  Future<void> _fetchCardNumber() async {
    if (_userId == null) return;
    try {
      final userSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(_userId)
          .get();

      if (userSnapshot.exists) {
        final cardNumber = userSnapshot.get('card_number') as String?;
        if (cardNumber != null && cardNumber.length >= 4) {
          setState(() {
            _cardNumber =
                "**** **** **** ${cardNumber.substring(cardNumber.length - 4)}";
          });
        }
      }
    } catch (e) {
      setState(() => _cardNumber = AppStrings.failedToLoadCard);
    }
  }

  Future<List<String>> _fetchSelectedCartIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('cart_selected_id') ?? [];
  }

  Future<void> _storeConfirmOrderIds() async {
    final prefs = await SharedPreferences.getInstance();
    final confirmOrderIds = prefs.getStringList('confirm_order_id') ?? [];
    final cartSelectedIds = await _fetchSelectedCartIds();

    confirmOrderIds.addAll(cartSelectedIds.toSet());
    await prefs.setStringList('confirm_order_id', confirmOrderIds);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3F2),
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _initializeData,
          child: ListView(
            padding: const EdgeInsets.all(AppSizes.spacing16),
            children: [
              const SizedBox(height: AppSizes.spacing10),
              _buildAnimatedSectionTitle('معلومات الشحن'),
              const SizedBox(height: AppSizes.spacing12),
              _buildShippingInfoCard(),
              const SizedBox(height: AppSizes.spacing28),
              _buildAnimatedSectionTitle('طريقة الدفع'),
              const SizedBox(height: AppSizes.spacing12),
              _buildPaymentInfoCard(),
              const SizedBox(height: AppSizes.spacing28),
              _buildAnimatedSectionTitle('طريقة التسليم'),
              const SizedBox(height: AppSizes.spacing12),
              _buildDeliveryMethodOptions(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFFFF3F2),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded,
            color: Colors.black87, size: AppSizes.iconMedium),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'تأكيد الطلب',
        style: TextStyle(
          color: Colors.black87,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildAnimatedSectionTitle(String title) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 400),
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Padding(
          padding: EdgeInsets.only(right: 10 * (1 - value)),
          child: child,
        ),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildShippingInfoCard() {
    return _buildInfoCard(
      icon: Icons.location_on_rounded,
      title: _userName,
      subtitle: _address,
      onEdit: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ShippingAddress()),
      ),
    );
  }

  Widget _buildPaymentInfoCard() {
    return _buildInfoCard(
      icon: Icons.credit_card_rounded,
      title: _cardNumber,
      subtitle: "بطاقتك المحفوظة",
      imagePath: "images/master.png",
      onEdit: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CardInputScreen()),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onEdit,
    String? imagePath,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(AppSizes.spacing16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (imagePath != null)
            Image.asset(imagePath, width: 50, height: 40, fit: BoxFit.contain)
          else
            Icon(icon, color: AppColors.primary, size: 36),
          const SizedBox(width: AppSizes.spacing16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ],
            ),
          ),
          TextButton(
            onPressed: onEdit,
            style: TextButton.styleFrom(
              backgroundColor: AppColors.primary.withOpacity(0.1),
              foregroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('تعديل', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryMethodOptions() {
    return Row(
      children: [
        _buildDeliveryOption(
          isSelected: !_isHomeDeliverySelected,
          onTap: () => setState(() => _isHomeDeliverySelected = false),
          imagePath: "images/yurtici.png",
          label:"التوصيل الى مركز الشحن",
          sublabel:  'يومين',
        ),
        const SizedBox(width: AppSizes.spacing16),
        _buildDeliveryOption(
          isSelected: _isHomeDeliverySelected,
          onTap: () => setState(() => _isHomeDeliverySelected = true),
          label: 'التوصيل للمنزل',
          sublabel: 'يومين',
          isHomeDelivery: true,
        ),
      ],
    );
  }

 Widget _buildDeliveryOption({
  required bool isSelected,
  required VoidCallback onTap,
  String? imagePath,
  required String label,
  String? sublabel,
  bool isHomeDelivery = false,
}) {
  return Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
      child: Container(
        height: 100, // ✅ ارتفاع ثابت للجميع
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.08) : AppColors.white,
          borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imagePath != null)
              Image.asset(imagePath, height: 28, fit: BoxFit.contain)
            else if (isHomeDelivery)
              Icon(
                Icons.home_rounded,
                color: isSelected ? AppColors.primary : Colors.grey[600],
                size: 28,
              ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.primary : Colors.black87,
              ),
            ),
            if (sublabel != null) ...[
              const SizedBox(height: 2),
              Text(
                sublabel,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

  Widget _buildBottomBar(BuildContext context) {
    final totalWithShipping = _totalPrice + _shippingFee;

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spacing16, vertical: AppSizes.spacing14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('الإجمالي',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                Text('$totalWithShipping ريال',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: AppSizes.spacing12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await _storeConfirmOrderIds();
                  if (mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OrderSuccessScreen(),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'تأكيد الطلب',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
