import '../services/api_service.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

class HomeRepository {
  final ApiService _api = ApiService();

  Future<List<CategoryModel>> fetchCategories() async {
    final res = await _api.get('/categories');
    if (res['status'] == true && res['categories'] is List) {
      return (res['categories'] as List)
          .map((e) => CategoryModel.fromJson(e))
          .toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  Future<List<ProductModel>> fetchProducts({int? categoryId, String? search}) async {
    final params = <String, String>{};
    if (categoryId != null && categoryId != 0) params['category_id'] = categoryId.toString();
    if (search != null && search.isNotEmpty) params['search'] = search;

    final res = await _api.get('/products', params);
    if (res['status'] == true && res['products'] is List) {
      return (res['products'] as List)
          .map((e) => ProductModel.fromJson(e))
          .toList();
    } else {
      return []; // no products found
    }
  }
}
