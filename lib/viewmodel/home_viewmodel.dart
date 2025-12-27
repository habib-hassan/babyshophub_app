import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

class HomeViewModel extends ChangeNotifier {
  final String baseUrl = 'http://192.168.100.46:8000/api';

  // Private properties
  List<CategoryModel> _categories = [];
  List<ProductModel> _products = [];
  String? _errorMessage;

  // Public getters
  List<CategoryModel> get categories => _categories;
  List<ProductModel> get products => _products;
  String? get errorMessage => _errorMessage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool isFetchingMore = false;
  bool hasMore = true;

  int _page = 1;
  int selectedCategoryId = 0;
  String searchQuery = '';

  // For UI
  List<Map<String, dynamic>> carouselItems = [
    {
      'imageUrl': 'https://i.pinimg.com/1200x/5f/fd/96/5ffd96009bccfcfdd357443722a89fa3.jpg',
      'title': 'Summer Sale!',
      'subtitle': 'Up to 50% off on baby clothes',
    },
    {
      'imageUrl': 'https://i.pinimg.com/1200x/8e/2a/2d/8e2a2de81aba2fb0ab009c344a569cf5.jpg',
      'title': 'New Arrivals',
      'subtitle': 'Latest toys and accessories',
    },
    {
      'imageUrl': 'https://i.pinimg.com/736x/12/84/04/1284047544860ef6c485324d1d78620b.jpg',
      'title': 'Premium Diapers',
      'subtitle': 'Extra soft & comfortable',
    },
  ];

  int currentCarouselIndex = 0;
  int selectedCategoryIndex = 0;

  // Debug flag
  bool _enableDebug = true;

  void _debugPrint(String message) {
    if (_enableDebug) {
      print('[HomeViewModel] $message');
    }
  }

  // Helper methods
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  void _setError(String? error) {
    if (_errorMessage != error) {
      _errorMessage = error;
      notifyListeners();
    }
  }

  void _updateCategories(List<CategoryModel> newCategories) {
    if (!listEquals(_categories, newCategories)) {
      _categories = newCategories;
      notifyListeners();
    }
  }

  void _updateProducts(List<ProductModel> newProducts) {
    if (!listEquals(_products, newProducts)) {
      _products = newProducts;
      notifyListeners();
    }
  }

  // Get authentication headers
  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // Fetch categories with improved error handling
  Future<void> fetchCategories() async {
    try {
      _setLoading(true);
      _setError(null);

      _debugPrint('Fetching categories from: $baseUrl/categories');

      final response = await http.get(
        Uri.parse('$baseUrl/categories'),
        headers: await _getHeaders(),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is Map) {
          dynamic categoriesData;

          if (data['data'] != null) {
            categoriesData = data['data'];
          } else if (data['categories'] != null) {
            categoriesData = data['categories'];
          } else if (data['results'] != null) {
            categoriesData = data['results'];
          } else if (data['success'] == true) {
            categoriesData = data['data'] ?? data['categories'] ?? data['results'];
          }

          if (categoriesData is List && categoriesData.isNotEmpty) {
            final newCategories = categoriesData.map<CategoryModel>((cat) {
              try {
                return CategoryModel.fromJson(cat);
              } catch (e) {
                return CategoryModel(
                  id: 0,
                  name: 'Unknown',
                  slug: 'unknown',
                  productsCount: 0,
                );
              }
            }).toList();

            _updateCategories(newCategories.where((cat) => cat.id > 0).toList());
          } else {
            _updateCategories([]);
          }
        } else if (data is List) {
          final newCategories = data.map<CategoryModel>((cat) {
            try {
              return CategoryModel.fromJson(cat);
            } catch (e) {
              return CategoryModel(
                id: 0,
                name: 'Unknown',
                slug: 'unknown',
                productsCount: 0,
              );
            }
          }).toList();
          _updateCategories(newCategories.where((cat) => cat.id > 0).toList());
        } else {
          _setError('Invalid categories data format');
          _updateCategories([]);
        }
      } else {
        _setError('Failed to load categories (${response.statusCode})');
        _updateCategories([]);
      }
    } catch (error) {
      _setError('Network error: ${error.toString()}');
      _updateCategories([]);
    } finally {
      _setLoading(false);
    }
  }

  // Fetch products
  Future<void> fetchProducts({bool reset = false}) async {
    try {
      _setLoading(true);
      _setError(null);

      final Map<String, String> queryParams = {};

      if (selectedCategoryId > 0) {
        queryParams['category_id'] = selectedCategoryId.toString();
      }

      if (searchQuery.isNotEmpty) {
        queryParams['search'] = searchQuery;
      }

      final uri = Uri.parse('$baseUrl/products').replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: await _getHeaders());

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<ProductModel> loadedProducts = [];

        if (data is Map) {
          dynamic productsData;

          if (data['data'] != null) {
            productsData = data['data'];
          } else if (data['products'] != null) {
            productsData = data['products'];
          } else if (data['results'] != null) {
            productsData = data['results'];
          } else if (data['success'] == true) {
            productsData = data['data'] ?? data['products'] ?? data['results'];
          }

          if (productsData is List) {
            loadedProducts = productsData.map<ProductModel>((product) {
              try {
                return ProductModel.fromJson(product);
              } catch (e) {
                return ProductModel(
                  id: 0,
                  name: 'Unknown',
                  categoryId: 0,
                  slug: '',
                  description: '',
                  price: '0.0',
                  stock: 0,
                  imageUrl: '',
                );
              }
            }).toList();
          }
        } else if (data is List) {
          loadedProducts = data.map<ProductModel>((product) {
            try {
              return ProductModel.fromJson(product);
            } catch (e) {
              return ProductModel(
                id: 0,
                name: 'Unknown',
                categoryId: 0,
                slug: '',
                description: '',
                price: '0.0',
                stock: 0,
                imageUrl: '',
              );
            }
          }).toList();
        }

        final validProducts = loadedProducts.where((product) => product.id > 0).toList();

        if (reset) {
          _updateProducts(validProducts);
        } else {
          final newProducts = [..._products, ...validProducts];
          _updateProducts(newProducts);
        }
      } else {
        _setError('Failed to load products (${response.statusCode})');
        _updateProducts([]);
      }
    } catch (error) {
      _setError('Network error: ${error.toString()}');
      _updateProducts([]);
    } finally {
      _setLoading(false);
    }
  }

  // UI Methods - یہ methods آپ کے existing code کے لیے ضروری ہیں
  void updateCarouselIndex(int index) {
    if (currentCarouselIndex != index) {
      currentCarouselIndex = index;
      notifyListeners();
    }
  }

  void selectCategory(int index) {
    if (selectedCategoryIndex != index) {
      selectedCategoryIndex = index;
      selectedCategoryId = index == 0 ? 0 : _categories[index - 1].id;
      fetchProducts(reset: true);
    }
  }

  void setCategory(int id) {
    selectedCategoryId = id;
    // Find index
    if (id == 0) {
      selectedCategoryIndex = 0;
    } else {
      selectedCategoryIndex = _categories.indexWhere((cat) => cat.id == id) + 1;
    }
    fetchProducts(reset: true);
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    fetchProducts(reset: true);
  }

  void clearSearch() {
    searchQuery = '';
    fetchProducts(reset: true);
  }

  Future<void> refreshData() async {
    await fetchCategories();
    await fetchProducts(reset: true);
  }

  Future<void> refresh() async {
    await refreshData();
  }

  List<ProductModel> get featuredProducts {
    return _products.length > 4 ? _products.sublist(0, 4) : _products;
  }

  // یہ method آپ کے home_screen.dart میں استعمال ہو رہی ہے
  void fetchMoreProducts() {
    // Simple implementation - you can add pagination later
    _debugPrint('Load more products');
    // اگر آپ pagination چاہتے ہیں تو یہاں logic add کریں
    _page++;
    fetchProducts(reset: false);
  }

  // Get product by ID from local list - یہ method آپ کے product_detail_screen میں استعمال ہو رہی ہے
  ProductModel? getProductById(int productId) {
    try {
      return _products.firstWhere((product) => product.id == productId);
    } catch (e) {
      _debugPrint('Product not found locally: $productId');
      return null;
    }
  }

  // Fetch single product from API - یہ method آپ کے product_detail_screen میں استعمال ہو رہی ہے
  Future<ProductModel?> fetchProductById(int productId) async {
    try {
      _setLoading(true);
      _setError(null);

      _debugPrint('Fetching single product: $productId');

      final response = await http.get(
        Uri.parse('$baseUrl/products/$productId'),
        headers: await _getHeaders(),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _debugPrint('Product detail response: $data');

        if (data is Map && data['success'] == true) {
          dynamic productData;

          if (data['data'] != null) {
            productData = data['data'];
          } else if (data['product'] != null) {
            productData = data['product'];
          }

          if (productData != null) {
            final product = ProductModel.fromJson(productData);

            // Update or add to products list
            final index = _products.indexWhere((p) => p.id == product.id);
            if (index != -1) {
              _products[index] = product;
            } else {
              _products.add(product);
            }

            _debugPrint('Successfully loaded product: ${product.name}');
            notifyListeners();
            return product;
          }
        }
      }

      _debugPrint('Failed to fetch product: ${response.statusCode}');
      _setError('Failed to load product');
      return null;

    } catch (error) {
      _debugPrint('Error fetching product: $error');
      _setError('Network error: ${error.toString()}');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // Dummy data for testing
  void addDummyData() {
    _updateCategories([
      CategoryModel(id: 1, name: 'Diapers', slug: 'diapers', productsCount: 10),
      CategoryModel(id: 2, name: 'Clothes', slug: 'clothes', productsCount: 15),
      CategoryModel(id: 3, name: 'Toys', slug: 'toys', productsCount: 20),
    ]);

    _updateProducts([
      ProductModel(
        id: 1,
        name: 'Premium Diapers',
        price: '24.99',
        imageUrl: 'https://example.com/image1.jpg',
        categoryId: 1,
        slug: 'premium-diapers',
        description: 'Soft diapers',
        stock: 50,
      ),
      ProductModel(
        id: 2,
        name: 'Baby Onesie',
        price: '19.99',
        imageUrl: 'https://example.com/image2.jpg',
        categoryId: 2,
        slug: 'baby-onesie',
        description: 'Cotton onesie',
        stock: 30,
      ),
    ]);
  }
}