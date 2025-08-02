// lib/models/product_detail_model.dart

import 'package:shop_app/models/category_model.dart';

// Other classes (ProductImageDetail, AttributeDetail, etc.) remain unchanged...

class ProductImageDetail {
  final int id;
  final String imageUrl;
  final bool isPrimary;

  ProductImageDetail({
    required this.id,
    required this.imageUrl,
    required this.isPrimary,
  });

  factory ProductImageDetail.fromJson(Map<String, dynamic> json) {
    return ProductImageDetail(
      id: json['id'],
      imageUrl: json['image'],
      isPrimary: json['is_primary'],
    );
  }
}

class AttributeTypeDetail {
  final int id;
  final String name;

  AttributeTypeDetail({required this.id, required this.name});

  factory AttributeTypeDetail.fromJson(Map<String, dynamic> json) {
    return AttributeTypeDetail(id: json['id'], name: json['name']);
  }
}

class AttributeDetail {
  final int id;
  final AttributeTypeDetail attributeType;
  final String attributeValue;

  AttributeDetail({
    required this.id,
    required this.attributeType,
    required this.attributeValue,
  });

  factory AttributeDetail.fromJson(Map<String, dynamic> json) {
    return AttributeDetail(
      id: json['id'],
      attributeType: AttributeTypeDetail.fromJson(json['attribute_type']),
      attributeValue: json['attribute_value'],
    );
  }
}

class TagDetail {
  final int id;
  final String name;

  TagDetail({required this.id, required this.name});

  factory TagDetail.fromJson(Map<String, dynamic> json) {
    return TagDetail(id: json['id'], name: json['name']);
  }
}

// --- Main changes are in the ProductDetail class below ---
class ProductDetail {
  final int id;
  final String name;
  final String description;
  final String price; // Original price
  final int stock;
  final Category category;
  final List<ProductImageDetail> images;
  final List<AttributeDetail> attributes;
  final List<TagDetail> tags;

  // --- New fields for discount ---
  final String finalPrice;
  final String? discountPercentage;
  final bool isOnSale;

  ProductDetail({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
    required this.images,
    required this.attributes,
    required this.tags,
    // --- Add new fields to constructor ---
    required this.finalPrice,
    this.discountPercentage,
    required this.isOnSale,
  });

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    return ProductDetail(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'],
      stock: json['stock'],
      category: Category.fromJson(json['category']),
      images:
          (json['images'] as List)
              .map((i) => ProductImageDetail.fromJson(i))
              .toList(),
      attributes:
          (json['attributes'] as List)
              .map((a) => AttributeDetail.fromJson(a))
              .toList(),
      tags: (json['tags'] as List).map((t) => TagDetail.fromJson(t)).toList(),

      // --- Map new JSON keys to the model fields ---
      finalPrice:
          json['final_price'] ??
          json['price'], // Use original price as fallback
      discountPercentage: json['discount_percentage'],
      isOnSale: json['is_on_sale'] ?? false,
    );
  }
}
