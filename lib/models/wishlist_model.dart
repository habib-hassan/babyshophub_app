class WishlistModel {
  final int id;
  final int productId;
  final String productName;
  final double price;
  final String imageUrl;
  final double? discountPrice;
  final bool inStock;
  final DateTime addedAt;

  WishlistModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.price,
    required this.imageUrl,
    this.discountPrice,
    required this.inStock,
    required this.addedAt,
  });

  factory WishlistModel.fromJson(Map<String, dynamic> json) {
    return WishlistModel(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch,
      productId: json['productId'] ?? json['product_id'] ?? 0,
      productName: json['productName'] ?? json['product_name'] ?? 'Unknown Product',
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: json['imageUrl'] ?? json['image_url'] ?? '',
      discountPrice: json['discountPrice'] != null
          ? (json['discountPrice'] as num).toDouble()
          : null,
      inStock: json['inStock'] ?? json['in_stock'] ?? true,
      addedAt: json['addedAt'] != null
          ? DateTime.parse(json['addedAt'])
          : DateTime.now(),
    );
  }

  // toJson method for saving to shared preferences
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'price': price,
      'imageUrl': imageUrl,
      'discountPrice': discountPrice,
      'inStock': inStock,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  double get currentPrice => discountPrice ?? price;

  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  double? get discountPercentage {
    if (hasDiscount) {
      return ((price - discountPrice!) / price * 100).roundToDouble();
    }
    return null;
  }
}