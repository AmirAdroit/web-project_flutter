// lib/pages/discounted_products_page.dart

import 'package:flutter/material.dart';
import '../services/api_services.dart';
import '../widgets/custom_search_delegate.dart';

class DiscountedProductsPage extends StatefulWidget {
  const DiscountedProductsPage({super.key});

  @override
  State<DiscountedProductsPage> createState() => _DiscountedProductsPageState();
}

class _DiscountedProductsPageState extends State<DiscountedProductsPage> {
  final ApiService _apiService = ApiService();
  late final Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = _apiService.getDiscountedProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Image.asset('assets/icons/back.png', width: 24, height: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('محصولات تخفیف‌دار'),
        centerTitle: true,
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('خطا: ${snapshot.error}'));
          }
          if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            final products = snapshot.data!;
            return GridView.builder(
              padding: const EdgeInsets.all(12.0),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200.0,
                childAspectRatio: 0.7, // نسبت مناسب برای ویجت جدید ما
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                // از ویجت ProductGridItem که قبلا اصلاح کردیم استفاده می‌کنیم
                return ProductGridItem(product: products[index]);
              },
            );
          }
          return const Center(
            child: Text(
              'در حال حاضر محصول تخفیف‌داری وجود ندارد.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        },
      ),
    );
  }
}
