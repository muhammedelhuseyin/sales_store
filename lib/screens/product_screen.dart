// lib/screens/product_screen.dart

import 'package:flutter/material.dart';
import 'package:fan_carousel_image_slider/fan_carousel_image_slider.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:sales_store/screens/home_screen_data.dart';
import 'package:sales_store/widgets/product_details_popup.dart';
import 'package:sales_store/services/cart_service.dart';
import 'package:sales_store/constants/app_constants.dart';

class ProductScreen extends StatefulWidget {
  final String productId;

  const ProductScreen({
    Key? key,
    required this.productId,
  }) : super(key: key);

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final _cartService = CartService();
  bool _isAddingToCart = false;

  Future<void> _addToCart(Product product) async {
    if (_isAddingToCart) return;

    setState(() => _isAddingToCart = true);

    try {
      await _cartService.addToCart(product.id);
      if (mounted) {
        _showSuccessMessage(AppStrings.productAddedToCart);
      }
    } catch (error) {
      if (mounted) {
        _showErrorMessage("Failed to add product to cart");
      }
    } finally {
      if (mounted) {
        setState(() => _isAddingToCart = false);
      }
    }
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = (products + otherProducts).firstWhere(
      (product) => product.id == widget.productId,
      orElse: () => Product(
        id: '',
        title: '',
        price: '',
        image: '',
        review: '',
        images: [],
        category: '',
        description: '',
        clrs: [],
        sizes: [],
      ),
    );

    if (product.id.isEmpty) {
      return _buildProductNotFound();
    }

    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spacing10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildImageSlider(product),
                _buildProductHeader(product),
                const SizedBox(height: AppSizes.spacing10),
                _buildRatingBar(),
                const SizedBox(height: AppSizes.spacing10),
                _buildDescription(product),
                const SizedBox(height: AppSizes.spacing30),
                _buildActionButtons(product),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(AppStrings.productOverview),
      leading: const BackButton(),
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.black,
      elevation: 0,
      centerTitle: true,
    );
  }

  Widget _buildProductNotFound() {
    return Scaffold(
      appBar: _buildAppBar(),
      body: const Center(
        child: Text(AppStrings.productNotFound),
      ),
    );
  }

  Widget _buildImageSlider(Product product) {
    return SizedBox(
      height: 450,
      width: MediaQuery.of(context).size.width,
      child: FanCarouselImageSlider(
        sliderHeight: 430,
        autoPlay: true,
        imagesLink: product.images,
        isAssets: true,
      ),
    );
  }

  Widget _buildProductHeader(Product product) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSizes.spacing30),
            Text(
              product.title,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w900,
                fontSize: 25,
              ),
            ),
            const SizedBox(height: AppSizes.spacing5),
            Text(
              product.category,
              style: const TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        Text(
          product.price,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: 25,
          ),
        ),
      ],
    );
  }

  Widget _buildRatingBar() {
    return RatingBar.builder(
      initialRating: 3,
      minRating: 1,
      direction: Axis.horizontal,
      allowHalfRating: true,
      itemCount: 5,
      itemSize: 25,
      itemBuilder: (context, _) => const Icon(
        Icons.star,
        color: Colors.amber,
      ),
      onRatingUpdate: (rating) {
        // TODO: Implement rating update
      },
    );
  }

  Widget _buildDescription(Product product) {
    return Text(
      product.description,
      style: const TextStyle(
        color: Colors.black54,
        fontWeight: FontWeight.w400,
        fontSize: 16,
      ),
    );
  }

  Widget _buildActionButtons(Product product) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildAddToCartButton(product),
        ProductDetailsPopUp(
          clrs: product.clrs,
          sizes: product.sizes,
          price: product.price,
        ),
      ],
    );
  }

  Widget _buildAddToCartButton(Product product) {
    return GestureDetector(
      onTap: _isAddingToCart ? null : () => _addToCart(product),
      child: Container(
        height: 60,
        width: 60,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSizes.spacing30),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 2,
              blurRadius: 5,
            ),
          ],
        ),
        child: _isAddingToCart
            ? const Padding(
                padding: EdgeInsets.all(15.0),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              )
            : const Icon(
                Icons.shopping_cart,
                color: AppColors.primary,
              ),
      ),
    );
  }
}