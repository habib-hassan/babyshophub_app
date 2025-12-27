// lib/viewmodel/profile_viewmodel.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/address_model.dart';
import '../models/order_model.dart';
import '../models/review_model.dart';

class ProfileViewModel with ChangeNotifier {
  final String baseUrl = 'http://192.168.100.46:8000/api';

  List<AddressModel> _addresses = [];
  List<OrderModel> _orders = [];
  List<ReviewModel> _reviews = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AddressModel> get addresses => _addresses;
  List<OrderModel> get orders => _orders;
  List<ReviewModel> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // Fetch addresses
  Future<void> fetchAddresses() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await http.get(
        Uri.parse('$baseUrl/addresses'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true) {
          _addresses = (data['addresses'] as List)
              .map((item) => AddressModel.fromJson(item))
              .toList();
        }
      } else {
        throw Exception('Failed to load addresses');
      }
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add new address
  Future<void> addAddress({
    required String addressLine1,
    String? addressLine2,
    required String city,
    required String state,
    required String postalCode,
    required String country,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.post(
        Uri.parse('$baseUrl/addresses/add'),
        headers: await _getHeaders(),
        body: json.encode({
          'address_line1': addressLine1,
          'address_line2': addressLine2,
          'city': city,
          'state': state,
          'postal_code': postalCode,
          'country': country,
        }),
      );

      if (response.statusCode == 201) {
        await fetchAddresses(); // Refresh addresses
      } else {
        throw Exception('Failed to add address');
      }
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch orders
  Future<void> fetchOrders() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await http.get(
        Uri.parse('$baseUrl/orders/history'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true) {
          _orders = (data['orders'] as List)
              .map((item) => OrderModel.fromJson(item))
              .toList();
        }
      } else {
        throw Exception('Failed to load orders');
      }
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch order details
  Future<OrderModel> fetchOrderDetails(int orderId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/orders/$orderId'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true) {
          return OrderModel.fromJson(data['order']);
        }
      }
      throw Exception('Failed to load order details');
    } catch (error) {
      rethrow;
    }
  }

  // Place order
  Future<void> placeOrder() async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.post(
        Uri.parse('$baseUrl/orders/place'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 201) {
        await fetchOrders(); // Refresh orders
      } else {
        throw Exception('Failed to place order');
      }
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch reviews
  Future<void> fetchReviews() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await http.get(
        Uri.parse('$baseUrl/reviews/my'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true) {
          _reviews = (data['reviews'] as List)
              .map((item) => ReviewModel.fromJson(item))
              .toList();
        }
      } else {
        throw Exception('Failed to load reviews');
      }
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add review
  Future<void> addReview({
    required int productId,
    required int rating,
    required String comment,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.post(
        Uri.parse('$baseUrl/reviews/add'),
        headers: await _getHeaders(),
        body: json.encode({
          'product_id': productId,
          'rating': rating,
          'comment': comment,
        }),
      );

      if (response.statusCode == 201) {
        await fetchReviews(); // Refresh reviews
      } else {
        throw Exception('Failed to add review');
      }
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}