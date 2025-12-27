import 'package:flutter/foundation.dart';
import '../models/wishlist_model.dart';
import '../services/wishlist_service.dart';

class WishlistViewModel with ChangeNotifier {
  final WishlistService _wishlistService = WishlistService();

  List<WishlistModel> _wishlist = [];
  bool _isLoading = false;
  String? _error;
  String? _successMessage;

  List<WishlistModel> get wishlist => _wishlist;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;

  // Check if product is in wishlist
  bool isInWishlist(int productId) {
    final result = _wishlist.any((item) => item.productId == productId);
    print('🔍 [WishlistViewModel] isInWishlist($productId) = $result');
    return result;
  }

  // Get wishlist item by product ID
  WishlistModel? getWishlistItemByProductId(int productId) {
    try {
      final item = _wishlist.firstWhere((item) => item.productId == productId);
      print('🔍 [WishlistViewModel] Found item for product $productId');
      return item;
    } catch (e) {
      print('🔍 [WishlistViewModel] No item found for product $productId');
      return null;
    }
  }

  // Get wishlist item by ID
  WishlistModel? getWishlistItemById(int wishlistId) {
    try {
      return _wishlist.firstWhere((item) => item.id == wishlistId);
    } catch (e) {
      return null;
    }
  }

  // Fetch user wishlist from local storage
  Future<void> fetchUserWishlist() async {
    print('🔄 [WishlistViewModel] Fetching wishlist from local storage...');
    _setLoading(true);
    _setError(null);
    _setSuccessMessage(null);

    try {
      final wishlist = await _wishlistService.getUserWishlist();
      print('✅ [WishlistViewModel] Loaded ${wishlist.length} items from storage');

      _wishlist = wishlist;
      notifyListeners();

      _setSuccessMessage('Wishlist loaded');
    } catch (e) {
      print('💥 [WishlistViewModel] Error fetching wishlist: $e');
      _setError('Failed to load wishlist: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Add to wishlist
  Future<bool> addToWishlist({
    required int productId,
    required String productName,
    required double price,
    required String imageUrl,
  }) async {
    print('➕ [WishlistViewModel] Adding product $productId to local wishlist');
    _setLoading(true);
    _setError(null);
    _setSuccessMessage(null);

    try {
      // Check if already in wishlist
      if (isInWishlist(productId)) {
        print('ℹ️ [WishlistViewModel] Product $productId already in wishlist');
        _setSuccessMessage('Already in wishlist');
        return true;
      }

      final result = await _wishlistService.addToWishlist(
        productId: productId,
        productName: productName,
        price: price,
        imageUrl: imageUrl,
      );

      if (result['success'] == true) {
        // Refresh from storage
        await fetchUserWishlist();

        _setSuccessMessage(result['message'] ?? 'Added to wishlist');
        return true;
      } else {
        _setError(result['message'] ?? 'Failed to add to wishlist');
        return false;
      }
    } catch (e) {
      print('💥 [WishlistViewModel] Error adding to wishlist: $e');
      _setError('Failed to add to wishlist: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Remove from wishlist by product ID
  Future<bool> removeFromWishlistByProductId(int productId) async {
    print('➖ [WishlistViewModel] Removing product $productId from local wishlist');
    _setLoading(true);
    _setError(null);
    _setSuccessMessage(null);

    try {
      final item = getWishlistItemByProductId(productId);
      if (item != null) {
        // Remove from local list immediately for UI response
        _wishlist.removeWhere((wishlistItem) => wishlistItem.productId == productId);
        notifyListeners();

        final result = await _wishlistService.removeByProductId(productId);

        if (result['success'] == true) {
          _setSuccessMessage(result['message'] ?? 'Removed from wishlist');
          return true;
        } else {
          // If removal fails, refresh to restore state
          await fetchUserWishlist();
          _setError(result['message'] ?? 'Failed to remove from wishlist');
          return false;
        }
      } else {
        print('⚠️ [WishlistViewModel] Item not found for product $productId');
        _setError('Item not found in wishlist');
        return false;
      }
    } catch (e) {
      print('💥 [WishlistViewModel] Error removing from wishlist: $e');
      _setError('Failed to remove from wishlist: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Remove from wishlist by wishlist ID
  Future<bool> removeFromWishlist(int wishlistId) async {
    _setLoading(true);
    _setError(null);
    _setSuccessMessage(null);

    try {
      final index = _wishlist.indexWhere((item) => item.id == wishlistId);
      if (index != -1) {
        final productId = _wishlist[index].productId;

        // Remove from local list immediately
        _wishlist.removeAt(index);
        notifyListeners();

        final result = await _wishlistService.removeFromWishlist(wishlistId);

        if (result['success'] == true) {
          _setSuccessMessage(result['message'] ?? 'Removed from wishlist');
          return true;
        } else {
          await fetchUserWishlist();
          _setError(result['message'] ?? 'Failed to remove from wishlist');
          return false;
        }
      }

      _setError('Item not found in wishlist');
      return false;
    } catch (e) {
      _setError('Failed to remove from wishlist: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Clear wishlist
  Future<bool> clearWishlist() async {
    print('🗑️ [WishlistViewModel] Clearing local wishlist');
    _setLoading(true);
    _setError(null);
    _setSuccessMessage(null);

    try {
      // Clear local list first
      _wishlist.clear();
      notifyListeners();

      // Clear from storage
      final result = await _wishlistService.clearWishlist();

      if (result['success'] == true) {
        _setSuccessMessage(result['message'] ?? 'Wishlist cleared');
        return true;
      } else {
        _setError(result['message'] ?? 'Failed to clear wishlist');
        return false;
      }
    } catch (e) {
      print('💥 [WishlistViewModel] Error clearing wishlist: $e');
      _setError('Failed to clear wishlist: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Move wishlist item to cart
  Future<bool> moveToCart(int wishlistId) async {
    print('🛒 [WishlistViewModel] Moving item $wishlistId to cart');
    _setLoading(true);
    _setError(null);
    _setSuccessMessage(null);

    try {
      final item = getWishlistItemById(wishlistId);
      if (item != null) {
        // Remove from wishlist first
        final success = await removeFromWishlist(wishlistId);
        if (success) {
          // TODO: Add to cart functionality here
          _setSuccessMessage('Moved to cart');
          return true;
        }
      }
      _setError('Item not found in wishlist');
      return false;
    } catch (e) {
      _setError('Failed to move to cart: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Check if product is in wishlist
  Future<bool> checkIfInWishlist(int productId) async {
    try {
      final result = await _wishlistService.isInWishlist(productId);
      return result['success'] == true && result['in_wishlist'] == true;
    } catch (e) {
      print('💥 [WishlistViewModel] Error checking wishlist: $e');
      return false;
    }
  }

  // Helper methods
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  void _setError(String? error) {
    if (_error != error) {
      _error = error;
      if (error != null) {
        print('❌ [WishlistViewModel] Error: $error');
      }
      notifyListeners();
    }
  }

  void _setSuccessMessage(String? message) {
    if (_successMessage != message) {
      _successMessage = message;
      if (message != null) {
        print('✅ [WishlistViewModel] Success: $message');
      }
      notifyListeners();
    }
  }

  // Calculate total value of wishlist
  double get totalValue {
    return _wishlist.fold(0, (sum, item) => sum + item.currentPrice);
  }

  // Get count of items with discount
  int get discountedItemsCount {
    return _wishlist.where((item) => item.hasDiscount).length;
  }

  // Clear data
  void clearWishlistData() {
    _wishlist = [];
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  // Clear success message
  void clearSuccessMessage() {
    _successMessage = null;
    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}