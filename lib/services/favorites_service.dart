// lib/services/favorites_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoritesService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Add product to favorites
  Future<void> addToFavorites(String productId) async {
    final user = currentUser;
    if (user == null) throw Exception("User not logged in");

    try {
      final docRef = _firestore.collection('users').doc(user.uid);
      await docRef.update({
        'favoriteProducts': FieldValue.arrayUnion([productId]),
      });
    } catch (e) {
      throw Exception('Failed to add to favorites: $e');
    }
  }

  // Remove product from favorites
  Future<void> removeFromFavorites(String productId) async {
    final user = currentUser;
    if (user == null) throw Exception("User not logged in");

    try {
      final docRef = _firestore.collection('users').doc(user.uid);
      await docRef.update({
        'favoriteProducts': FieldValue.arrayRemove([productId]),
      });
    } catch (e) {
      throw Exception('Failed to remove from favorites: $e');
    }
  }

  // Load user's favorite products
  Future<List<String>> loadFavorites() async {
    final user = currentUser;
    if (user == null) return [];

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      final data = doc.data();
      if (data != null && data.containsKey('favoriteProducts')) {
        return List<String>.from(data['favoriteProducts']);
      }
      return [];
    } catch (e) {
      print('Error loading favorites: $e');
      return [];
    }
  }
}