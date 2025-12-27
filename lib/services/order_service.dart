import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/order_model.dart';

class OrderService {
  static const String baseUrl = 'http://192.168.100.46:8000/api';

  // Get current user's orders
  Future<List<OrderModel>> getUserOrders(String token) async {
    try {
      print('🔄 Fetching orders from API...');
      final response = await http.get(
        Uri.parse('$baseUrl/orders'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Status Code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        print('📊 API Status: ${data['status']}');

        if (data['status'] == true) {
          final orders = data['orders'] as List? ?? [];
          print('✅ Found ${orders.length} orders');

          List<OrderModel> parsedOrders = [];
          for (var i = 0; i < orders.length; i++) {
            try {
              final orderData = orders[i];
              if (orderData is Map<String, dynamic>) {
                final order = OrderModel.fromJson(orderData);
                parsedOrders.add(order);
                print('✅ Parsed order ${i + 1} successfully');
              } else if (orderData is Map) {
                final convertedData = Map<String, dynamic>.from(orderData);
                final order = OrderModel.fromJson(convertedData);
                parsedOrders.add(order);
                print('✅ Parsed order ${i + 1} successfully (converted)');
              }
            } catch (e, stackTrace) {
              print('❌ Error parsing order ${i + 1}: $e');
              print('❌ Problematic order data: ${orders[i]}');
            }
          }

          print('🎉 Successfully parsed ${parsedOrders.length} out of ${orders.length} orders');
          return parsedOrders;
        }
      } else {
        print('❌ HTTP Error: ${response.statusCode}');
      }
      return [];
    } catch (e, stackTrace) {
      print('❌ Exception fetching orders: $e');
      return [];
    }
  }

  // Place order
  Future<Map<String, dynamic>> placeOrder(String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/orders/place'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final Map<String, dynamic> data = json.decode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message']?.toString() ?? 'Order placed successfully',
        };
      } else {
        return {
          'success': false,
          'message': data['message']?.toString() ?? 'Failed to place order',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e'
      };
    }
  }

  // Get order details
  Future<OrderModel?> getOrderDetails(int orderId, String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/orders/$orderId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == true) {
          final orderData = data['order'];
          if (orderData is Map<String, dynamic>) {
            return OrderModel.fromJson(orderData);
          } else if (orderData is Map) {
            final convertedData = Map<String, dynamic>.from(orderData);
            return OrderModel.fromJson(convertedData);
          }
        }
      }
      return null;
    } catch (e) {
      print('Error fetching order details: $e');
      return null;
    }
  }

  // ✅ REAL Cancel order method with API call
  Future<Map<String, dynamic>> cancelOrder(int orderId, String token) async {
    try {
      print('🔄 Cancelling order $orderId...');
      final response = await http.put(
        Uri.parse('$baseUrl/orders/$orderId/cancel'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('📡 Cancel Order Status Code: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      final Map<String, dynamic> data = json.decode(response.body);

      if (response.statusCode == 200) {
        if (data['status'] == true) {
          return {
            'success': true,
            'message': data['message']?.toString() ?? 'Order cancelled successfully',
            'order': data['order'], // Return updated order data if available
          };
        } else {
          return {
            'success': false,
            'message': data['message']?.toString() ?? 'Failed to cancel order',
          };
        }
      } else if (response.statusCode == 400) {
        return {
          'success': false,
          'message': data['message']?.toString() ?? 'Order cannot be cancelled at this stage',
        };
      } else if (response.statusCode == 403) {
        return {
          'success': false,
          'message': data['message']?.toString() ?? 'Not authorized to cancel this order',
        };
      } else if (response.statusCode == 404) {
        return {
          'success': false,
          'message': data['message']?.toString() ?? 'Order not found',
        };
      } else {
        return {
          'success': false,
          'message': data['message']?.toString() ?? 'Failed to cancel order',
        };
      }
    } catch (e) {
      print('❌ Error cancelling order: $e');
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Alternative: POST method for cancellation if PUT doesn't work
  Future<Map<String, dynamic>> cancelOrderPost(int orderId, String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/orders/$orderId/cancel'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final Map<String, dynamic> data = json.decode(response.body);

      if (response.statusCode == 200) {
        if (data['status'] == true) {
          return {
            'success': true,
            'message': data['message']?.toString() ?? 'Order cancelled successfully',
          };
        } else {
          return {
            'success': false,
            'message': data['message']?.toString() ?? 'Failed to cancel order',
          };
        }
      } else {
        return {
          'success': false,
          'message': data['message']?.toString() ?? 'Failed to cancel order',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }
}