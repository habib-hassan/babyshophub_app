class OrderItem {
  final int id;
  final int productId;
  final String productName;
  final int quantity;
  final double price;
  final String? productImage;

  OrderItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    this.productImage,
  });

  double get subtotal => price * quantity;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    // Helper function to convert any value to double
    double parseToDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) {
        try {
          return double.parse(value);
        } catch (e) {
          return 0.0;
        }
      }
      return 0.0;
    }

    // Helper function to convert any value to int
    int parseToInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) {
        try {
          return int.parse(value);
        } catch (e) {
          return 0;
        }
      }
      return 0;
    }

    // Get product name from product relation
    String productName = 'Unknown Product';
    final product = json['product'];
    if (product is Map<String, dynamic>) {
      productName = product['name']?.toString() ?? 'Unknown Product';
    } else if (product is Map<dynamic, dynamic>) {
      productName = (product['name'] as String?) ?? 'Unknown Product';
    }

    // Get product image from product relation
    String? productImage;
    final productData = json['product'];
    if (productData is Map<String, dynamic>) {
      productImage = productData['image_url']?.toString();
    } else if (productData is Map<dynamic, dynamic>) {
      productImage = (productData['image_url'] as String?);
    }

    return OrderItem(
      id: parseToInt(json['id']),
      productId: parseToInt(json['product_id']),
      productName: productName,
      quantity: parseToInt(json['quantity']),
      price: parseToDouble(json['price']),
      productImage: productImage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'price': price,
      'product_image': productImage,
    };
  }
}

class OrderModel {
  final int id;
  final String orderNumber;
  final double totalAmount;
  final String status;
  final String paymentStatus;
  final DateTime createdAt;
  final List<OrderItem> items;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.totalAmount,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    // Helper function to convert any value to double
    double parseToDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) {
        try {
          return double.parse(value);
        } catch (e) {
          return 0.0;
        }
      }
      return 0.0;
    }

    // Helper function to convert any value to int
    int parseToInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) {
        try {
          return int.parse(value);
        } catch (e) {
          return 0;
        }
      }
      return 0;
    }

    final orderId = parseToInt(json['id']);

    // Parse items
    List<OrderItem> orderItems = [];
    final itemsData = json['items'];

    if (itemsData is List) {
      for (var item in itemsData) {
        if (item is Map<String, dynamic>) {
          try {
            final orderItem = OrderItem.fromJson(item);
            orderItems.add(orderItem);
          } catch (e) {
            print('Error parsing order item: $e');
          }
        } else if (item is Map<dynamic, dynamic>) {
          try {
            // Convert Map<dynamic, dynamic> to Map<String, dynamic>
            final convertedItem = Map<String, dynamic>.from(item);
            final orderItem = OrderItem.fromJson(convertedItem);
            orderItems.add(orderItem);
          } catch (e) {
            print('Error parsing order item: $e');
          }
        }
      }
    }

    return OrderModel(
      id: orderId,
      orderNumber: 'ORD-$orderId',
      totalAmount: parseToDouble(json['total_amount']),
      status: _mapStatus((json['status'] as String?) ?? 'pending'),
      paymentStatus: (json['payment_status'] as String?) ?? 'pending',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
      items: orderItems,
    );
  }

  // Alternative constructor that accepts Map<dynamic, dynamic>
  factory OrderModel.fromDynamicMap(Map<dynamic, dynamic> json) {
    // Convert to Map<String, dynamic>
    final convertedJson = Map<String, dynamic>.from(json);
    return OrderModel.fromJson(convertedJson);
  }

  static String _mapStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'completed':
        return 'Completed';
      case 'processing':
        return 'Processing';
      case 'shipped':
        return 'Shipped';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'total_amount': totalAmount,
      'status': status,
      'payment_status': paymentStatus,
      'created_at': createdAt.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}