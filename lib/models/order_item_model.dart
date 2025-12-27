class OrderItemModel {
  final int id;
  final int productId;
  final String productName;
  final int quantity;
  final double price;
  final String? productImage;

  OrderItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    this.productImage,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] ?? 0,
      productId: json['product_id'] ?? 0,
      productName: json['product_name'] ?? 'Unknown Product',
      quantity: json['quantity'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      productImage: json['product_image'] ?? json['product']?['image_url'],
    );
  }

  double get subtotal => price * quantity;
}