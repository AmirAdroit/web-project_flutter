import 'package:flutter/material.dart';
import 'dart:async';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:shop_app/models/category_model.dart';
import 'package:shop_app/pages/product_detail_page.dart';
import 'package:shop_app/services/api_services.dart';

// ==========================================================
// بخش ۱: مدل داده برای محصول (Product)
// ==========================================================
class Product {
  final int id;
  final String name;
  final String price;
  final String finalPrice;
  final bool isOnSale;
  final String? discountPercentage;
  final String? primaryImageUrl;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.finalPrice,
    required this.isOnSale,
    this.discountPercentage,
    this.primaryImageUrl,
  });

  String get formattedPrice {
    try {
      final number = double.parse(price);
      return '${NumberFormat('#,###').format(number)} تومان';
    } catch (e) {
      return '$price تومان';
    }
  }

  String get formattedFinalPrice {
    try {
      final number = double.parse(finalPrice);
      return '${NumberFormat('#,###').format(number)} تومان';
    } catch (e) {
      return '$finalPrice تومان';
    }
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    String? imageUrl;
    if (json['primary_image'] != null &&
        json['primary_image']['image'] != null) {
      String relativePath = json['primary_image']['image'];
      if (!relativePath.startsWith('http')) {
        imageUrl = 'http://127.0.0.1:8000$relativePath';
      } else {
        imageUrl = relativePath;
      }
    }
    return Product(
      id: json['id'],
      name: json['name'] ?? 'نام نامشخص',
      price: json['price'] ?? '0.00',
      finalPrice: json['final_price'] ?? json['price'] ?? '0.00',
      isOnSale: json['is_on_sale'] ?? false,
      discountPercentage: json['discount_percentage'],
      primaryImageUrl: imageUrl,
    );
  }
}

// ==========================================================
// بخش ۲: ویجت آیتم محصول
// ==========================================================
class ProductGridItem extends StatelessWidget {
  final Product product;
  const ProductGridItem({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailPage(productId: product.id),
          ),
        );
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.1,
                  child: Container(
                    color: Colors.grey.shade100,
                    padding: const EdgeInsets.all(8.0),
                    child:
                        product.primaryImageUrl != null
                            ? Image.network(
                              product.primaryImageUrl!,
                              fit: BoxFit.contain,
                              errorBuilder:
                                  (_, __, ___) =>
                                  // --- آیکون جایگزین شد ---
                                  Image.asset(
                                    'assets/icons/nothingfound.png',
                                    color: Colors.grey,
                                  ),
                            )
                            :
                            // --- آیکون جایگزین شد ---
                            Image.asset(
                              'assets/icons/placeholder.png',
                              color: Colors.grey,
                            ),
                  ),
                ),
                if (product.isOnSale && product.discountPercentage != null)
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${product.discountPercentage}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                      ),
                    ),
                    Column(
                      children: [
                        if (product.isOnSale)
                          Text(
                            product.formattedPrice,
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 12,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        Text(
                          product.formattedFinalPrice,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color:
                                product.isOnSale
                                    ? Colors.red.shade700
                                    : Colors.black87,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================================
// بخش ۳: کلاس اصلی SearchDelegate
// ==========================================================
class CustomSearchDelegate extends SearchDelegate<String> {
  final ApiService _apiService = ApiService();
  Timer? _debounce;

  String _ordering = '-created_at';
  List<int> _selectedCategoryIds = [];
  final TextEditingController _minPriceController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();

  void _resetFilters() {
    _ordering = '-created_at';
    _selectedCategoryIds.clear();
    _minPriceController.clear();
    _maxPriceController.clear();
  }

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 1.0,
        iconTheme: IconThemeData(color: Colors.grey[800]),
        titleTextStyle: TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontFamily: 'iransans',
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(fontFamily: 'iransans'),
        border: InputBorder.none,
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          // --- آیکون جایگزین شد ---
          icon: Image.asset(
            'assets/icons/reset.png',
            width: 22,
            color: Colors.grey[700],
          ),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
        ),
      IconButton(
        tooltip: 'فیلتر و مرتب‌سازی',
        // --- آیکون جایگزین شد ---
        icon: Image.asset(
          'assets/icons/filter.png',
          width: 24,
          color: Colors.grey[800],
        ),
        onPressed: () async {
          await _showFilterSheet(context);
          showResults(context);
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      // --- آیکون جایگزین شد ---
      icon: Image.asset(
        'assets/icons/back.png',
        width: 24,
        color: Colors.grey[800],
      ),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: _apiService.getProducts(
        searchQuery: query,
        ordering: _ordering,
        categoryIds: _selectedCategoryIds,
        minPrice: double.tryParse(_minPriceController.text),
        maxPrice: double.tryParse(_maxPriceController.text),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('خطا: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('محصولی با این مشخصات یافت نشد.'));
        }
        final results = snapshot.data!;
        return GridView.builder(
          padding: const EdgeInsets.all(12.0),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200.0,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.7,
          ),
          itemCount: results.length,
          itemBuilder: (context, index) {
            return ProductGridItem(product: results[index]);
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) {
        if (_debounce?.isActive ?? false) _debounce!.cancel();
        _debounce = Timer(const Duration(milliseconds: 500), () {
          if (query.isNotEmpty) {
            setState(() {});
          }
        });

        if (query.isEmpty) {
          return const Center(child: Text('جستجو در میان هزاران کالا'));
        }

        return FutureBuilder<List<Product>>(
          future: _apiService.getProducts(searchQuery: query),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('پیشنهادی یافت نشد.'));
            }
            final suggestions = snapshot.data!;
            return ListView.builder(
              itemCount: suggestions.length,
              itemBuilder: (context, index) {
                final product = suggestions[index];
                return ListTile(
                  leading:
                      product.primaryImageUrl != null
                          ? CircleAvatar(
                            backgroundImage: NetworkImage(
                              product.primaryImageUrl!,
                            ),
                          )
                          // --- آیکون جایگزین شد ---
                          : CircleAvatar(
                            child: Image.asset(
                              'assets/icons/placeholder.png',
                              width: 24,
                            ),
                          ),
                  title: Text(product.name),
                  subtitle: Text(product.formattedFinalPrice),
                  onTap: () {
                    query = product.name;
                    showResults(context);
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _showFilterSheet(BuildContext context) {
    // State for expansion tiles, defined here to be accessible by the builder
    bool _isSortExpanded = true;
    bool _isCategorySectionExpanded = false;
    bool _isPriceExpanded = false;
    Map<int, bool> _categoryExpansionState = {};
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (
            BuildContext bottomSheetContext,
            StateSetter sheetSetState,
          ) {
            // ویجت کمکی برای ساخت آیکون سفارشی
            Widget buildExpansionIcon(bool isExpanded) {
              return RotatedBox(
                quarterTurns: isExpanded ? 2 : 0,
                child: Image.asset(
                  'assets/icons/chevron_down.png', // آیکون سفارشی شما
                  width: 20,
                  color: Colors.grey[600],
                ),
              );
            }

            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom,
                  top: 20,
                  left: 20,
                  right: 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Sort Section
                      ExpansionTile(
                        title: const Text(
                          'مرتب‌سازی',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        initiallyExpanded: _isSortExpanded,
                        trailing: buildExpansionIcon(_isSortExpanded),
                        onExpansionChanged:
                            (expanded) =>
                                sheetSetState(() => _isSortExpanded = expanded),
                        children: [
                          RadioListTile<String>(
                            title: const Text('جدیدترین'),
                            value: '-created_at',
                            groupValue: _ordering,
                            onChanged:
                                (v) => sheetSetState(() => _ordering = v!),
                          ),
                          RadioListTile<String>(
                            title: const Text('قیمت: از کم به زیاد'),
                            value: 'price',
                            groupValue: _ordering,
                            onChanged:
                                (v) => sheetSetState(() => _ordering = v!),
                          ),
                          RadioListTile<String>(
                            title: const Text('قیمت: از زیاد به کم'),
                            value: '-price',
                            groupValue: _ordering,
                            onChanged:
                                (v) => sheetSetState(() => _ordering = v!),
                          ),
                        ],
                      ),

                      ExpansionTile(
                        title: const Text(
                          'دسته‌بندی',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        initiallyExpanded: _isCategorySectionExpanded,
                        trailing: buildExpansionIcon(
                          _isCategorySectionExpanded,
                        ),
                        onExpansionChanged:
                            (expanded) => sheetSetState(
                              () => _isCategorySectionExpanded = expanded,
                            ),
                        children: [
                          FutureBuilder<List<Category>>(
                            future: _apiService.getCategories(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData)
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              final mainCategories =
                                  snapshot.data!
                                      .where((c) => c.parentId == null)
                                      .toList();
                              return Column(
                                children:
                                    mainCategories.map((category) {
                                      // --- تغییر اصلی اینجاست ---
                                      // هر دسته‌بندی اصلی هم یک ExpansionTile با آیکون سفارشی است
                                      bool isCurrentlyExpanded =
                                          _categoryExpansionState[category
                                              .id] ??
                                          false;
                                      return ExpansionTile(
                                        title: Text(category.name),
                                        trailing: buildExpansionIcon(
                                          isCurrentlyExpanded,
                                        ),
                                        onExpansionChanged: (expanded) {
                                          sheetSetState(
                                            () =>
                                                _categoryExpansionState[category
                                                        .id] =
                                                    expanded,
                                          );
                                        },
                                        children: [
                                          CheckboxListTile(
                                            title: Text(
                                              "همه موارد ${category.name}",
                                            ),
                                            value: _selectedCategoryIds
                                                .contains(category.id),
                                            onChanged: (bool? selected) {
                                              sheetSetState(() {
                                                if (selected == true)
                                                  _selectedCategoryIds.add(
                                                    category.id,
                                                  );
                                                else
                                                  _selectedCategoryIds.remove(
                                                    category.id,
                                                  );
                                              });
                                            },
                                          ),
                                          ...category.children.map((child) {
                                            return CheckboxListTile(
                                              title: Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 16.0,
                                                ),
                                                child: Text(child.name),
                                              ),
                                              value: _selectedCategoryIds
                                                  .contains(child.id),
                                              onChanged: (bool? selected) {
                                                sheetSetState(() {
                                                  if (selected == true)
                                                    _selectedCategoryIds.add(
                                                      child.id,
                                                    );
                                                  else
                                                    _selectedCategoryIds.remove(
                                                      child.id,
                                                    );
                                                });
                                              },
                                            );
                                          }).toList(),
                                        ],
                                      );
                                    }).toList(),
                              );
                            },
                          ),
                        ],
                      ),
                      // Price Filter Section
                      ExpansionTile(
                        title: const Text(
                          'محدوده قیمت',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        initiallyExpanded: _isPriceExpanded,
                        trailing: buildExpansionIcon(_isPriceExpanded),
                        onExpansionChanged:
                            (expanded) => sheetSetState(
                              () => _isPriceExpanded = expanded,
                            ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 8.0,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _minPriceController,
                                    decoration: const InputDecoration(
                                      labelText: 'حد اقل قیمت',
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: TextField(
                                    controller: _maxPriceController,
                                    decoration: const InputDecoration(
                                      labelText: 'حد اکثر قیمت',
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('اعمال فیلتر'),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 50),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 1,
                            child: TextButton(
                              onPressed: () {
                                sheetSetState(() => _resetFilters());
                              },
                              child: const Text('حذف فیلترها'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
