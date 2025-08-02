import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/api_services.dart';
import 'category_landing_page.dart';
import '../widgets/custom_search_delegate.dart';
import 'discounted_products_page.dart';
import 'product_detail_page.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../models/banner_model.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Category>> _categoriesFuture;
  late Future<List<Product>> _discountedProductsFuture;
  late Future<List<BannerModel>> _bannersFuture;
  final ApiService _apiService = ApiService();
  int _currentBannerIndex = 0;
  @override
  void initState() {
    super.initState();
    _categoriesFuture = _apiService.getCategories();
    _discountedProductsFuture = _apiService.getDiscountedProducts();
    _bannersFuture = _apiService.getBanners();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        color: const Color(0xFFF0F0F0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            _buildTopBanner(context),
            const SizedBox(height: 24),
            _buildDiscountedSection(context),
            const SizedBox(height: 24),
            _buildDynamicCategoriesGrid(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBanner(BuildContext context) {
    return FutureBuilder<List<BannerModel>>(
      future: _bannersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 250, // یک ارتفاع ثابت در زمان لودینگ
            margin: const EdgeInsets.symmetric(horizontal: 16.0),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(12.0),
            ),
          );
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink(); // در صورت خطا یا نبود بنر، چیزی نمایش نده
        }

        final banners = snapshot.data!;

        // استفاده از LayoutBuilder برای تشخیص ابعاد صفحه
        return LayoutBuilder(
          builder: (context, constraints) {
            // تشخیص صفحه عریض (مثل لپ‌تاپ)
            final bool isLargeScreen = constraints.maxWidth > 800;

            // تنظیمات ریسپانسیو برای اسلایدر
            final double viewportFraction = isLargeScreen ? 0.4 : 0.85;
            final double sliderHeight =
                isLargeScreen ? 300 : MediaQuery.of(context).size.width * 0.5;

            return Column(
              children: [
                CarouselSlider.builder(
                  itemCount: banners.length,
                  itemBuilder: (context, index, realIndex) {
                    final banner = banners[index];
                    return GestureDetector(
                      onTap: () async {
                        if (banner.linkUrl != null &&
                            banner.linkUrl!.isNotEmpty) {
                          final uri = Uri.parse(banner.linkUrl!);
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 5.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12.0),
                          child: Image.network(
                            banner.imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                      ),
                    );
                  },
                  options: CarouselOptions(
                    height: sliderHeight,
                    autoPlay: true,
                    enlargeCenterPage: true,
                    viewportFraction: viewportFraction,
                    onPageChanged: (index, reason) {
                      setState(() {
                        _currentBannerIndex = index;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 8),
                // نشانگرهای اسلایدر (نقاط)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:
                      banners.asMap().entries.map((entry) {
                        return Container(
                          width: 8.0,
                          height: 8.0,
                          margin: const EdgeInsets.symmetric(
                            vertical: 10.0,
                            horizontal: 4.0,
                          ),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                _currentBannerIndex == entry.key
                                    ? Theme.of(context).primaryColorDark
                                    : Colors.grey.shade400,
                          ),
                        );
                      }).toList(),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- بخش تخفیف‌های شگفت‌انگیز بازنویسی شده بر اساس نمونه ---
  Widget _buildDiscountedSection(BuildContext context) {
    // ارتفاع ثابت برای کل بخش افقی
    const double sectionHeight = 250.0;

    return FutureBuilder<List<Product>>(
      future: _discountedProductsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: sectionHeight,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }
        final products = snapshot.data!;
        final itemsToShow = products.take(20).toList();

        return Container(
          height: sectionHeight,
          // پس‌زمینه سفید برای کل نوار افقی
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // عنوان بالای نوار
              Padding(
                padding: const EdgeInsets.only(
                  right: 16.0,
                  top: 12.0,
                  bottom: 12.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text(
                      'پیشنهاد شگفت‌انگیز',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
              // لیست افقی محصولات
              Expanded(
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  reverse: true, // برای شروع از راست
                  itemCount:
                      itemsToShow.length + 1, // +1 برای کارت "مشاهده همه"
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemBuilder: (context, index) {
                    if (index == itemsToShow.length) {
                      return _buildIncredibleOfferViewAll();
                    }
                    return _buildIncredibleOfferItem(
                      context,
                      itemsToShow[index],
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  // --- ویجت جدید برای هر آیتم محصول مطابق با نمونه ---
  Widget _buildIncredibleOfferItem(BuildContext context, Product product) {
    return SizedBox(
      width: 150, // عرض ثابت برای هر کارت
      child: GestureDetector(
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailPage(productId: product.id),
              ),
            ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Column(
            children: [
              // بخش تصویر
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 1.0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white, // پس زمینه سفید برای کارت
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.grey.shade200,
                        ), // یک حاشیه ملایم
                      ),
                      child:
                          product.primaryImageUrl != null
                              ? Image.network(
                                product.primaryImageUrl!,
                                fit: BoxFit.contain,
                              )
                              : const Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                              ),
                    ),
                  ),
                  // نشان درصد تخفیف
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
              const SizedBox(height: 8),
              // بخش قیمت‌ها
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // *** تغییر اصلی برای رفع Overflow اینجاست ***
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Text(
                          '',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        const SizedBox(width: 4),
                        // Flexible از سرریز شدن قیمت جلوگیری می‌کند
                        Flexible(
                          child: Text(
                            product.formattedFinalPrice,
                            overflow:
                                TextOverflow
                                    .ellipsis, // در صورت نیاز، سه نقطه نمایش بده
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 250, 14, 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (product.isOnSale)
                      // حذف Padding اضافی و استفاده از هم‌راستایی Column
                      Text(
                        product.formattedPrice,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ویجت کارت "مشاهده همه"
  Widget _buildIncredibleOfferViewAll() {
    return SizedBox(
      width: 150,
      child: GestureDetector(
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DiscountedProductsPage()),
            ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- MODIFIED ---
              CircleAvatar(
                radius: 30,
                backgroundColor:
                    Colors.transparent, // Background set to transparent
                backgroundImage: AssetImage(
                  'assets/icons/back.png',
                ), // Use your asset path here
              ),
              const SizedBox(height: 8),
              const Text(
                "مشاهده همه",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- این دو ویجت پایین بدون تغییر باقی می‌مانند ---
  Widget _buildDynamicCategoriesGrid(BuildContext context) {
    // ... کد این بخش بدون تغییر است ...
    return FutureBuilder<List<Category>>(
      future: _categoriesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text('خطا در دریافت دسته‌بندی‌ها: ${snapshot.error}'),
          );
        }
        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          final allCategories = snapshot.data!;
          final categoriesToShow = allCategories.take(6).toList();
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: categoriesToShow.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 148,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, index) {
                  return _buildCategoryItem(
                    category: categoriesToShow[index],
                    onTap:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => CategoryLandingPage(
                                  category: categoriesToShow[index],
                                ),
                          ),
                        ),
                  );
                },
              ),
            ),
          );
        }
        return const Center(child: Text('هیچ دسته‌بندی یافت نشد.'));
      },
    );
  }

  Widget _buildCategoryItem({
    required Category category,
    required VoidCallback onTap,
  }) {
    // ... کد این بخش بدون تغییر است ...
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (category.imageUrl != null && category.imageUrl!.isNotEmpty)
              Image.network(
                category.imageUrl!,
                width: 45,
                height: 45,
                fit: BoxFit.contain,
                errorBuilder:
                    (context, error, stackTrace) => const Icon(
                      Icons.error_outline,
                      size: 40,
                      color: Colors.grey,
                    ),
              )
            else
              const Icon(Icons.category_outlined, size: 40, color: Colors.grey),
            const SizedBox(height: 8),
            Text(
              category.name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
