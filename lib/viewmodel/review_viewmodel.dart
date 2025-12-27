import 'package:flutter/foundation.dart';
import '../models/review_model.dart';
import '../services/review_service.dart';

class ReviewViewModel with ChangeNotifier {
  final ReviewService _reviewService = ReviewService();

  List<ReviewModel> _reviews = [];
  bool _isLoading = false;
  String? _error;
  String? _successMessage;
  double _averageRating = 0.0;
  int _totalReviews = 0;

  List<ReviewModel> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;
  double get averageRating => _averageRating;
  int get totalReviews => _totalReviews;

  // Fetch product reviews
  Future<void> fetchProductReviews(int productId) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _reviewService.getProductReviews(productId);

      if (result['success'] == true) {
        _reviews = result['reviews'];
        _averageRating = (result['average_rating'] as num).toDouble();
        _totalReviews = result['total_reviews'] ?? 0;
      } else {
        _setError(result['error'] ?? 'Failed to load reviews');
      }
    } catch (e) {
      _setError('Failed to load reviews: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Fetch user reviews (reviews given by current user)
  Future<void> fetchUserReviews(String token) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _reviewService.getUserReviews(token);

      if (result['success'] == true) {
        _reviews = result['reviews'];
      } else {
        _setError(result['error'] ?? 'Failed to load your reviews');
      }
    } catch (e) {
      _setError('Failed to load your reviews: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Add new review
  Future<bool> addReview({
    required int productId,
    required String productName,
    required int rating,
    required String review, // Change parameter name
    required String token,
  }) async {
    _setLoading(true);
    _setError(null);
    _setSuccessMessage(null);

    try {
      final result = await _reviewService.addReview(
        productId: productId,
        rating: rating,
        review: review, // Change here
        token: token,
      );

      if (result['success'] == true) {
        if (result['review'] != null) {
          // Add to local list from API response
          _reviews.insert(0, result['review'] as ReviewModel);
          _totalReviews++;

          // Recalculate average rating
          _calculateAverageRating();
        }
        _setSuccessMessage(result['message']);
        return true;
      } else {
        _setError(result['message']);
        return false;
      }
    } catch (e) {
      _setError('Failed to submit review: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update review
  Future<bool> updateReview({
    required int reviewId,
    required int rating,
    required String review, // Change parameter name
    required String token,
  }) async {
    _setLoading(true);
    _setError(null);
    _setSuccessMessage(null);

    try {
      final result = await _reviewService.updateReview(
        reviewId: reviewId,
        rating: rating,
        review: review, // Change here
        token: token,
      );

      if (result['success'] == true) {
        // Update in local list
        final index = _reviews.indexWhere((r) => r.id == reviewId);
        if (index != -1) {
          if (result['review'] != null) {
            _reviews[index] = result['review'] as ReviewModel;
          } else {
            _reviews[index] = ReviewModel(
              id: _reviews[index].id,
              userId: _reviews[index].userId,
              userName: _reviews[index].userName,
              productId: _reviews[index].productId,
              productName: _reviews[index].productName,
              rating: rating,
              review: review,
              createdAt: _reviews[index].createdAt,
              updatedAt: DateTime.now(),
            );
          }

          // Recalculate average rating
          _calculateAverageRating();
        }
        _setSuccessMessage(result['message']);
        return true;
      } else {
        _setError(result['message']);
        return false;
      }
    } catch (e) {
      _setError('Failed to update review: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete review
  Future<bool> deleteReview(int reviewId, String token) async {
    _setLoading(true);
    _setError(null);
    _setSuccessMessage(null);

    try {
      final result = await _reviewService.deleteReview(
        reviewId: reviewId,
        token: token,
      );

      if (result['success'] == true) {
        // Remove from local list
        _reviews.removeWhere((review) => review.id == reviewId);
        _totalReviews = _totalReviews > 0 ? _totalReviews - 1 : 0;

        // Recalculate average rating
        _calculateAverageRating();

        _setSuccessMessage(result['message']);
        return true;
      } else {
        _setError(result['message']);
        return false;
      }
    } catch (e) {
      _setError('Failed to delete review: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Get rating distribution
  Map<int, int> get ratingDistribution {
    final distribution = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final review in _reviews) {
      distribution[review.rating] = distribution[review.rating]! + 1;
    }
    return distribution;
  }

  // Helper methods
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  void _setError(String? error) {
    if (_error != error) {
      _error = error;
      notifyListeners();
    }
  }

  void _setSuccessMessage(String? message) {
    if (_successMessage != message) {
      _successMessage = message;
      notifyListeners();
    }
  }

  // Recalculate average rating
  void _calculateAverageRating() {
    if (_reviews.isEmpty) {
      _averageRating = 0.0;
      return;
    }

    final total = _reviews.fold(0, (sum, review) => sum + review.rating);
    _averageRating = total / _reviews.length;
  }

  // Clear reviews
  void clearReviews() {
    _reviews = [];
    _averageRating = 0.0;
    _totalReviews = 0;
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  // Check if user has reviewed a product
  bool hasUserReviewed(int productId, int userId) {
    return _reviews.any((review) =>
    review.productId == productId && review.userId == userId
    );
  }

  // Get user's review for a product
  ReviewModel? getUserReviewForProduct(int productId, int userId) {
    try {
      return _reviews.firstWhere((review) =>
      review.productId == productId && review.userId == userId
      );
    } catch (e) {
      return null;
    }
  }

  // Get reviews for a specific product
  List<ReviewModel> getReviewsForProduct(int productId) {
    return _reviews.where((review) => review.productId == productId).toList();
  }

}