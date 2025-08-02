// lib/providers/user_provider.dart
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_services.dart';

class UserProvider with ChangeNotifier {
  User? _user;
  User? get user => _user;

  final ApiService _apiService = ApiService();

  Future<void> fetchUser() async {
    try {
      _user = await _apiService.getUserProfile();
      notifyListeners();
    } catch (e) {
      print(e);
    }
  }
}
