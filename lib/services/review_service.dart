import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/review_model.dart';

class ReviewService {
  static const String baseUrl = 'http://192.168.100.46:8000/api';

  // Product کے reviews fetch کریں
  Future<Map<String, dynamic>> getProductReviews(int productId) async {
    try {
      print('Fetching reviews for product: $productId');
      final response = await http.get(
        Uri.parse('$baseUrl/reviews/product/$productId'),
        headers: {'Accept': 'application/json'},
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true) {
          final List reviews = data['reviews'] ?? [];
          final List<ReviewModel> reviewList =
          reviews.map((review) => ReviewModel.fromJson(review)).toList();

          return {
            'success': true,
            'reviews': reviewList,
            'average_rating': data['average_rating'] ?? 0.0,
            'total_reviews': data['total_reviews'] ?? 0,
          };
        }
      }
      return {
        'success': false,
        'reviews': [],
        'average_rating': 0.0,
        'total_reviews': 0,
      };
    } catch (e) {
      print('Error fetching reviews: $e');
      return {
        'success': false,
        'reviews': [],
        'average_rating': 0.0,
        'total_reviews': 0,
        'error': e.toString(),
      };
    }
  }

  // نیا review add کریں
  Future<Map<String, dynamic>> addReview({
    required int productId,
    required int rating,
    required String review, // Change parameter name
    required String token,
  }) async {
    try {
      print('Sending review to API...');
      print('Product ID: $productId, Rating: $rating, Review: $review');

      final response = await http.post(
        Uri.parse('$baseUrl/reviews'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'product_id': productId,
          'rating': rating,
          'review': review, // API expects 'review' field
        }),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return {
          'success': data['status'] == true,
          'message': data['message'] ?? 'Review added successfully',
          'review': data['review'] != null ? ReviewModel.fromJson(data['review']) : null,
        };
      } else if (response.statusCode == 409) {
        // Duplicate review
        final data = json.decode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'You have already reviewed this product',
          'duplicate': true,
        };
      } else {
        final data = json.decode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to add review',
        };
      }
    } catch (e) {
      print('Error adding review: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Update review
  Future<Map<String, dynamic>> updateReview({
    required int reviewId,
    required int rating,
    required String review,
    required String token,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/reviews/$reviewId'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'rating': rating,
          'review': review,
        }),
      );

      print('Update Response status: ${response.statusCode}');
      print('Update Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': data['status'] == true,
          'message': data['message'] ?? 'Review updated successfully',
          'review': data['review'] != null ? ReviewModel.fromJson(data['review']) : null,
        };
      } else if (response.statusCode == 403) {
        return {
          'success': false,
          'message': 'You are not authorized to update this review',
        };
      } else {
        final data = json.decode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to update review',
        };
      }
    } catch (e) {
      print('Error updating review: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Delete review
  Future<Map<String, dynamic>> deleteReview({
    required int reviewId,
    required String token,
  }) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/reviews/$reviewId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('Delete Response status: ${response.statusCode}');
      print('Delete Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': data['status'] == true,
          'message': data['message'] ?? 'Review deleted successfully',
        };
      } else if (response.statusCode == 403) {
        return {
          'success': false,
          'message': 'You are not authorized to delete this review',
        };
      } else {
        final data = json.decode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to delete review',
        };
      }
    } catch (e) {
      print('Error deleting review: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Get user's reviews
  Future<Map<String, dynamic>> getUserReviews(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/reviews'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('User Reviews Response status: ${response.statusCode}');
      print('User Reviews Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true) {
          final List reviews = data['reviews'] ?? [];
          final List<ReviewModel> reviewList =
          reviews.map((review) => ReviewModel.fromJson(review)).toList();

          return {
            'success': true,
            'reviews': reviewList,
          };
        }
      }
      return {
        'success': false,
        'reviews': [],
      };
    } catch (e) {
      print('Error fetching user reviews: $e');
      return {
        'success': false,
        'reviews': [],
        'error': e.toString(),
      };
    }
  }
}