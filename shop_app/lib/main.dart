// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/user_provider.dart';
import 'pages/login.dart';
import 'providers/cart_provider.dart';

void main() {
  runApp(
    MultiProvider(
      // <-- از MultiProvider برای مدیریت چند Provider استفاده کنید
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // The MaterialApp is now a child of the Provider
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(primarySwatch: Colors.grey, fontFamily: 'iransans'),
      debugShowCheckedModeBanner: false,
      home: LoginPage(), // Your app starts at the LoginPage
    );
  }
}
