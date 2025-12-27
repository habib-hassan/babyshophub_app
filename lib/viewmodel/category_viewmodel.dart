// lib/viewmodel/category_viewmodel.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/category_model.dart';

class CategoryViewModel with ChangeNotifier {
  final String baseUrl = 'http://192.168.100.46:8000/api';

  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;
  CategoryModel? _selectedCategory;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  CategoryModel? get selectedCategory => _selectedCategory;

  // Get headers with authorization token
  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // Fetch all categories from API
  Future<void> fetchCategories() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await http.get(
        Uri.parse('$baseUrl/categories'),
        headers: await _getHeaders(),
      ).timeout(const Duration(seconds: 30));

      print('API Response Status: ${response.statusCode}');
      print('API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _parseApiResponse(data);
      } else {
        throw Exception('Server returned status code: ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      _errorMessage = 'Network error: $e';
      print('Network error: $e');
    } on FormatException catch (e) {
      _errorMessage = 'Invalid JSON format: $e';
      print('JSON format error: $e');
    } catch (error) {
      _errorMessage = 'Error fetching categories: $error';
      print('Error: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Parse API response with different structures
  void _parseApiResponse(dynamic data) {
    try {
      if (data is Map<String, dynamic>) {
        // Handle Laravel API response format
        if (data.containsKey('data') && data['data'] is List) {
          final categoriesData = data['data'] as List;
          _categories = categoriesData
              .where((item) => item is Map<String, dynamic>)
              .map((item) => CategoryModel.fromJson(item))
              .toList();
        } else if (data.containsKey('categories') && data['categories'] is List) {
          final categoriesData = data['categories'] as List;
          _categories = categoriesData
              .where((item) => item is Map<String, dynamic>)
              .map((item) => CategoryModel.fromJson(item))
              .toList();
        } else if (data.containsKey('success') && data['success'] == true && data['data'] is List) {
          final categoriesData = data['data'] as List;
          _categories = categoriesData
              .where((item) => item is Map<String, dynamic>)
              .map((item) => CategoryModel.fromJson(item))
              .toList();
        } else {
          // Try to parse as direct list of categories
          _categories = data.entries
              .where((entry) => entry.value is Map<String, dynamic>)
              .map((entry) => CategoryModel.fromJson(entry.value))
              .toList();
        }
      } else if (data is List) {
        // Direct array of categories
        _categories = data
            .where((item) => item is Map<String, dynamic>)
            .map((item) => CategoryModel.fromJson(item))
            .toList();
      }

      print('Successfully loaded ${_categories.length} categories');
      if (_categories.isNotEmpty) {
        print('First category: ${_categories.first.name}');
      }
    } catch (e) {
      _errorMessage = 'Error parsing categories: $e';
      print('Parse error: $e');
      _categories = [];
    }
  }

  // Set selected category
  void setSelectedCategory(CategoryModel category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // Clear selected category
  void clearSelectedCategory() {
    _selectedCategory = null;
    notifyListeners();
  }

  // Get category by ID
  CategoryModel? getCategoryById(int id) {
    try {
      return _categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get category by slug
  CategoryModel? getCategoryBySlug(String slug) {
    try {
      return _categories.firstWhere((category) => category.slug == slug);
    } catch (e) {
      return null;
    }
  }

  // Refresh categories
  Future<void> refreshCategories() async {
    await fetchCategories();
  }
}