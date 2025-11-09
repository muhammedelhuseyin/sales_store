// lib/screens/cart_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sales_store/screens/home_screen_data.dart';
import 'package:sales_store/screens/payment_method_screen.dart';
import 'package:sales_store/screens/product_screen.dart';
import 'package:sales_store/services/cart_service.dart';
import 'package:sales_store/constants/app_constants.dart';
import 'package:sales_store/utils/dialog_helper.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _cartService = CartService();
  late ValueNotifier<List<String>> _selectedProductsNotifier;
  late Map<String, ValueNotifier<int>> _productQuantities;
  late ValueNotifier<int> _totalPriceNotifier;

  @override
  void initState() {
    super.initState();
    _selectedProductsNotifier = ValueNotifier([]);
    _productQuantities = {};
    _totalPriceNotifier = ValueNotifier(0);
  }

  @override
  void dispose() {
    _totalPriceNotifier.dispose();
    _selectedProductsNotifier.dispose();
    _productQuantities.forEach((key, value) => value.dispose());
    super.dispose();
  }

  // Parse price to int
  int _parsePriceToInt(String price) {
    final cleanedPrice = price.replaceAll(RegExp(r'[^\d.]'), '').trim();
    return double.tryParse(cleanedPrice)?.toInt() ?? 0;
  }

  // Update total price
  void _updateTotalPrice() {
    final selectedProducts = _selectedProductsNotifier.value;
    int total = 0;

    for (var productId in selectedProducts) {
      final product = (products + otherProducts)
          .firstWhere((prod) => prod.id == productId);
      final quantity = _productQuantities[productId]?.value ?? 1;
      total += _parsePriceToInt(product.price) * quantity;
    }

    _totalPriceNotifier.value = total;
  }

  // Save selected products
  Future<void> _saveSelectedProducts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'cart_selected_id',
      _selectedProductsNotifier.value,
    );
  }

  // Handle checkout
  void _handleCheckout() async {
    if (_selectedProductsNotifier.value.isEmpty) {
      DialogHelper.showInfo(
        context,
        AppStrings.noSelection,
        AppStrings.selectAtLeastOne,
      );
      return;
    }

    await _saveSelectedProducts();

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentMethodScreen(
            totalPrice: _totalPriceNotifier.value,
          ),
        ),
      );
    }
  }

  // Confirm deletion
  void _confirmDeletion() {
    if (_selectedProductsNotifier.value.isEmpty) {
      DialogHelper.showInfo(
        context,
        AppStrings.noSelection,
        AppStrings.selectProductsToDelete,
      );
      return;
    }

    DialogHelper.showWarning(
      context,
      AppStrings.confirmDeletion,
      AppStrings.confirmDeletionDesc,
      onOkPress: () async {
        await _cartService.removeMultipleFromCart(
          _selectedProductsNotifier.value,
        );
        _selectedProductsNotifier.value = [];
        _updateTotalPrice();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.cart),
        centerTitle: true,
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
      ),
      body: StreamBuilder<List<String>>(
        stream: _cartService.getCartStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final cartProductIds = snapshot.data ?? [];
          final cartProducts = (products + otherProducts)
              .where((product) => cartProductIds.contains(product.id))
              .toList();
          final isCartEmpty = cartProducts.isEmpty;

          // Initialize product quantities
          for (var product in cartProducts) {
            if (!_productQuantities.containsKey(product.id)) {
              _productQuantities[product.id] = ValueNotifier(1);
            }
          }

          return Column(
            children: [
              _buildSelectAllRow(cartProductIds, isCartEmpty),
              Expanded(
                child: isCartEmpty
                    ? _buildEmptyCart()
                    : _buildCartList(cartProducts),
              ),
              _buildCheckoutFooter(),
            ],
          );
        },
      ),
    );
  }

  // Build select all row
  Widget _buildSelectAllRow(List<String> cartProductIds, bool isCartEmpty) {
    return ValueListenableBuilder<List<String>>(
      valueListenable: _selectedProductsNotifier,
      builder: (context, selectedProducts, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacing15,
            vertical: AppSizes.spacing10,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: selectedProducts.length == cartProductIds.length &&
                        selectedProducts.isNotEmpty,
                    onChanged: isCartEmpty
                        ? null
                        : (value) {
                            _selectedProductsNotifier.value = value == true
                                ? List.from(cartProductIds)
                                : [];
                            _updateTotalPrice();
                          },
                  ),
                  const Text(AppStrings.selectAll),
                ],
              ),
              IconButton(
                icon: Icon(
                  CupertinoIcons.trash,
                  color: selectedProducts.isEmpty
                      ? Colors.grey.withOpacity(0.5)
                      : AppColors.primary,
                ),
                onPressed: selectedProducts.isEmpty ? null : _confirmDeletion,
              ),
            ],
          ),
        );
      },
    );
  }

  // Build empty cart
  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'images/empty_cart.json',
            height: AppSizes.carouselHeight,
            repeat: true,
          ),
          const SizedBox(height: AppSizes.spacing20),
          const Text(
            AppStrings.yourCartIsEmpty,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: AppSizes.spacing10),
          const Text(
            AppStrings.startAddingItems,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // Build cart list
  Widget _buildCartList(List<Product> cartProducts) {
    return ListView.builder(
      itemCount: cartProducts.length,
      padding: const EdgeInsets.all(AppSizes.spacing15),
      itemBuilder: (context, index) {
        final product = cartProducts[index];
        return _buildCartItem(product);
      },
    );
  }

  // Build cart item
  Widget _buildCartItem(Product product) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductScreen(productId: product.id),
          ),
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.spacing15),
        ),
        margin: const EdgeInsets.symmetric(vertical: AppSizes.spacing10),
        elevation: 5,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.spacing15),
          child: Row(
            children: [
              _buildCheckbox(product),
              _buildProductImage(product),
              const SizedBox(width: AppSizes.spacing10),
              _buildProductDetails(product),
              _buildQuantityController(product),
            ],
          ),
        ),
      ),
    );
  }

  // Build checkbox
  Widget _buildCheckbox(Product product) {
    return ValueListenableBuilder<List<String>>(
      valueListenable: _selectedProductsNotifier,
      builder: (context, selectedProducts, child) {
        final isSelected = selectedProducts.contains(product.id);
        return Checkbox(
          value: isSelected,
          onChanged: (value) {
            final updatedSelection = List<String>.from(selectedProducts);
            if (value == true) {
              updatedSelection.add(product.id);
            } else {
              updatedSelection.remove(product.id);
            }
            _selectedProductsNotifier.value = updatedSelection;
            _updateTotalPrice();
          },
        );
      },
    );
  }

  // Build product image
  Widget _buildProductImage(Product product) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.spacing10),
      child: Image.asset(
        product.image,
        height: 80,
        width: 80,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
      ),
    );
  }

  // Build product details
  Widget _buildProductDetails(Product product) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSizes.spacing5),
          Text(product.price),
        ],
      ),
    );
  }

  // Build quantity controller
  Widget _buildQuantityController(Product product) {
    return ValueListenableBuilder<int>(
      valueListenable: _productQuantities[product.id]!,
      builder: (context, quantity, child) {
        return Column(
          children: [
            IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.green),
              onPressed: () {
                if (quantity < 9) {
                  _productQuantities[product.id]?.value = quantity + 1;
                  _updateTotalPrice();
                }
              },
            ),
            Text(
              quantity.toString(),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle, color: AppColors.primary),
              onPressed: () {
                if (quantity > 1) {
                  _productQuantities[product.id]?.value = quantity - 1;
                  _updateTotalPrice();
                }
              },
            ),
          ],
        );
      },
    );
  }

  // Build checkout footer
  Widget _buildCheckoutFooter() {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.all(AppSizes.spacing15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                AppStrings.totalPayment,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ValueListenableBuilder<int>(
                valueListenable: _totalPriceNotifier,
                builder: (context, totalPrice, child) {
                  return Text(
                    "TL $totalPrice",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  );
                },
              ),
            ],
          ),
          ElevatedButton(
            onPressed: _handleCheckout,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spacing20,
                vertical: AppSizes.spacing10,
              ),
            ),
            child: const Text(
              AppStrings.checkout,
              style: TextStyle(fontSize: 16, color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }
}