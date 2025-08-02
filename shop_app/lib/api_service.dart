// lib/services/api_service.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';
import '../models/order_model.dart';

// یک کلاس ساده برای نگهداری اطلاعات کاربر در کل برنامه
class AuthManager {
  static final AuthManager _instance = AuthManager._internal();
  factory AuthManager() => _instance;
  AuthManager._internal();

  String? accessToken;
  String? userId;

  void login(String token) {
    accessToken = token;
    Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
    userId = decodedToken['user_id'].toString();
    print("AuthManager: User logged in. User ID: $userId");
  }

  void logout() {
    accessToken = null;
    userId = null;
    print("AuthManager: User logged out.");
  }
}

class ApiService {
  final String _baseUrl = "http://127.0.0.1:8000";
  final AuthManager _authManager = AuthManager();

  Future<Map<String, String>> _getAuthHeaders() async {
    if (_authManager.accessToken == null) {
      throw Exception('Token not found. User is not logged in.');
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${_authManager.accessToken}',
    };
  }

  // متدهای getUserProfile, deposit, withdraw مثل قبل باقی می‌مانند
  // چون هدرها را از AuthManager می‌خوانند
  Future<Map<String, dynamic>> getUserProfile() async {
    if (_authManager.userId == null) throw Exception('User ID not found');
    final headers = await _getAuthHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl/api/users/${_authManager.userId}/'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception(
        'Failed to load user profile. Status: ${response.statusCode}',
      );
    }
  }

  Future<void> depositToWallet(int walletId, String amount) async {
    final headers = await _getAuthHeaders();
    final body = json.encode({'amount': amount});
    final response = await http.post(
      Uri.parse('$_baseUrl/api/wallets/$walletId/deposit/'),
      headers: headers,
      body: body,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to deposit');
    }
  }

  Future<void> withdrawFromWallet(int walletId, String amount) async {
    final headers = await _getAuthHeaders();
    final body = json.encode({'amount': amount});
    final response = await http.post(
      Uri.parse('$_baseUrl/api/wallets/$walletId/withdraw/'),
      headers: headers,
      body: body,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to withdraw');
    }
  }

  Future<OrderModel> createOrderFromCart() async {
    debugPrint("--- [API] Creating order from cart ---");
    final headers = await _getAuthHeaders();
    final url = Uri.parse('$_baseUrl/api/orders/create-from-cart/');

    try {
      final response = await http.post(url, headers: headers);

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

  Future<void> logout() async {
    _authManager.logout();
    // در اینجا نیازی به پاک کردن از حافظه امن نیست
  }
}
