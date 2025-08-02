import 'package:flutter/material.dart';
import 'package:shop_app/pages/products_page.dart';
import '../models/category_model.dart';
// لطفاً مطمئن شوید این مسیر به فایل جستجوی شما صحیح است
import '../widgets/custom_search_delegate.dart';

class SubCategoryPage extends StatelessWidget {
  final List<Category> subCategories;
  final String pageTitle;

  const SubCategoryPage({
    super.key,
    required this.subCategories,
    required this.pageTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // --- اصلاح ۱: دکمه بازگشت سفارشی به جای صحیح خود منتقل شد ---
        leading: IconButton(
          icon: Image.asset('assets/icons/back.png', width: 24, height: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(pageTitle),
        centerTitle: true,
        elevation: 1,
        actions: [
          IconButton(
            icon: Image.asset('assets/icons/search.png', width: 20, height: 20),
            onPressed: () {
              showSearch(context: context, delegate: CustomSearchDelegate());
            },
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: ListView.separated(
        itemCount: subCategories.length,
        itemBuilder: (context, index) {
          final category = subCategories[index];
          return ListTile(
            title: Text(
              category.name,
              style: const TextStyle(fontWeight: FontWeight.w500),
              textAlign: TextAlign.right,
            ),
            // --- اصلاح ۲: آیکون فلش برای ناوبری به جای صحیح خود برگشت ---
            leading:
                category.children.isNotEmpty
                    ? Image.asset(
                      'assets/icons/back.png',
                      width: 24,
                      height: 24,
                      color: Colors.grey, // اختیاری: اگه بخوای رنگش تغییر کنه
                    )
                    : null, // اگر فرزندی نداشت، چیزی نمایش نده
            onTap: () {
              if (category.children.isNotEmpty) {
                // منطق رفتن به زیرمجموعه بدون تغییر
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => SubCategoryPage(
                          subCategories: category.children,
                          pageTitle: category.name,
                        ),
                  ),
                );
              } else {
                // --- تغییر اصلی اینجاست ---
                // به جای SnackBar، به صفحه محصولات بروید
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => ProductsPage(
                          categoryId: category.id,
                          categoryName: category.name,
                        ),
                  ),
                );
              }
            },
          );
        },
        separatorBuilder: (context, index) {
          return const Divider(height: 1, indent: 16, endIndent: 16);
        },
      ),
    );
  }
}
