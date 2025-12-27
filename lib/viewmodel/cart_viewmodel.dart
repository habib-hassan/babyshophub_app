import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';

class CartViewModel with ChangeNotifier {
  final String baseUrl = 'http://192.168.100.46:8000/api';

  List<CartItemModel> _cartItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CartItemModel> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  bool get isCartEmpty => _cartItems.isEmpty;
  String? get errorMessage => _errorMessage;
  int get itemCount => _cartItems.length;

  // Calculate total amount
  double get totalAmount {
    return _cartItems.fold(0.0, (sum, item) {
      try {
        final price = double.tryParse(item.product.price) ?? 0.0;
        return sum + (price * item.quantity);
      } catch (e) {
        return sum;
      }
    });
  }

  // Helper methods
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  void _setError(String? error) {
    if (_errorMessage != error) {
      _errorMessage = error;
      notifyListeners();
    }
  }

  void _updateCartItems(List<CartItemModel> newItems) {
    if (!listEquals(_cartItems, newItems)) {
      _cartItems = newItems;
      notifyListeners();
    }
  }

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // Check if product is in cart
  bool isProductInCart(int productId) {
    return _cartItems.any((item) => item.product.id == productId);
  }

  // Get cart item for a specific product
  CartItemModel? getCartItemForProduct(int productId) {
    try {
      return _cartItems.firstWhere((item) => item.product.id == productId);
    } catch (e) {
      return null;
    }
  }

  // Fetch cart
  Future<void> fetchCart() async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/cart'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> items = data['cart_items'] ?? [];
        final newCartItems = items.map((item) => CartItemModel.fromJson(item)).toList();
        _updateCartItems(newCartItems);
      } else {
        throw Exception('Failed to load cart: ${response.statusCode}');
      }
    } catch (error) {
      _setError(error.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Add product to cart
  Future<void> addToCart(ProductModel product, {int quantity = 1}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/cart/add'),
        headers: await _getHeaders(),
        body: json.encode({
          'product_id': product.id,
          'quantity': quantity,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchCart(); // Refresh cart
      } else {
        throw Exception('Failed to add to cart: ${response.statusCode}');
      }
    } catch (error) {
      _setError('Failed to add to cart: $error');
    }
  }

  // Add to cart with dialog
  Future<void> addToCartWithDialog(BuildContext context, ProductModel product, {int quantity = 1}) async {
    try {
      _setLoading(true);
      await addToCart(product, quantity: quantity);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${product.name} added to cart!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add to cart: $error'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      _setLoading(false);
    }
  }

  // Update quantity
  Future<void> updateQuantity(CartItemModel cartItem, int newQuantity) async {
    if (newQuantity < 1) {
      await removeFromCart(cartItem);
      return;
    }

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/cart/update'),
        headers: await _getHeaders(),
        body: json.encode({
          'cart_item_id': cartItem.id,
          'quantity': newQuantity,
        }),
      );

      if (response.statusCode == 200) {
        await fetchCart(); // Refresh cart
      } else {
        throw Exception('Failed to update cart: ${response.statusCode}');
      }
    } catch (error) {
      _setError('Failed to update quantity: $error');
    }
  }

  // Remove item from cart
  Future<void> removeFromCart(CartItemModel cartItem) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/cart/remove/${cartItem.id}'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        await fetchCart(); // Refresh cart
      } else {
        throw Exception('Failed to remove item: ${response.statusCode}');
      }
    } catch (error) {
      _setError('Failed to remove item: $error');
    }
  }

  // Clear entire cart
  Future<void> clearCart() async {
    try {
      for (final item in _cartItems) {
        final response = await http.delete(
          Uri.parse('$baseUrl/cart/remove/${item.id}'),
          headers: await _getHeaders(),
        );

        if (response.statusCode != 200) {
          throw Exception('Failed to remove item: ${response.statusCode}');
        }
      }

      _updateCartItems([]); // Clear local list
    } catch (error) {
      _setError('Failed to clear cart: $error');
    }
  }
}