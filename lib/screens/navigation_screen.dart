// lib/screens/navigation_screen.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sales_store/screens/cart_screen.dart';
import 'package:sales_store/screens/favorites_screen.dart';
import 'package:sales_store/screens/home_screen.dart';
import 'package:sales_store/screens/profile_screen.dart';
import 'package:sales_store/constants/app_constants.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => NavigationScreenState();
}

class NavigationScreenState extends State<NavigationScreen> {
  int _pageIndex = 0;
  List<String> _favoriteProducts = [];
  List<String> _cartProductIds = [];

  // الحصول على userId بشكل ديناميكي
  String get _userId => FirebaseAuth.instance.currentUser?.uid ?? '';

  // تحديث قائمة المفضلات
  void _onFavoriteChange(List<String> updatedFavorites) {
    setState(() {
      _favoriteProducts = updatedFavorites;
    });
  }

  // إضافة منتج إلى السلة
  void _onAddToCart(String productId) {
    setState(() {
      if (!_cartProductIds.contains(productId)) {
        _cartProductIds.add(productId);
      }
    });
  }

  // إزالة منتج من المفضلات
  void _onRemoveFromFavorites(String productId) {
    setState(() {
      _favoriteProducts.remove(productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _pageIndex,
        children: _buildScreens(),
      ),
      floatingActionButton: _buildFloatingActionButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  // بناء الشاشات
  List<Widget> _buildScreens() {
    return [
      HomeScreen(
        onFavoriteChange: _onFavoriteChange,
        onAddToCart: _onAddToCart,
      ),
      const CartScreen(),
      FavoritesScreen(
        onAddToCart: _onAddToCart,
      ),
      ProfileScreen(userId: _userId),
    ];
  }

  // زر QR Code العائم
  Widget _buildFloatingActionButton() {
    return SafeArea(
      child: FloatingActionButton(
        onPressed: () {
          // TODO: إضافة وظيفة QR Code
        },
        backgroundColor: AppColors.primary,
        child: const Icon(
          Icons.qr_code,
          size: 20,
          color: AppColors.white,
        ),
      ),
    );
  }

  // شريط التنقل السفلي
  Widget _buildBottomNavigationBar() {
    return AnimatedBottomNavigationBar(
      icons: const [
        CupertinoIcons.home,
        CupertinoIcons.cart,
        CupertinoIcons.heart,
        CupertinoIcons.profile_circled,
      ],
      inactiveColor: Colors.black.withOpacity(0.5),
      activeColor: AppColors.primary,
      gapLocation: GapLocation.center,
      activeIndex: _pageIndex,
      notchSmoothness: NotchSmoothness.softEdge,
      leftCornerRadius: 10,
      iconSize: 25,
      rightCornerRadius: 10,
      elevation: 0,
      onTap: _onNavigationTap,
    );
  }

  // التعامل مع الضغط على أيقونات التنقل
  void _onNavigationTap(int index) {
    setState(() {
      _pageIndex = index;
    });
  }
}