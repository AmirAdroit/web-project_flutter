import 'package:flutter/foundation.dart';

class User {
  final int id;
  final String username;
  final String firstName;
  final String lastName;
  final String? email;
  final String? phoneNumber;
  final Profile? profile; // آدرس و عکس پروفایل در این آبجکت قرار دارد
  final Wallet? wallet;
  final OrdersSummary? ordersSummary;

  User({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    this.email,
    this.phoneNumber,
    this.profile,
    this.wallet,
    this.ordersSummary,
  });

  // متد copyWith برای ایجاد یک کپی از آبجکت با مقادیر جدید
  // این متد برای به‌روزرسانی state بسیار مفید است
  User copyWith({
    int? id,
    String? username,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    Profile? profile,
    Wallet? wallet,
    OrdersSummary? ordersSummary,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profile: profile ?? this.profile,
      wallet: wallet ?? this.wallet,
      ordersSummary: ordersSummary ?? this.ordersSummary,
    );
  }

  // متد factory برای ساخت یک آبجکت User از داده‌های JSON
  factory User.fromJson(Map<String, dynamic> json) {
    debugPrint("--- Starting User.fromJson with JSON: $json");
    return User(
      id: json['id'],
      username: json['username'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'],
      phoneNumber: json['phone_number'],
      // اگر آبجکت profile در JSON وجود داشت، آن را هم می‌سازیم
      profile:
          json['profile'] != null ? Profile.fromJson(json['profile']) : null,
      // اگر آبجکت wallet در JSON وجود داشت، آن را هم می‌سازیم
      wallet: json['wallet'] != null ? Wallet.fromJson(json['wallet']) : null,
      // اگر آبجکت orders_summary وجود داشت، آن را می‌سازیم
      ordersSummary:
          json['orders_summary'] != null
              ? OrdersSummary.fromJson(json['orders_summary'])
              : null,
    );
  }
}

class Profile {
  final String? address;
  final String? imageUrl;

  Profile({this.address, this.imageUrl});

  // متد copyWith برای کلاس Profile، جهت آپدیت کردن ساده‌تر آدرس
  Profile copyWith({String? address, String? imageUrl}) {
    return Profile(
      address: address ?? this.address,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  factory Profile.fromJson(Map<String, dynamic> json) {
    String? finalImageUrl;
    if (json['image'] != null) {
      // بهتر است آدرس پایه سرور در یک مکان مرکزی تعریف شود، اما اینجا هم کار می‌کند
      const baseUrl = "http://127.0.0.1:8000";
      finalImageUrl = baseUrl + json['image'];
    }
    return Profile(address: json['address'], imageUrl: finalImageUrl);
  }
}

class Wallet {
  final int id;
  final String balance;
  Wallet({required this.id, required this.balance});

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(id: json['id'], balance: json['balance']);
  }
}

class OrdersSummary {
  final int deliveredCount;
  final int processingCount;
  final int cancelledCount; // <-- فیلد جدید برای سفارشات لغو شده

  OrdersSummary({
    required this.deliveredCount,
    required this.processingCount,
    required this.cancelledCount, // <-- اضافه به کانستراکتور
  });

  factory OrdersSummary.fromJson(Map<String, dynamic> json) {
    return OrdersSummary(
      deliveredCount: json['delivered_count'] ?? 0,
      processingCount: json['processing_count'] ?? 0,
      cancelledCount: json['cancelled_count'] ?? 0, // <-- خواندن فیلد جدید
    );
  }
}
