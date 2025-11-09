// lib/screens/favorites_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sales_store/screens/product_screen.dart';
import 'package:sales_store/screens/home_screen_data.dart';
import 'package:sales_store/services/cart_service.dart';
import 'package:sales_store/services/favorites_service.dart';
import 'package:sales_store/constants/app_constants.dart';
import 'package:sales_store/utils/dialog_helper.dart';

class FavoritesScreen extends StatefulWidget {
  final Function(String) onAddToCart;

  const FavoritesScreen({
    Key? key,
    required this.onAddToCart,
  }) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _cartService = CartService();
  final _favoritesService = FavoritesService();
  final _searchController = TextEditingController();

  Timer? _debounce;
  late ValueNotifier<bool> _selectAllNotifier;
  late ValueNotifier<List<String>> _selectedProductsNotifier;
  late ValueNotifier<String> _searchQueryNotifier;

  @override
  void initState() {
    super.initState();
    _selectAllNotifier = ValueNotifier(false);
    _selectedProductsNotifier = ValueNotifier([]);
    _searchQueryNotifier = ValueNotifier('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _selectAllNotifier.dispose();
    _selectedProductsNotifier.dispose();
    _searchQueryNotifier.dispose();
    super.dispose();
  }

  Future<void> _addToCart(String productId) async {
    try {
      await _cartService.addToCart(productId);
      if (mounted) {
        _showSnackbar('تم إضافة المنتج إلى السلة', isSuccess: true);
      }
    } catch (e) {
      if (mounted) {
        _showSnackbar('فشل إضافة المنتج', isSuccess: false);
      }
    }
  }

  Future<void> _removeFromFavorites(String productId) async {
    try {
      await _favoritesService.removeFromFavorites(productId);
      if (mounted) {
        _showSnackbar('تم حذف من المفضلة', isSuccess: true);
      }
    } catch (e) {
      if (mounted) {
        _showSnackbar('فشل الحذف', isSuccess: false);
      }
    }
  }

  void _showConfirmationDialog() {
    DialogHelper.showWarning(
      context,
      'حذف العناصر',
      'هل تريد حذف العناصر المختارة من المفضلة؟',
      btnOkText: 'حذف',
      btnCancelText: 'إلغاء',
      onOkPress: () async {
        await Future.wait(
          _selectedProductsNotifier.value.map(_removeFromFavorites),
        );
        _selectedProductsNotifier.value = [];
        _selectAllNotifier.value = false;
      },
      onCancelPress: () {},
    );
  }

  void _showSnackbar(String message, {required bool isSuccess}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: AppColors.white,
              size: 20,
            ),
            const SizedBox(width: AppSizes.spacing12),
            Text(message),
          ],
        ),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        ),
        margin: const EdgeInsets.all(AppSizes.spacing12),
      ),
    );
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _searchQueryNotifier.value = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFFFF3F2),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.login,
                size: AppSizes.iconLarge,
                color: AppColors.primary.withOpacity(0.5),
              ),
              const SizedBox(height: AppSizes.spacing16),
              const Text('يرجى تسجيل الدخول أولاً'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF3F2),
      appBar: _buildAppBar(),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return _buildEmptyState();
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final favoriteProductIds =
              List<String>.from(data['favoriteProducts'] ?? []);

          return ValueListenableBuilder<String>(
            valueListenable: _searchQueryNotifier,
            builder: (context, searchQuery, _) {
              final favoriteIdsSet = favoriteProductIds.toSet();

              final favoriteProducts = (products + otherProducts)
                  .where((product) =>
                      favoriteIdsSet.contains(product.id) &&
                      product.title
                          .toLowerCase()
                          .contains(searchQuery.toLowerCase()))
                  .toList();

              return Column(
  children: [
    _buildHeader(favoriteProducts),
    favoriteProducts.isEmpty && _searchQueryNotifier.value.isEmpty
        ? _buildEmptyState()
        : _buildBody(favoriteProducts),
  ],
);
            },
          );
        },
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFFFF3F2),
      elevation: 0,
      title: const Text(
        'المفضلة',
        style: TextStyle(
          color: Colors.black87,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacing12),
          child: SizedBox(
            width: 200,
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'ابحث...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixIcon:const Icon(
                  Icons.search_rounded,
                  color: AppColors.primary,
                  size: AppSizes.iconMedium,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppColors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSizes.spacing8,
                  horizontal: AppSizes.spacing12,
                ),
              ),
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(List<Product> favoriteProducts) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSizes.spacing14,
        horizontal: AppSizes.spacing16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSizes.spacing8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    color: AppColors.primary,
                    size: AppSizes.iconMedium,
                  ),
                ),
                const SizedBox(width: AppSizes.spacing12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'عدد المفضلة',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      '${favoriteProducts.length}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _buildSelectionControls(favoriteProducts),
        ],
      ),
    );
  }

  Widget _buildSelectionControls(List<Product> favoriteProducts) {
    return ValueListenableBuilder<List<String>>(
      valueListenable: _selectedProductsNotifier,
      builder: (context, selectedProducts, _) {
        return Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.08),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: ValueListenableBuilder<bool>(
                valueListenable: _selectAllNotifier,
                builder: (context, selectAll, _) {
                  return Checkbox(
                    value: selectAll,
                    onChanged: (value) {
                      _selectAllNotifier.value = value ?? false;
                      _selectedProductsNotifier.value = value == true
                          ? favoriteProducts.map((p) => p.id).toList()
                          : [];
                    },
                    activeColor: AppColors.primary,
                  );
                },
              ),
            ),
            const SizedBox(width: AppSizes.spacing8),
            const Text(
              'تحديد الكل',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(width: AppSizes.spacing16),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: selectedProducts.isNotEmpty
                    ? _showConfirmationDialog
                    : null,
                borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                child: Container(
                  padding: const EdgeInsets.all(AppSizes.spacing8),
                  decoration: BoxDecoration(
                    color: selectedProducts.isNotEmpty
                        ? Colors.red.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: AppSizes.iconMedium,
                    color: selectedProducts.isNotEmpty
                        ? Colors.red
                        : Colors.grey[400],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBody(List<Product> favoriteProducts) {
   
     if (favoriteProducts.isEmpty) {
    // إذا لم توجد منتجات بالبحث الحالي
    return _buildEmptySearchState();
  }
   
   
    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spacing16,
          vertical: AppSizes.spacing12,
        ),
        itemCount: favoriteProducts.length,
        itemBuilder: (context, index) {
          final product = favoriteProducts[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.spacing12),
            child: _buildProductItem(product, favoriteProducts),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_outline_rounded,
              size: 80,
              color: Colors.grey,
            ),
             SizedBox(height: AppSizes.spacing20),
             Text(
              'لا توجد منتجات مفضلة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
             Text(
              'ابدأ بإضافة المنتجات المفضلة لديك',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySearchState() {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 80,
              color: AppColors.primary.withOpacity(0.3),
            ),
            const SizedBox(height: AppSizes.spacing16),
          const  Text(
              'لم يتم العثور على نتائج',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: AppSizes.spacing8),
            Text(
              'جرب البحث بمصطلح آخر',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductItem(Product product, List<Product> favoriteProducts) {
    return ValueListenableBuilder<List<String>>(
      valueListenable: _selectedProductsNotifier,
      builder: (context, selectedProducts, _) {
        final isSelected = selectedProducts.contains(product.id);
        return Container(
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withOpacity(0.05)
                : AppColors.white,
            borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary.withOpacity(0.3)
                  : Colors.grey.withOpacity(0.1),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spacing12),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                  ),
                  child: Checkbox(
                    value: isSelected,
                    onChanged: (value) {
                      final updated = List<String>.from(selectedProducts);
                      if (value == true) {
                        updated.add(product.id);
                      } else {
                        updated.remove(product.id);
                      }
                      _selectedProductsNotifier.value = updated;
                      _selectAllNotifier.value =
                          updated.length == favoriteProducts.length;
                    },
                    activeColor: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSizes.spacing12),
                Expanded(
                  child: _buildProductCard(product),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductCard(Product product) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductScreen(productId: product.id),
          ),
        );
      },
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            child: Image.asset(
              product.image,
              width: 70,
              height: 70,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                  ),
                  child: Icon(
                    Icons.image_not_supported_rounded,
                    color: Colors.grey[400],
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: AppSizes.spacing12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSizes.spacing4),
                Row(
                  children: [
                   const Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: AppSizes.spacing4),
                    Text(
                      product.review,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.spacing6),
                Text(
                  product.price,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.spacing8),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _addToCart(product.id),
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
              child: Container(
                padding: const EdgeInsets.all(AppSizes.spacing8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                ),
                child:const Icon(
                  Icons.add_shopping_cart_rounded,
                  size: AppSizes.iconMedium,
                  color: Colors.green,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}