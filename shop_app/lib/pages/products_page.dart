import 'package:flutter/material.dart';
import '../services/api_services.dart'; // سرویس API

// --- تغییر اصلی اینجاست ---
// تمام مدل‌ها و ویجت‌های مورد نیاز از این یک فایل وارد می‌شوند
import '../widgets/custom_search_delegate.dart';

class ProductsPage extends StatefulWidget {
  final int categoryId;
  final String categoryName;

  const ProductsPage({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  late Future<List<Product>> _productsFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    // فراخوانی API برای دریافت محصولات این دسته‌بندی
    _productsFuture = _apiService.getProductsByCategory(widget.categoryId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Image.asset('assets/icons/back.png', width: 24, height: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(widget.categoryName),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Image.asset('assets/icons/search.png', width: 20, height: 20),
            onPressed:
                () => showSearch(
                  context: context,
                  delegate: CustomSearchDelegate(),
                ),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('خطا در دریافت محصولات: ${snapshot.error}'),
            );
          }
          if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            final products = snapshot.data!;
            return GridView.builder(
              padding: const EdgeInsets.all(12.0),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200.0, // حداکثر عرض هر آیتم
                childAspectRatio: 0.75, // نسبت عرض به ارتفاع
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                // استفاده از ویجت آماده ProductGridItem
                return ProductGridItem(product: products[index]);
              },
            );
          }
          // اگر محصولی وجود نداشت
          return const Center(
            child: Text(
              'محصولی در این دسته‌بندی یافت نشد.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        },
      ),
    );
  }
}
