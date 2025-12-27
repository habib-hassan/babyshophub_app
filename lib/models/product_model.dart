class ProductModel {
  final int id;
  final int categoryId;
  final String name;
  final String slug;
  final String description;
  final String price;
  final int stock;
  final String imageUrl;

  ProductModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.slug,
    required this.description,
    required this.price,
    required this.stock,
    required this.imageUrl,
  });

  bool get inStock => stock > 0;

  // Simplified constructor for error handling
  ProductModel.error({
    this.id = 0,
    this.categoryId = 0,
    this.name = 'Unknown',
    this.price = '0.0',
  })  : slug = '',
        description = '',
        stock = 0,
        imageUrl = 'https://via.placeholder.com/150';

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? 0,
      categoryId: json['category_id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      price: json['price']?.toString() ?? '0.0',
      stock: json['stock'] ?? 0,
      imageUrl: json['image_url'] ??
          'https://via.placeholder.com/150',
    );
  }
}