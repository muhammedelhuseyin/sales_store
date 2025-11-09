// lib/screens/confirmed_orders_screen.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sales_store/screens/home_screen_data.dart';
import 'package:sales_store/services/orders_service.dart';
import 'package:sales_store/constants/app_constants.dart';
import 'package:sales_store/utils/dialog_helper.dart';

class ConfirmedOrdersScreen extends StatefulWidget {
  const ConfirmedOrdersScreen({Key? key}) : super(key: key);

  @override
  State<ConfirmedOrdersScreen> createState() => _ConfirmedOrdersScreenState();
}

class _ConfirmedOrdersScreenState extends State<ConfirmedOrdersScreen> {
  final _ordersService = OrdersService();
  List<String> _confirmedOrderIds = [];
  List<Product> _orderProducts = [];
  Map<String, String> _orderStatuses = {};

  @override
  void initState() {
    super.initState();
    _loadConfirmedOrders();
  }

  Future<void> _loadConfirmedOrders() async {
    final orderIds = await _ordersService.fetchConfirmedOrderIds();
    setState(() {
      _confirmedOrderIds = orderIds;
      _orderProducts = _fetchOrderProducts(orderIds);
      for (var id in orderIds) {
        _orderStatuses[id] = AppStrings.statusConfirmed;
      }
    });
    
    // تحميل حالات الطلبات من SharedPreferences
    await _loadOrderStatuses();
  }

  Future<void> _loadOrderStatuses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (var product in _orderProducts) {
        final status = prefs.getString('order_status_${product.id}') ?? 
                       AppStrings.statusConfirmed;
        setState(() {
          _orderStatuses[product.id] = status;
        });
      }
    } catch (e) {
      print('خطأ في تحميل حالات الطلبات: $e');
    }
  }

  List<Product> _fetchOrderProducts(List<String> orderIds) {
    final allProducts = products + otherProducts;
    return allProducts
        .where((product) => orderIds.contains(product.id))
        .toList();
  }

  void _cancelOrder(Product product) {
    DialogHelper.showWarning(
      context,
      'إلغاء الطلب',
      'هل تريد فعلاً إلغاء هذا الطلب؟',
      btnOkText: 'نعم',
      btnCancelText: 'لا',
      onOkPress: () async {
        try {
          // حفظ الحالة في SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(
            'order_status_${product.id}',
            AppStrings.statusCancelled,
          );
          
          setState(() {
            _orderStatuses[product.id] = AppStrings.statusCancelled;
          });
          
          if (mounted) {
            DialogHelper.showSuccess(
              context,
              'تم الإلغاء',
              'تم إلغاء الطلب بنجاح',
            );
          }
        } catch (e) {
          if (mounted) {
            DialogHelper.showError(
              context,
              'خطأ',
              'فشل إلغاء الطلب: $e',
            );
          }
        }
      },
      onCancelPress: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3F2),
      appBar: _buildAppBar(context),
      body: _orderProducts.isEmpty
          ? _buildEmptyState()
          : _buildOrdersList(),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFFFF3F2),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: Colors.black87,
          size: AppSizes.iconMedium,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'طلباتي',
        style: TextStyle(
          color: Colors.black87,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSizes.spacing20),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
            ),
            child: Icon(
              Icons.shopping_bag_rounded,
              size: AppSizes.iconLarge,
              color: AppColors.primary.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: AppSizes.spacing20),
          Text(
            'لا توجد طلبات مؤكدة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: AppSizes.spacing8),
          Text(
            'ابدأ بإضافة بعض الطلبات الآن',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spacing16,
        vertical: AppSizes.spacing16,
      ),
      itemCount: _orderProducts.length,
      itemBuilder: (context, index) {
        final product = _orderProducts[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.spacing12),
          child: _buildOrderCard(product),
        );
      },
    );
  }

  Widget _buildOrderCard(Product product) {
    final status = _orderStatuses[product.id] ?? AppStrings.statusConfirmed;
    final isCancelled = status == AppStrings.statusCancelled;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        border: Border.all(
          color: isCancelled
              ? Colors.grey.withOpacity(0.2)
              : AppColors.primary.withOpacity(0.1),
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
        padding: const EdgeInsets.all(AppSizes.spacing14),
        child: Column(
          children: [
            Row(
              children: [
                _buildProductImage(product, isCancelled),
                const SizedBox(width: AppSizes.spacing12),
                Expanded(
                  child: _buildProductInfo(product),
                ),
                _buildActionButtons(product, isCancelled),
              ],
            ),
            const SizedBox(height: AppSizes.spacing12),
            _buildStatusBar(status, isCancelled),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(Product product, bool isCancelled) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        color: Colors.grey[100],
       // opacity: isCancelled ? 0.5 : 1.0,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        child: Image.asset(
          product.image,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
        ),
      ),
    );
  }

  Widget _buildProductInfo(Product product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSizes.spacing4),
        Text(
          product.category,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: AppSizes.spacing6),
        Text(
          '${product.price} ريال',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(Product product, bool isCancelled) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacing8,
            vertical: AppSizes.spacing4,
          ),
          decoration: BoxDecoration(
            color: isCancelled
                ? Colors.grey.withOpacity(0.1)
                : Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
          ),
          child: Text(
            isCancelled ? 'ملغى' : 'مؤكد',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isCancelled ? Colors.grey[600] : Colors.green,
            ),
          ),
        ),
        const SizedBox(height: AppSizes.spacing8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isCancelled ? null : () => _cancelOrder(product),
            borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
            child: Container(
              padding: const EdgeInsets.all(AppSizes.spacing6),
              decoration: BoxDecoration(
                color: isCancelled
                    ? Colors.grey.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: isCancelled ? Colors.grey[400] : Colors.red,
              ),
            ),
          ),
        ),
      ],
    );
  }

 

 Widget _buildStatusBar(String status, bool isCancelled) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSizes.spacing12,
      vertical: AppSizes.spacing10,
    ),
    decoration: BoxDecoration(
      color: isCancelled
          ? Colors.grey.withOpacity(0.1)
          : AppColors.primary.withOpacity(0.1),
      borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      border: Border.all(
        color: isCancelled
            ? Colors.grey.withOpacity(0.2)
            : AppColors.primary.withOpacity(0.2),
      ),
    ),
    child: Row(
      children: [
        Icon(
          isCancelled ? Icons.cancel_outlined : Icons.check_circle_outline,
          size: 18,
          color: isCancelled ? Colors.grey[600] : AppColors.primary,
        ),
        const SizedBox(width: AppSizes.spacing8),
        Expanded(
          child: Text(
            isCancelled ? 'تم إلغاء هذا الطلب' : 'الطلب مؤكد وقيد المعالجة',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isCancelled ? Colors.grey[600] : AppColors.primary,
            ),
          ),
        ),
      ],
    ),
  );
}
}