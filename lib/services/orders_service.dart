// lib/services/orders_service.dart

import 'package:shared_preferences/shared_preferences.dart';

class OrdersService {
  // Fetch confirmed order IDs from SharedPreferences
  Future<List<String>> fetchConfirmedOrderIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList('confirm_order_id') ?? [];
    } catch (e) {
      print("Error fetching confirm_order_id list: $e");
      return [];
    }
  }

  // Save confirmed order IDs to SharedPreferences
  Future<void> saveConfirmedOrderIds(List<String> orderIds) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('confirm_order_id', orderIds);
    } catch (e) {
      print("Error saving confirm_order_id list: $e");
    }
  }

  // Remove order ID from confirmed orders
  Future<void> removeOrderId(String orderId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final orderIds = prefs.getStringList('confirm_order_id') ?? [];
      orderIds.remove(orderId);
      await prefs.setStringList('confirm_order_id', orderIds);
    } catch (e) {
      print("Error removing order ID: $e");
    }
  }

  // Clear all confirmed orders
  Future<void> clearAllOrders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('confirm_order_id');
    } catch (e) {
      print("Error clearing orders: $e");
    }
  }
}