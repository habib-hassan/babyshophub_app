import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';

class OrderViewModel with ChangeNotifier {
  final OrderService _orderService = OrderService();

  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String? _error;
  String? _successMessage;
  String _selectedFilter = 'All';

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;
  String get selectedFilter => _selectedFilter;

  List<String> get filterOptions => ['All', 'Pending', 'Completed', 'Processing', 'Shipped', 'Delivered', 'Cancelled'];

  List<OrderModel> get filteredOrders {
    if (_selectedFilter == 'All') return _orders;
    return _orders.where((order) => order.status == _selectedFilter).toList();
  }

  // Fetch user orders
  Future<void> fetchUserOrders(String token) async {
    if (token.isEmpty) {
      _error = 'Authentication required';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      final orders = await _orderService.getUserOrders(token);

      if (orders.isEmpty) {
        _orders = [];
        _successMessage = 'No orders found';
      } else {
        _orders = orders;
      }

    } catch (e) {
      _error = 'Failed to load orders';
      // For testing, show mock data
      _orders = _getMockOrders();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Place order
  Future<bool> placeOrder(String token) async {
    _isLoading = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      final result = await _orderService.placeOrder(token);

      if (result['success'] == true) {
        _successMessage = result['message'];
        // Refresh orders after placing new order
        await fetchUserOrders(token);
        return true;
      } else {
        _error = result['message'];
        return false;
      }
    } catch (e) {
      _error = 'Failed to place order: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get order details
  Future<OrderModel?> getOrderDetails(int orderId, String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final order = await _orderService.getOrderDetails(orderId, token);
      return order;
    } catch (e) {
      _error = 'Failed to load order details: $e';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cancel order
  Future<bool> cancelOrder(int orderId, String token) async {
    _isLoading = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(Duration(seconds: 1));

      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index != -1) {
        final updatedOrder = OrderModel(
          id: _orders[index].id,
          orderNumber: _orders[index].orderNumber,
          totalAmount: _orders[index].totalAmount,
          status: 'Cancelled',
          paymentStatus: _orders[index].paymentStatus,
          createdAt: _orders[index].createdAt,
          items: _orders[index].items,
        );
        _orders[index] = updatedOrder;

        _successMessage = 'Order cancelled successfully';
        notifyListeners();
        return true;
      }
      _error = 'Order not found';
      return false;
    } catch (e) {
      _error = 'Failed to cancel order: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Set filter
  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  // Clear messages
  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  // Mock data for testing
  List<OrderModel> _getMockOrders() {
    return [
      OrderModel(
        id: 1001,
        orderNumber: 'ORD-1001',
        totalAmount: 2999.99,
        status: 'Processing',
        paymentStatus: 'Paid',
        createdAt: DateTime.now().subtract(Duration(days: 1)),
        items: [
          OrderItem(
            id: 1,
            productId: 101,
            productName: 'Premium Baby Diapers',
            quantity: 2,
            price: 999.99,
            productImage: 'https://images.unsplash.com/photo-1584839404046-3dcd195d379f',
          ),
        ],
      ),
      OrderModel(
        id: 1002,
        orderNumber: 'ORD-1002',
        totalAmount: 1499.50,
        status: 'Completed',
        paymentStatus: 'Paid',
        createdAt: DateTime.now().subtract(Duration(days: 3)),
        items: [
          OrderItem(
            id: 2,
            productId: 102,
            productName: 'Baby Milk Powder',
            quantity: 1,
            price: 1499.50,
            productImage: 'https://images.unsplash.com/photo-1516627145497-4d14bca5d8f3',
          ),
        ],
      ),
    ];
  }
}