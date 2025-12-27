import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/wishlist_model.dart';

class WishlistService {
  static const String _wishlistKey = 'user_wishlist';

  // Get user wishlist from local storage
  Future<List<WishlistModel>> getUserWishlist() async {
    try {
      print('🚀 [WishlistService] Getting wishlist from local storage...');

      final prefs = await SharedPreferences.getInstance();
      final wishlistJson = prefs.getString(_wishlistKey);

      if (wishlistJson == null || wishlistJson.isEmpty) {
        print('📭 [WishlistService] No wishlist found in storage');
        return [];
      }

      final List<dynamic> wishlistData = json.decode(wishlistJson);
      print('📊 [WishlistService] Found ${wishlistData.length} items in storage');

      final List<WishlistModel> wishlist = wishlistData.map((item) {
        return WishlistModel.fromJson(item);
      }).toList();

      return wishlist;
    } catch (e) {
      print('💥 [WishlistService] Error getting wishlist: $e');
      return [];
    }
  }

  // Add to wishlist (local storage)
  Future<Map<String, dynamic>> addToWishlist({
    required int productId,
    required String productName,
    required double price,
    required String imageUrl,
  }) async {
    try {
      print('➕ [WishlistService] Adding product $productId to local wishlist');

      final prefs = await SharedPreferences.getInstance();
      List<WishlistModel> currentWishlist = await getUserWishlist();

      // Check if already exists
      if (currentWishlist.any((item) => item.productId == productId)) {
        print('ℹ️ [WishlistService] Product already in wishlist');
        return {
          'success': true,
          'message': 'Already in wishlist',
          'already_exists': true
        };
      }

      // Create new wishlist item
      final newItem = WishlistModel(
        id: DateTime.now().millisecondsSinceEpoch,
        productId: productId,
        productName: productName,
        price: price,
        imageUrl: imageUrl,
        inStock: true,
        addedAt: DateTime.now(),
      );

      // Add to list
      currentWishlist.insert(0, newItem);

      // Save to storage
      final wishlistJson = json.encode(currentWishlist.map((item) => item.toJson()).toList());
      await prefs.setString(_wishlistKey, wishlistJson);

      print('✅ [WishlistService] Added to local wishlist. Total items: ${currentWishlist.length}');

      return {
        'success': true,
        'message': 'Added to wishlist',
        'wishlist_item': newItem.toJson()
      };
    } catch (e) {
      print('💥 [WishlistService] Error adding to wishlist: $e');
      return {
        'success': false,
        'message': 'Error: $e'
      };
    }
  }

  // Remove from wishlist (local storage)
  Future<Map<String, dynamic>> removeFromWishlist(int wishlistId) async {
    try {
      print('➖ [WishlistService] Removing item $wishlistId from local wishlist');

      final prefs = await SharedPreferences.getInstance();
      List<WishlistModel> currentWishlist = await getUserWishlist();

      // Find and remove item
      final initialLength = currentWishlist.length;
      currentWishlist.removeWhere((item) => item.id == wishlistId);

      if (currentWishlist.length == initialLength) {
        print('⚠️ [WishlistService] Item not found in wishlist');
        return {
          'success': true,
          'message': 'Item not found',
          'not_found': true
        };
      }

      // Save updated list
      final wishlistJson = json.encode(currentWishlist.map((item) => item.toJson()).toList());
      await prefs.setString(_wishlistKey, wishlistJson);

      print('✅ [WishlistService] Removed from local wishlist. Remaining items: ${currentWishlist.length}');

      return {
        'success': true,
        'message': 'Removed from wishlist'
      };
    } catch (e) {
      print('💥 [WishlistService] Error removing from wishlist: $e');
      return {
        'success': false,
        'message': 'Error: $e'
      };
    }
  }

  // Remove by product ID
  Future<Map<String, dynamic>> removeByProductId(int productId) async {
    try {
      print('➖ [WishlistService] Removing product $productId from local wishlist');

      final prefs = await SharedPreferences.getInstance();
      List<WishlistModel> currentWishlist = await getUserWishlist();

      // Find item
      final item = currentWishlist.firstWhere(
            (item) => item.productId == productId,
        orElse: () => WishlistModel(
          id: 0,
          productId: 0,
          productName: '',
          price: 0,
          imageUrl: '',
          inStock: true,
          addedAt: DateTime.now(),
        ),
      );

      if (item.id == 0) {
        print('⚠️ [WishlistService] Product not found in wishlist');
        return {
          'success': true,
          'message': 'Product not found in wishlist',
          'not_found': true
        };
      }

      return await removeFromWishlist(item.id);
    } catch (e) {
      print('💥 [WishlistService] Error removing by product ID: $e');
      return {
        'success': false,
        'message': 'Error: $e'
      };
    }
  }

  // Clear wishlist
  Future<Map<String, dynamic>> clearWishlist() async {
    try {
      print('🗑️ [WishlistService] Clearing local wishlist');

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_wishlistKey);

      print('✅ [WishlistService] Wishlist cleared');

      return {
        'success': true,
        'message': 'Wishlist cleared'
      };
    } catch (e) {
      print('💥 [WishlistService] Error clearing wishlist: $e');
      return {
        'success': false,
        'message': 'Error: $e'
      };
    }
  }

  // Check if product is in wishlist
  Future<Map<String, dynamic>> isInWishlist(int productId) async {
    try {
      print('🔍 [WishlistService] Checking if product $productId is in local wishlist');

      final wishlist = await getUserWishlist();
      final item = wishlist.firstWhere(
            (item) => item.productId == productId,
        orElse: () => WishlistModel(
          id: 0,
          productId: 0,
          productName: '',
          price: 0,
          imageUrl: '',
          inStock: true,
          addedAt: DateTime.now(),
        ),
      );

      final inWishlist = item.id != 0;
      print('📊 [WishlistService] Check result: $inWishlist');

      return {
        'success': true,
        'in_wishlist': inWishlist,
        'wishlist_id': inWishlist ? item.id : null
      };
    } catch (e) {
      print('💥 [WishlistService] Error checking wishlist: $e');
      return {
        'success': false,
        'in_wishlist': false,
        'message': 'Error: $e'
      };
    }
  }
}