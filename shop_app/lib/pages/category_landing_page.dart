import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/api_services.dart';
import '../widgets/custom_search_delegate.dart';

class CategoryLandingPage extends StatefulWidget {
  final Category category;

  const CategoryLandingPage({super.key, required this.category});

  @override
  State<CategoryLandingPage> createState() => _CategoryLandingPageState();
}

class _CategoryLandingPageState extends State<CategoryLandingPage> {
  late Future<List<Product>> _productsFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _productsFuture = _apiService.getProductsForCategoryAndDescendants(
      widget.category.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            leading: IconButton(
              icon: Image.asset('assets/icons/back.png', width: 24, height: 24),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(widget.category.name),
            centerTitle: true,
            pinned: true,
            floating: true,
            snap: true,
            actions: [
              IconButton(
                icon: Image.asset(
                  'assets/icons/search.png',
                  width: 20,
                  height: 20,
                ),
                onPressed:
                    () => showSearch(
                      context: context,
                      delegate: CustomSearchDelegate(),
                    ),
              ),
            ],
          ),

          if (widget.category.children.isNotEmpty)
            _buildSubCategorySection(context, widget.category.children),

          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: Text(
                'همه محصولات این دسته',
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          _buildProductsSection(),
        ],
      ),
    );
  }

  Widget _buildSubCategorySection(
    BuildContext context,
    List<Category> subCategories,
  ) {
    return SliverToBoxAdapter(
      child: Container(
        height: 120,
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: subCategories.length,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemBuilder: (context, index) {
              final subCategory = subCategories[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) =>
                              CategoryLandingPage(category: subCategory),
                    ),
                  ).then((_) {
                    setState(() {
                      _productsFuture = _apiService
                          .getProductsForCategoryAndDescendants(
                            widget.category.id,
                          );
                    });
                  });
                },
                child: Container(
                  width: 90,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.grey.shade200,
                        backgroundImage:
                            (subCategory.imageUrl != null &&
                                    subCategory.imageUrl!.isNotEmpty)
                                ? NetworkImage(subCategory.imageUrl!)
                                : null,
                        child:
                            (subCategory.imageUrl == null ||
                                    subCategory.imageUrl!.isEmpty)
                                ? const Icon(Icons.category, color: Colors.grey)
                                : null,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subCategory.name,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildProductsSection() {
    return FutureBuilder<List<Product>>(
      future: _productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return SliverFillRemaining(
            child: Center(child: Text('خطا: ${snapshot.error}')),
          );
        }
        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          final products = snapshot.data!;
          // --- تغییر اصلی: استفاده از GridView.builder برای کنترل جهت ---
          return SliverToBoxAdapter(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: GridView.builder(
                shrinkWrap: true, // برای جلوگیری از خطای ارتفاع بی‌نهایت
                physics:
                    const NeverScrollableScrollPhysics(), // اسکرول توسط والد کنترل می‌شود
                padding: const EdgeInsets.all(12.0),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 200.0,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: products.length,
                itemBuilder:
                    (context, index) =>
                        ProductGridItem(product: products[index]),
              ),
            ),
          );
        }
        return const SliverFillRemaining(
          child: Center(child: Text('محصولی برای نمایش یافت نشد.')),
        );
      },
    );
  }
}
