class CategoryModel {
  final int id;
  final String name;
  final String slug;
  final int productsCount;

  CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.productsCount,
  });

  // Optional parameters constructor for error handling
  CategoryModel.error({required this.id, required this.name})
      : slug = '',
        productsCount = 0;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json["id"] ?? 0,
      name: json["name"] ?? 'Unknown',
      slug: json["slug"] ?? '',
      productsCount: json["products_count"] ?? 0,
    );
  }
}