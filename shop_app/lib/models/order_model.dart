// lib/models/order_model.dart

import 'package:shop_app/models/product_detail_model.dart';
import 'package:shop_app/widgets/custom_search_delegate.dart';

// --- کلاس جدید برای هر آیتم در سفارش ---
class OrderItemModel {
  final int id;
  final Product product;
  final int quantity;
  final String priceAtPurchase;
  final List<AttributeDetail> attributes;

  OrderItemModel({
    required this.id,
    required this.product,
    required this.quantity,
    required this.priceAtPurchase,
    required this.attributes,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    var attrList = json['attributes'] as List? ?? [];
    List<AttributeDetail> parsedAttrs =
        attrList.map((i) => AttributeDetail.fromJson(i)).toList();

    return OrderItemModel(
      id: json['id'],
      product: Product.fromJson(json['product']),
      quantity: json['quantity'],
      priceAtPurchase: json['price_at_purchase'],
      attributes: parsedAttrs,
    );
  }
}

// --- کلاس اصلی سفارش که اکنون لیست آیتم‌ها را شامل می‌شود ---
class OrderModel {
  final int id;
  final String totalAmount;
  final String status;
  final DateTime createdAt;
  final List<OrderItemModel> items; // <-- فیلد جدید

  OrderModel({
    required this.id,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    required this.items, // <-- اضافه شد به کانستراکتور
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    // پارس کردن لیست آیتم‌ها از JSON
    var itemsList = json['items'] as List? ?? [];
    List<OrderItemModel> parsedItems =
        itemsList.map((i) => OrderItemModel.fromJson(i)).toList();

    return OrderModel(
      id: json['id'],
      totalAmount: json['total_amount'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      items: parsedItems, // <-- اضافه شد
    );
  }
}
