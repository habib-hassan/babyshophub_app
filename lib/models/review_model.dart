class ReviewModel {
  final int id;
  final int userId;
  final String userName;
  final int productId;
  final String productName;
  final int rating;
  final String review; // Change from 'comment' to 'review'
  final DateTime createdAt;
  final DateTime updatedAt;

  ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.productId,
    required this.productName,
    required this.rating,
    required this.review, // Change here
    required this.createdAt,
    required this.updatedAt,
  });

  // Backward compatibility ke liye comment getter
  String get comment => review;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    // API se 'review' field aayega, lekin agar 'comment' bhi ho to use karein
    final reviewText = json['review'] ?? json['comment'] ?? '';

    return ReviewModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      userName: json['user_name'] ?? json['user']?['name'] ?? 'Anonymous',
      productId: json['product_id'] ?? 0,
      productName: json['product_name'] ?? json['product']?['name'] ?? 'Unknown Product',
      rating: json['rating'] ?? 0,
      review: reviewText, // Use review field
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'rating': rating,
      'review': review, // API expects 'review' field
    };
  }
}