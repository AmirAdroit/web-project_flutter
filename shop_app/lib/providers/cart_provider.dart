// lib/providers/cart_provider.dart

import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../services/api_services.dart';

class CartProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  CartModel? _cart;
  bool _isLoading = false;
  String? _error;

  CartModel? get cart => _cart;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // متد برای دریافت اطلاعات سبد خرید
  Future<void> fetchCart() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _cart = await _apiService.getCart();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // متد برای افزودن آیتم به سبد
  Future<void> addToCart(
    int productId,
    int quantity,
    List<int> attributeIds,
  ) async {
    try {
      _cart = await _apiService.addToCart(productId, quantity, attributeIds);
      notifyListeners(); // به همه ویجت‌ها اطلاع بده که آپدیت شوند
    } catch (e) {
      // خطا را برای نمایش احتمالی در UI پرتاب کن
      throw Exception('Failed to add item: $e');
    }
  }

  // متد برای حذف آیتم از سبد
  Future<void> removeFromCart(
    int productId,
    int quantity,
    List<int> attributeIds,
  ) async {
    try {
      _cart = await _apiService.removeFromCart(
        productId,
        quantity,
        attributeIds,
      );
      notifyListeners(); // به همه ویجت‌ها اطلاع بده که آپدیت شوند
    } catch (e) {
      throw Exception('Failed to remove item: $e');
    }
  }

  Future<void> createOrderFromCart() async {
    try {
      // Call the existing ApiService method
      await _apiService.createOrderFromCart();

      // After creating the order, the cart is empty on the backend.
      // We must re-fetch the cart to update the UI everywhere.
      await fetchCart();
    } catch (e) {
      // Pass the error up so the UI can display it
      rethrow;
    }
  }
}
