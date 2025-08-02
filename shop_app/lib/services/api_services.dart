// در فایل lib/services/api_service.dart

import 'dart:convert';
import 'package:flutter/foundation.dart' hide Category;
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shop_app/models/product_detail_model.dart';
import '../models/user_model.dart'; // مسیر مدل خود را چک کنید
import '../models/category_model.dart';
import '../widgets/custom_search_delegate.dart';
import '../models/banner_model.dart';
import '../models/cart_model.dart';
import '../models/order_model.dart';
import '../models/wallet_transaction_model.dart';
import '../models/product_review_model.dart';

class ApiService {
  final String _baseUrl = "http://127.0.0.1:8000"; // آدرس پایه سرور شما
  final _storage = const FlutterSecureStorage();

  /// توکن دسترسی را از حافظه امن دستگاه می‌خواند
  Future<String?> _getAccessToken() async {
    return await _storage.read(key: 'access_token');
  }

  /// هدرهای استاندارد برای درخواست‌های نیازمند احراز هویت را ایجاد می‌کند
  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await _getAccessToken();
    if (token == null) {
      throw Exception('Token not found. User is not logged in.');
    }
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    };
  }

  Future<ProductDetail> getProductDetails(int productId) async {
    debugPrint("--- [API] Fetching details for product ID: $productId ---");
    final url = Uri.parse('$_baseUrl/api/products/$productId/');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return ProductDetail.fromJson(data);
      } else {
        throw Exception(
          'Failed to load product details. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint("!!! [API] EXCEPTION during getProductDetails: $e");
      throw Exception('An error occurred while fetching product details: $e');
    }
  }

  /// اطلاعات کامل پروفایل کاربر فعلی را از سرور دریافت می‌کند
  Future<User> getUserProfile() async {
    debugPrint("--- [API] Starting getUserProfile method ---");
    final headers = await _getAuthHeaders();
    final url = Uri.parse('$_baseUrl/api/users/me/');
    debugPrint("--- [API] Sending GET request to: $url ---");

    try {
      final response = await http.get(url, headers: headers);
      debugPrint(
        "--- [API] Received response. Status: ${response.statusCode} ---",
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return User.fromJson(data);
      } else {
        throw Exception(
          'Failed to load user data. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint("!!! [API] EXCEPTION during getUserProfile: $e");
      throw Exception('An error occurred during the request: $e');
    }
  }

  Future<Profile> updateUserAddress(String address) async {
    debugPrint("--- [API] Starting updateUserAddress (Final Version) ---");
    final headers = await _getAuthHeaders();
    final url = Uri.parse('$_baseUrl/api/users/profile/'); // آدرس API جدید

    final body = json.encode({'address': address});

    debugPrint("--- [API] Sending PUT request to: $url with body: $body ---");

    try {
      final response = await http.put(url, headers: headers, body: body);

      debugPrint(
        "--- [API] Address update response status: ${response.statusCode} ---",
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        // پاسخ سرور را با استفاده از مدل Profile خودتان پارس می‌کنیم
        return Profile.fromJson(data);
      } else {
        debugPrint(
          "!!! [API] Failed to update address. Body: ${response.body} ---",
        );
        throw Exception(
          'Failed to update address. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint("!!! [API] EXCEPTION during address update: $e");
      throw Exception('An error occurred while updating address: $e');
    }
  }

  /// مبلغی را به کیف پول کاربر واریز می‌کند
  Future<Wallet> depositToWallet(int walletId, double amount) async {
    final headers = await _getAuthHeaders();
    final url = Uri.parse('$_baseUrl/api/wallets/$walletId/deposit/');
    final body = json.encode({'amount': amount.toString()});

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode == 200) {
      return Wallet.fromJson(json.decode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception(
        'Failed to deposit. Server responded with ${response.statusCode}',
      );
    }
  }

  /// مبلغی را از کیف پول کاربر برداشت می‌کند
  Future<Wallet> withdrawFromWallet(int walletId, double amount) async {
    final headers = await _getAuthHeaders();
    final url = Uri.parse('$_baseUrl/api/wallets/$walletId/withdraw/');
    final body = json.encode({'amount': amount.toString()});

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode == 200) {
      return Wallet.fromJson(json.decode(utf8.decode(response.bodyBytes)));
    } else {
      final errorData = json.decode(utf8.decode(response.bodyBytes));
      throw Exception(errorData['error'] ?? 'Failed to withdraw.');
    }
  }

  Future<List<Product>> getDiscountedProducts() async {
    debugPrint("--- [API] Fetching discounted products ---");
    final url = Uri.parse('$_baseUrl/api/products/discounted/');

    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((item) => Product.fromJson(item)).toList();
      } else {
        throw Exception(
          'Failed to load discounted products. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint("!!! [API] EXCEPTION during getDiscountedProducts: $e");
      throw Exception(
        'An error occurred while fetching discounted products: $e',
      );
    }
  }

  Future<List<Category>> getCategories() async {
    debugPrint("--- [API] Starting getCategories method ---");
    final url = Uri.parse('$_baseUrl/api/categories/');
    debugPrint("--- [API] Sending GET request to: $url ---");

    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
      );

      debugPrint(
        "--- [API] Received categories response. Status: ${response.statusCode} ---",
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((json) => Category.fromJson(json)).toList();
      } else {
        throw Exception(
          'Failed to load categories. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint("!!! [API] EXCEPTION during getCategories: $e");
      throw Exception('An error occurred while fetching categories: $e');
    }
  }

  Future<CartModel> getCart() async {
    debugPrint("--- [API] Fetching user cart ---");
    final headers = await _getAuthHeaders();
    final url = Uri.parse(
      '$_baseUrl/api/cart/',
    ); // GET request to this endpoint

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return CartModel.fromJson(data);
      } else {
        throw Exception('Failed to load cart. Status: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint("!!! [API] EXCEPTION during getCart: $e");
      throw Exception('An error occurred while fetching cart: $e');
    }
  }

  /// محصولی را به سبد خرید اضافه می‌کند
  Future<CartModel> addToCart(
    int productId,
    int quantity,
    List<int> attributeIds,
  ) async {
    debugPrint(
      "--- [API] Adding product $productId to cart with attributes $attributeIds ---",
    );
    final headers = await _getAuthHeaders();
    final url = Uri.parse('$_baseUrl/api/cart/add/');
    final body = json.encode({
      'product_id': productId,
      'quantity': quantity,
      'attribute_ids': attributeIds, // <-- ارسال لیست آیدی‌ها
    });
    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return CartModel.fromJson(data);
      } else {
        throw Exception(
          'Failed to add to cart. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint("!!! [API] EXCEPTION during addToCart: $e");
      throw Exception('An error occurred while adding to cart: $e');
    }
  }

  /// محصولی را از سبد خرید کم یا حذف می‌کند
  Future<CartModel> removeFromCart(
    int productId,
    int quantity,
    List<int> attributeIds,
  ) async {
    debugPrint(
      "--- [API] Removing product $productId from cart with attributes $attributeIds ---",
    );
    final headers = await _getAuthHeaders();
    final url = Uri.parse('$_baseUrl/api/cart/remove/');
    final body = json.encode({
      'product_id': productId,
      'quantity': quantity,
      'attribute_ids': attributeIds,
    });

    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return CartModel.fromJson(data);
      } else {
        final errorData = json.decode(utf8.decode(response.bodyBytes));
        throw Exception(errorData['error'] ?? 'Failed to remove from cart.');
      }
    } catch (e) {
      debugPrint("!!! [API] EXCEPTION during removeFromCart: $e");
      throw Exception('An error occurred while removing from cart: $e');
    }
  }

  /// توکن کاربر را پاک کرده و او را از سیستم خارج می‌کند
  Future<void> logout() async {
    await _storage.delete(key: 'access_token');
    // اگر توکن دیگری مثل refresh_token دارید، آن را هم اینجا پاک کنید
    // await _storage.delete(key: 'refresh_token');
    debugPrint("--- [API] Token deleted. User logged out. ---");
  }

  Future<User> updateUserDetails({
    required String firstName,
    required String lastName,
    required String phoneNumber,
  }) async {
    debugPrint("--- [API] Starting updateUserDetails ---");
    final headers = await _getAuthHeaders();

    // از همان اندپوینت /api/users/me/ استفاده می‌کنیم ولی با متد PUT
    final url = Uri.parse('$_baseUrl/api/users/me/');

    final body = json.encode({
      'first_name': firstName,
      'last_name': lastName,
      'phone_number': phoneNumber,
    });

    debugPrint("--- [API] Sending PUT request to: $url with body: $body ---");

    try {
      final response = await http.put(url, headers: headers, body: body);

      debugPrint(
        "--- [API] User details update response status: ${response.statusCode} ---",
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        // سرور کل آبجکت کاربر آپدیت شده را برمی‌گرداند
        return User.fromJson(data);
      } else {
        debugPrint(
          "!!! [API] Failed to update user details. Body: ${response.body} ---",
        );
        // اینجا می‌توانید خطاهای اعتبارسنجی سرور را بهتر مدیریت کنید
        throw Exception(
          'Failed to update user details. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint("!!! [API] EXCEPTION during user details update: $e");
      throw Exception('An error occurred while updating user details: $e');
    }
  }

  Future<List<ProductReviewModel>> getReviews(int productId) async {
    final url = Uri.parse(
      '$_baseUrl/api/reviews/',
    ).replace(queryParameters: {'product': productId.toString()});
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((item) => ProductReviewModel.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load reviews');
      }
    } catch (e) {
      throw Exception('Error fetching reviews: $e');
    }
  }

  Future<ProductReviewModel> submitReview({
    required int productId,
    required int rating,
    required String comment,
  }) async {
    final headers = await _getAuthHeaders();
    final url = Uri.parse('$_baseUrl/api/reviews/');
    final body = json.encode({
      'product': productId,
      'rating': rating,
      'comment': comment,
    });

    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 201) {
        // 201 Created
        final data = json.decode(utf8.decode(response.bodyBytes));
        return ProductReviewModel.fromJson(data);
      } else {
        // خواندن خطای مشخص از سرور
        final errorData = json.decode(utf8.decode(response.bodyBytes));

        // خطای unique_together معمولا یک دیکشنری برمی‌گرداند
        if (response.statusCode == 400 &&
            errorData['non_field_errors'] != null) {
          throw Exception(errorData['non_field_errors'][0]);
        }
        throw Exception('شما قبلاً برای این محصول نظر ثبت کرده‌اید.');
      }
    } catch (e) {
      throw Exception('خطا در ثبت نظر. لطفاً دوباره تلاش کنید.');
    }
  }

  Future<ProductReviewModel> updateReview({
    required int reviewId,
    required int rating,
    required String comment,
  }) async {
    final headers = await _getAuthHeaders();
    // The URL now includes the specific review ID for updating
    final url = Uri.parse('$_baseUrl/api/reviews/$reviewId/');
    final body = json.encode({'rating': rating, 'comment': comment});

    try {
      // Use PUT or PATCH for updates
      final response = await http.put(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        // 200 OK for updates
        final data = json.decode(utf8.decode(response.bodyBytes));
        return ProductReviewModel.fromJson(data);
      } else {
        throw Exception(
          'Failed to update review. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error updating review: $e');
    }
  }

  /// A review is deleted by the user.
  Future<void> deleteReview(int reviewId) async {
    final headers = await _getAuthHeaders();
    // The URL now includes the specific review ID for deletion
    final url = Uri.parse('$_baseUrl/api/reviews/$reviewId/');

    try {
      final response = await http.delete(url, headers: headers);

      // A successful deletion usually returns a 204 No Content status
      if (response.statusCode != 204) {
        throw Exception(
          'Failed to delete review. Status: ${response.statusCode}',
        );
      }
      // No content to return on success
    } catch (e) {
      throw Exception('Error deleting review: $e');
    }
  }

  Future<List<BannerModel>> getBanners() async {
    debugPrint("--- [API] Fetching banners ---");
    final url = Uri.parse('$_baseUrl/api/banners/');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((item) => BannerModel.fromJson(item)).toList();
      } else {
        throw Exception(
          'Failed to load banners. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint("!!! [API] EXCEPTION during getBanners: $e");
      throw Exception('An error occurred while fetching banners: $e');
    }
  }

  Future<List<Product>> getProducts({
    String? searchQuery,
    List<int>? categoryIds, // <-- از int به List<int> تغییر کرد
    double? minPrice,
    double? maxPrice,
    String? ordering,
  }) async {
    final Map<String, String> queryParameters = {};

    if (searchQuery != null && searchQuery.isNotEmpty) {
      queryParameters['name'] = searchQuery;
    }
    if (categoryIds != null && categoryIds.isNotEmpty) {
      // لیست ID ها را به یک رشته با کاما تبدیل می‌کند
      queryParameters['category'] = categoryIds
          .map((id) => id.toString())
          .join(',');
    }
    if (minPrice != null) {
      queryParameters['price__gte'] = minPrice.toString();
    }
    if (maxPrice != null) {
      queryParameters['price__lte'] = maxPrice.toString();
    }
    if (ordering != null && ordering.isNotEmpty) {
      queryParameters['ordering'] = ordering;
    }
    final url = Uri.parse(
      '$_baseUrl/api/products/',
    ).replace(queryParameters: queryParameters);

    debugPrint("--- [API] Fetching products with URL: $url ---");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((item) => Product.fromJson(item)).toList();
      } else {
        throw Exception(
          'Failed to load products. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('An error occurred while fetching products: $e');
    }
  }

  Future<List<Product>> getProductsByCategory(int categoryId) async {
    debugPrint("--- [API] Fetching products for category ID: $categoryId ---");
    final url = Uri.parse(
      '$_baseUrl/api/products/',
    ).replace(queryParameters: {'category': categoryId.toString()});

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((item) => Product.fromJson(item)).toList();
      } else {
        throw Exception(
          'Failed to load products. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint("!!! [API] EXCEPTION during getProductsByCategory: $e");
      throw Exception('An error occurred while fetching products: $e');
    }
  }

  /// لیست تمام محصولات مربوط به یک دسته‌بندی و زیرمجموعه‌های آن را دریافت می‌کند
  Future<List<Product>> getProductsForCategoryAndDescendants(
    int categoryId,
  ) async {
    debugPrint(
      "--- [API] Fetching all products for category tree ID: $categoryId ---",
    );
    // این متد به یک اندپوینت جدید در بک‌اند نیاز دارد
    final url = Uri.parse('$_baseUrl/api/categories/$categoryId/products/');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((item) => Product.fromJson(item)).toList();
      } else {
        throw Exception(
          'Failed to load products. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint(
        "!!! [API] EXCEPTION during getProductsForCategoryAndDescendants: $e",
      );
      throw Exception('An error occurred while fetching products: $e');
    }
  }

  Future<List<WalletTransactionModel>> getWalletTransactions() async {
    debugPrint("--- [API] Fetching wallet transactions ---");
    final headers = await _getAuthHeaders();
    // این آدرس بر اساس روتر پیش‌فرض جنگو برای WalletTransactionViewSet است
    final url = Uri.parse('$_baseUrl/api/wallet-transactions/');

    try {
      final response = await http.get(url, headers: headers);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data
            .map((item) => WalletTransactionModel.fromJson(item))
            .toList();
      } else {
        throw Exception(
          'Failed to load transactions. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('An error occurred while fetching transactions: $e');
    }
  }

  Future<List<OrderModel>> getOrders({List<String>? statuses}) async {
    debugPrint("--- [API] Fetching orders with statuses: $statuses ---");
    final headers = await _getAuthHeaders();

    var uri = Uri.parse('$_baseUrl/api/orders/');

    if (statuses != null && statuses.isNotEmpty) {
      // این کد صحیح است و یک رشته با مقادیر جدا شده با کاما می‌سازد
      uri = uri.replace(queryParameters: {'status': statuses.join(',')});
    }

    debugPrint(
      "--- [API] Calling URL: $uri ---",
    ); // یک لاگ جدید برای دیدن URL نهایی

    try {
      final response = await http.get(uri, headers: headers);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((item) => OrderModel.fromJson(item)).toList();
      } else {
        // لاگ کردن بدنه خطا برای دیباگ بهتر
        debugPrint(
          "!!! [API] Failed to load orders. Status: ${response.statusCode}, Body: ${response.body}",
        );
        throw Exception('Failed to load orders.');
      }
    } catch (e) {
      throw Exception('An error occurred while fetching orders: $e');
    }
  }

  Future<Map<String, dynamic>> applyCoupon(String code) async {
    final headers = await _getAuthHeaders();
    final url = Uri.parse('$_baseUrl/api/cart/apply-coupon/');
    final body = json.encode({'code': code});

    final response = await http.post(url, headers: headers, body: body);
    final responseData = json.decode(utf8.decode(response.bodyBytes));

    if (response.statusCode == 200) {
      return responseData;
    } else {
      throw Exception(responseData['error'] ?? 'Failed to apply coupon.');
    }
  }

  Future<OrderModel> createOrderFromCart({String? couponCode}) async {
    debugPrint("--- [API] Creating order from cart ---");
    final headers = await _getAuthHeaders();
    final url = Uri.parse('$_baseUrl/api/orders/create-from-cart/');
    final body = json.encode({
      if (couponCode != null && couponCode.isNotEmpty)
        'coupon_code': couponCode,
    });

    try {
      // --- اطمینان حاصل کنید که اینجا حتما از http.post استفاده شده است ---
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 201) {
        // 201 Created
        final data = json.decode(utf8.decode(response.bodyBytes));
        return OrderModel.fromJson(data);
      } else {
        final errorData = json.decode(utf8.decode(response.bodyBytes));
        throw Exception(errorData['error'] ?? 'Failed to create order.');
      }
    } catch (e) {
      debugPrint("!!! [API] EXCEPTION during createOrderFromCart: $e");
      throw Exception('An error occurred while creating order: $e');
    }
  }
}
