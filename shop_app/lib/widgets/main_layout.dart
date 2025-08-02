import 'package:flutter/material.dart';
import '/pages/homepage.dart';
import '/pages/categoriespage.dart';
import '/pages/profile.dart';
import '/pages/cartpage.dart';
import '/widgets/custom_search_delegate.dart'; // مسیر فایل خودتان را وارد کنید

double responsiveIconSize(BuildContext context, double scale) {
  return MediaQuery.of(context).size.width * scale;
}

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  // صفحه شروع برنامه روی "خانه" تنظیم شده که اکنون اندیس ۳ را دارد
  int _selectedIndex = 3;

  // لیست ویجت‌ها با ترتیب معکوس
  static const List<Widget> _pages = <Widget>[
    ProfilePage(),
    CartPage(),
    CategoriesPage(),
    HomePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // اصلاح منطق نمایش AppBar بر اساس اندیس‌های جدید
    // AppBar برای پروفایل (0) و دسته‌بندی (1) نمایش داده نمی‌شود
    final noAppBarIndices = [0, 1];

    return Scaffold(
      appBar:
          noAppBarIndices.contains(_selectedIndex)
              ? null
              : AppBar(
                backgroundColor: Colors.white, // پس‌زمینه سفید مطابق عکس
                elevation: 1.0, // سایه ملایم
                toolbarHeight: 80, // ارتفاع دلخواه شما
                title: GestureDetector(
                  // با کلیک روی این ویجت، صفحه جستجو باز می‌شود
                  onTap: () {
                    // فراخوانی SearchDelegate که قبلا ساختیم
                    showSearch(
                      context: context,
                      delegate: CustomSearchDelegate(),
                    );
                  },
                  child: Container(
                    height: 50, // ارتفاع نوار جستجو
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEEEE), // رنگ خاکستری داخل نوار
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'جستجو...',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                        Image.asset(
                          'assets/icons/search.png',
                          width: 24,
                          height: 24,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      body: IndexedStack(index: _selectedIndex, children: _pages),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Image.asset(
              _selectedIndex == 0
                  ? 'assets/icons/person_selected.png'
                  : 'assets/icons/person.png',
              width: 28,
              height: 28,
            ),
            label: 'پروفایل',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              _selectedIndex == 1
                  ? 'assets/icons/cart_selected.png'
                  : 'assets/icons/cart.png',
              width: 24,
              height: 24,
            ),
            label: 'سبد',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              _selectedIndex == 2
                  ? 'assets/icons/categorize_selected.png'
                  : 'assets/icons/categorize.png',
              width: 24,
              height: 24,
            ),
            label: 'دسته‌بندی',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              _selectedIndex == 3
                  ? 'assets/icons/home_selected.png'
                  : 'assets/icons/home.png',
              width: 24,
              height: 24,
            ),
            label: 'خانه',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color.fromARGB(255, 42, 58, 115),
        unselectedItemColor: Colors.black54,
        onTap: _onItemTapped,
      ),
    );
  }
}
