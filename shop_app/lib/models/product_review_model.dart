// lib/models/product_review_model.dart

import 'package:shop_app/models/user_model.dart';
import 'package:shop_app/widgets/custom_search_delegate.dart'; // برای دسترسی به مدل Product

class ProductReviewModel {
  final int id;
  final User user;
  final int rating;
  final String comment;
  final DateTime createdAt;
  // --- فیلد جدید برای نگهداری اطلاعات محصول ---
  final Product product;

  ProductReviewModel({
    required this.id,
    required this.user,
    required this.rating,
    required this.comment,
    required this.createdAt,
    required this.product, // <-- به کانستراکتور اضافه شد
  });

  factory ProductReviewModel.fromJson(Map<String, dynamic> json) {
    return ProductReviewModel(
      id: json['id'],
      user: User.fromJson(json['user']),
      rating: json['rating'],
      comment: json['comment'],
      createdAt: DateTime.parse(json['created_at']),
      // --- تغییر اصلی: آبجکت product از JSON خوانده می‌شود ---
      product: Product.fromJson(json['product']),
    );
  }
}
