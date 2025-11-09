// lib/services/cart_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream cart products from Firestore
  Stream<List<String>> getCartStream() {
    final user = currentUser;
    if (user == null) {
      throw Exception("User is not logged in");
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .map((snapshot) {
      final cart = snapshot.data()?['cart'] ?? [];
      return List<String>.from(cart);
    });
  }

  // Add product to cart
  Future<void> addToCart(String productId) async {
    final user = currentUser;
    if (user == null) throw Exception("User is not logged in");

    try {
      final userDoc = _firestore.collection('users').doc(user.uid);
      await userDoc.update({
        'cart': FieldValue.arrayUnion([productId]),
      });
    } catch (e) {
      throw Exception('Failed to add to cart: $e');
    }
  }

  // Remove product from cart
  Future<void> removeFromCart(String productId) async {
    final user = currentUser;
    if (user == null) throw Exception("User is not logged in");

    try {
      final userDoc = _firestore.collection('users').doc(user.uid);
      await userDoc.update({
        'cart': FieldValue.arrayRemove([productId]),
      });
    } catch (e) {
      throw Exception('Failed to remove from cart: $e');
    }
  }

  // Remove multiple products from cart
  Future<void> removeMultipleFromCart(List<String> productIds) async {
    for (String productId in productIds) {
      await removeFromCart(productId);
    }
  }

  // Clear entire cart
  Future<void> clearCart() async {
    final user = currentUser;
    if (user == null) throw Exception("User is not logged in");

    try {
      final userDoc = _firestore.collection('users').doc(user.uid);
      await userDoc.update({
        'cart': [],
      });
    } catch (e) {
      throw Exception('Failed to clear cart: $e');
    }
  }
}