// lib/models/cart_model.dart

import 'package:shop_app/widgets/custom_search_delegate.dart';
// مدل AttributeDetail را از صفحه جزئیات محصول وارد می‌کنیم
import 'product_detail_model.dart';

class CartItemModel {
  final int id;
  final Product product;
  final int quantity;
  final List<AttributeDetail> attributes; // <-- فیلد جدید

  CartItemModel({
    required this.id,
    required this.product,
    required this.quantity,
    required this.attributes, // <-- اضافه شد به کانستراکتور
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    var attrList = json['attributes'] as List? ?? [];
    List<AttributeDetail> parsedAttrs =
        attrList.map((i) => AttributeDetail.fromJson(i)).toList();

    return CartItemModel(
      id: json['id'],
      product: Product.fromJson(json['product']),
      quantity: json['quantity'],
      attributes: parsedAttrs, // <-- اضافه شد
    );
  }
}

// کلاس CartModel بدون تغییر باقی می‌ماند
class CartModel {
  final int id;
  final int userId;
  final List<CartItemModel> items;

  CartModel({required this.id, required this.userId, required this.items});

  factory CartModel.fromJson(Map<String, dynamic> json) {
    var itemsList = json['items'] as List;
    List<CartItemModel> parsedItems =
        itemsList.map((i) => CartItemModel.fromJson(i)).toList();

    return CartModel(id: json['id'], userId: json['user'], items: parsedItems);
  }
}
