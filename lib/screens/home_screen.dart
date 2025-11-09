// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:sales_store/screens/product_screen.dart';
import 'package:sales_store/screens/home_screen_data.dart';
import 'package:sales_store/services/favorites_service.dart';
import 'package:sales_store/constants/app_constants.dart';

class HomeScreen extends StatefulWidget {
  final Function(List<String>) onFavoriteChange;
  final Function(String) onAddToCart;

  const HomeScreen({
    Key? key,
    required this.onFavoriteChange,
    required this.onAddToCart,
  }) : super(key: key);

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final _favoritesService = FavoritesService();
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  List<String> _favoriteProducts = [];
  List<Product> _filteredProducts = [];
  String _searchQuery = "";
  String _selectedTab = AppStrings.tabAll;
  String _selectedFilter = "";

  @override
  void initState() {
    super.initState();
    _filteredProducts = products;
    _loadFavorites();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    final favorites = await _favoritesService.loadFavorites();
    setState(() {
      _favoriteProducts = favorites;
    });
  }

  Future<void> _toggleFavorite(String productId) async {
    try {
      if (_favoriteProducts.contains(productId)) {
        await _favoritesService.removeFromFavorites(productId);
        setState(() {
          _favoriteProducts.remove(productId);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(AppStrings.removedFromFavorites)),
          );
        }
      } else {
        await _favoritesService.addToFavorites(productId);
        setState(() {
          _favoriteProducts.add(productId);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  bool _isFavorite(String productId) => _favoriteProducts.contains(productId);

  void _filterProducts(String query) {
    setState(() {
      _searchQuery = query;
      _filteredProducts = products
          .where((product) =>
              product.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _applyFilter(String filterType) {
    setState(() {
      _selectedFilter = filterType;
      if (filterType == "price") {
        _filteredProducts = products.toList()
          ..sort((a, b) => int.parse(a.price.replaceAll(" TL", ""))
              .compareTo(int.parse(b.price.replaceAll(" TL", ""))));
      } else if (filterType == "rating") {
        _filteredProducts = products
            .where((product) => int.parse(product.review) > 0)
            .toList()
          ..sort((a, b) =>
              int.parse(b.review).compareTo(int.parse(a.review)));
      } else {
        _filteredProducts = products;
      }
    });
  }

  void _filterByTab(String tab) {
    setState(() {
      _selectedTab = tab;
      if (tab == AppStrings.tabAll) {
        _filteredProducts = products;
      } else {
        _filteredProducts = products
            .where((product) => product.category == tab)
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spacing15,
              vertical: AppSizes.spacing20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildSearchAndNotificationRow(),
                const SizedBox(height: AppSizes.spacing20),
                _buildImageSlider(),
                const SizedBox(height: AppSizes.spacing20),
                _buildSectionTitle(AppStrings.bestSeller),
                const SizedBox(height: AppSizes.spacing20),
                _buildHorizontalProductList(),
                const SizedBox(height: AppSizes.spacing30),
                _buildSectionTitle(AppStrings.newestProducts),
                const SizedBox(height: AppSizes.spacing20),
                _buildTabs(),
                const SizedBox(height: AppSizes.spacing20),
                _buildProductGrid(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ====== UI BUILDERS ======

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSearchAndNotificationRow() {
    return Row(
      children: [
        _buildSearchBox(),
        const SizedBox(width: 7),
        _buildNotificationIcon(),
        const SizedBox(width: 7),
        _buildFilterIcon(),
      ],
    );
  }

  Widget _buildSearchBox() {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(5),
        height: AppSizes.searchBoxHeight,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSizes.radius20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextFormField(
          controller: _searchController,
          focusNode: _searchFocusNode,
          onChanged: _filterProducts,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search, color: AppColors.primary),
            suffixIcon: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () {
                if (_searchController.text.isNotEmpty) {
                  _searchController.clear();
                  _filterProducts('');
                } else {
                  _searchFocusNode.unfocus();
                }
              },
            ),
            labelText: AppStrings.findYourProduct,
            labelStyle: const TextStyle(color: Colors.grey, fontSize: 16),
            floatingLabelBehavior: FloatingLabelBehavior.auto,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radius20),
              borderSide: const BorderSide(color: AppColors.black, width: 2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radius20),
              borderSide: const BorderSide(color: Colors.blue, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 10,
              horizontal: AppSizes.spacing15,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationIcon() {
    return Stack(
      children: [
        Container(
          height: AppSizes.iconContainerSize,
          width: AppSizes.iconContainerSize,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSizes.radius20),
            border: Border.all(color: AppColors.black, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.5),
                spreadRadius: 2,
                blurRadius: 5,
              ),
            ],
          ),
          child: const Icon(Icons.notifications_outlined, color: AppColors.primary),
        ),
        Positioned(
          right: 5,
          top: 5,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Text(
              '3',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterIcon() {
    return Container(
      height: AppSizes.iconContainerSize,
      width: AppSizes.iconContainerSize,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radius20),
        border: Border.all(color: AppColors.black, width: 2),
      ),
      child: PopupMenuButton<String>(
        icon: const Icon(Icons.filter_list, color: Colors.blue),
        onSelected: _applyFilter,
        itemBuilder: (context) => const [
          PopupMenuItem(
            value: 'price',
            child: Text(AppStrings.filterByPrice),
          ),
          PopupMenuItem(
            value: 'rating',
            child: Text(AppStrings.filterByRating),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSlider() {
    return CarouselSlider(
      options: CarouselOptions(
        height: AppSizes.carouselHeight,
        autoPlay: true,
        enlargeCenterPage: true,
      ),
      items: imageList.map((imagePath) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 5.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.radius10),
            image: DecorationImage(
              image: AssetImage(imagePath),
              fit: BoxFit.cover,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: tabs.map((tab) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: GestureDetector(
              onTap: () => _filterByTab(tab),
              child: Chip(
                label: Text(
                  tab,
                  style: TextStyle(
                    fontSize: 14,
                    color: _selectedTab == tab ? AppColors.white : AppColors.black,
                  ),
                ),
                backgroundColor:
                    _selectedTab == tab ? Colors.blue : Colors.grey[200],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ملاحظة: _buildHorizontalProductList و _buildProductGrid
  // طويلة جداً - يُفضل نقلها إلى widgets منفصلة
  // لكن تركتها هنا للحفاظ على الوظيفة الكاملة

  Widget _buildHorizontalProductList() {
    return SizedBox(
      height: AppSizes.horizontalProductHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: otherProducts.length,
        itemBuilder: (context, index) {
          final product = otherProducts[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductScreen(productId: product.id),
                ),
              );
            },
            child: Container(
              width: AppSizes.productCardWidth,
              margin: const EdgeInsets.only(right: AppSizes.spacing15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.radius20),
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.radius20),
                        child: Image.asset(
                          product.image,
                          fit: BoxFit.cover,
                          width: AppSizes.productImageWidth,
                          height: AppSizes.horizontalProductHeight,
                        ),
                      ),
                      const SizedBox(width: AppSizes.spacing10),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSizes.spacing10,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                product.title,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: AppSizes.spacing5),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxHeight: 40),
                                child: Text(
                                  product.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSizes.spacing10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    product.price,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                        size: 18,
                                      ),
                                      const SizedBox(width: AppSizes.spacing4),
                                      Text(
                                        product.review,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: AppSizes.spacing10,
                    right: AppSizes.spacing10,
                    child: IconButton(
                      icon: Icon(
                        _isFavorite(product.id)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: _isFavorite(product.id)
                            ? AppColors.primary
                            : Colors.grey,
                      ),
                      onPressed: () => _toggleFavorite(product.id),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductGrid() {
    final displayedProducts = (_selectedTab == AppStrings.tabAll
            ? products
            : _filteredProducts)
        .where((product) =>
            _searchQuery.isEmpty ||
            product.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    if (displayedProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.info_outline, size: 50, color: Colors.grey),
            const SizedBox(height: AppSizes.spacing10),
            Text(
              AppStrings.noProductsFound,
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      itemCount: displayedProducts.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.6,
      ),
      itemBuilder: (context, index) {
        final product = displayedProducts[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProductScreen(productId: product.id),
              ),
            );
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.radius20),
                child: Image.asset(
                  product.image,
                  fit: BoxFit.cover,
                  width: AppSizes.productImageHeight,
                  height: AppSizes.productImageHeight,
                ),
              ),
              Positioned(
                bottom: AppSizes.spacing10,
                left: AppSizes.spacing10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          product.price,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 70),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 16,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              product.review,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                top: AppSizes.spacing10,
                right: AppSizes.spacing10,
                child: GestureDetector(
                  onTap: () => _toggleFavorite(product.id),
                  child: Icon(
                    _isFavorite(product.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: _isFavorite(product.id)
                        ? AppColors.primary
                        : Colors.grey[900],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}