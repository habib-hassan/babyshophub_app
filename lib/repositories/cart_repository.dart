import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartRepository {
  final String baseUrl = 'http://192.168.100.46:8000/api';

  Future<Map<String, String>> _getHeaders() async {
    // You can get token from SharedPreferences
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // 'Authorization': 'Bearer $token',
    };
  }

  Future<List<CartItemModel>> getCartItems() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/cart'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> items = data['cart_items'] ?? [];
        return items.map((item) => CartItemModel.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load cart: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch cart: $e');
    }
  }

  Future<void> addToCart({required int productId, required int quantity}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/cart/add'),
        headers: await _getHeaders(),
        body: json.encode({
          'product_id': productId,
          'quantity': quantity,
        }),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to add to cart: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to add to cart: $e');
    }
  }

  Future<void> updateCartItem({required int cartItemId, required int quantity}) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/cart/update'),
        headers: await _getHeaders(),
        body: json.encode({
          'cart_item_id': cartItemId,
          'quantity': quantity,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update cart: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to update cart: $e');
    }
  }

  Future<void> removeCartItem(int cartItemId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/cart/remove/$cartItemId'),
        headers: await _getHeaders(),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to remove item: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to remove item: $e');
    }
  }
}