import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shop_app/pages/login.dart'; // مسیر صفحه لاگین را چک کنید
import 'package:shop_app/services/api_services.dart';
import '../models/user_model.dart'; // مسیر مدل را چک کنید
import 'package:intl/intl.dart' hide TextDirection;
import 'orders_list_page.dart';
import 'wallet_history_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ApiService _apiService = ApiService();
  final _storage = const FlutterSecureStorage();

  User? _user;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final user = await _apiService.getUserProfile();
      if (mounted) {
        setState(() {
          _user = user;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleEditUserDetails() async {
    if (_user == null) return;

    final firstNameController = TextEditingController(text: _user!.firstName);
    final lastNameController = TextEditingController(text: _user!.lastName);
    final phoneController = TextEditingController(text: _user!.phoneNumber);

    final formKey = GlobalKey<FormState>();

    final bool? success = await showDialog<bool>(
      context: context,
      builder:
          (context) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: const Text(
                'ویرایش اطلاعات',
                style: TextStyle(fontFamily: 'iransans'),
                textAlign: TextAlign.right,
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: firstNameController,
                        textAlign: TextAlign.right,
                        decoration: const InputDecoration(labelText: 'نام'),
                        validator:
                            (value) =>
                                value!.isEmpty
                                    ? 'نام نمی‌تواند خالی باشد'
                                    : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: lastNameController,
                        textAlign: TextAlign.right,
                        decoration: const InputDecoration(
                          labelText: 'نام خانوادگی',
                        ),
                        validator:
                            (value) =>
                                value!.isEmpty
                                    ? 'نام خانوادگی نمی‌تواند خالی باشد'
                                    : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: phoneController,
                        textAlign: TextAlign.right,
                        decoration: const InputDecoration(
                          labelText: 'شماره تلفن',
                        ),
                        keyboardType: TextInputType.phone,
                        validator:
                            (value) =>
                                (value!.length != 10 || !value.startsWith('9'))
                                    ? 'شماره تلفن معتبر نیست (مثال: 9123456789)'
                                    : null,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('انصراف'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      Navigator.of(context).pop(true);
                    }
                  },
                  child: const Text('ذخیره'),
                ),
              ],
            ),
          ),
    );

    if (success == true) {
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text(
            '...در حال به‌روزرسانی اطلاعات',
            textAlign: TextAlign.right,
          ),
        ),
      );

      try {
        final updatedUser = await _apiService.updateUserDetails(
          firstName: firstNameController.text,
          lastName: lastNameController.text,
          phoneNumber: phoneController.text,
        );
        if (mounted) {
          setState(() => _user = updatedUser);
          scaffoldMessenger.showSnackBar(
            const SnackBar(
              content: Text(
                'اطلاعات با موفقیت به‌روز شد.',
                textAlign: TextAlign.right,
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: Text('خطا: $e', textAlign: TextAlign.right),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: const Text(
                'خروج از حساب',
                style: TextStyle(fontFamily: 'iransans'),
                textAlign: TextAlign.right,
              ),
              content: const Text(
                'آیا برای خروج از حساب کاربری خود مطمئن هستید؟',
                style: TextStyle(fontFamily: 'iransans'),
                textAlign: TextAlign.right,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('انصراف'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text('خروج'),
                ),
              ],
            ),
          ),
    );

    if (confirmed == true) {
      await _storage.delete(key: 'access_token');
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => LoginPage()),
        (Route<dynamic> route) => false,
      );
    }
  }

  Future<void> _handleTransaction({required bool isDeposit}) async {
    final amountController = TextEditingController();
    final amount = await showDialog<double>(
      context: context,
      builder:
          (context) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Text(
                isDeposit ? 'افزایش موجودی' : 'برداشت از کیف پول',
                style: const TextStyle(fontFamily: 'iransans'),
                textAlign: TextAlign.right,
              ),
              content: TextField(
                controller: amountController,
                textAlign: TextAlign.right,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'مبلغ به تومان',
                  hintText: 'مثلا: 50000',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('انصراف'),
                ),
                FilledButton(
                  onPressed: () {
                    final amount = double.tryParse(amountController.text);
                    if (amount != null && amount > 0) {
                      Navigator.of(context).pop(amount);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'لطفا یک مبلغ معتبر وارد کنید.',
                            textAlign: TextAlign.right,
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('تایید'),
                ),
              ],
            ),
          ),
    );

    if (amount == null || _user?.wallet == null) return;

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.showSnackBar(
      const SnackBar(
        content: Text('...در حال انجام تراکنش', textAlign: TextAlign.right),
      ),
    );

    try {
      final updatedWallet =
          isDeposit
              ? await _apiService.depositToWallet(_user!.wallet!.id, amount)
              : await _apiService.withdrawFromWallet(_user!.wallet!.id, amount);

      if (mounted) {
        setState(() {
          _user = _user!.copyWith(wallet: updatedWallet);
        });

        scaffoldMessenger.showSnackBar(
          const SnackBar(
            content: Text(
              '.تراکنش با موفقیت انجام شد',
              textAlign: TextAlign.right,
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text('خطا: $e', textAlign: TextAlign.right),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleEditAddress() async {
    if (_user == null) return;

    final addressController = TextEditingController(
      text: _user!.profile?.address ?? '',
    );

    final newAddress = await showDialog<String>(
      context: context,
      builder:
          (context) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: const Text(
                'ویرایش آدرس',
                style: TextStyle(fontFamily: 'iransans'),
                textAlign: TextAlign.right,
              ),
              content: TextField(
                controller: addressController,
                maxLines: 4,
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                  labelText: 'آدرس جدید',
                  hintText: 'آدرس کامل خود را وارد کنید...',
                  border: OutlineInputBorder(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('انصراف'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop(addressController.text);
                  },
                  child: const Text('ذخیره'),
                ),
              ],
            ),
          ),
    );

    if (newAddress == null || newAddress.trim().isEmpty) return;
    if (newAddress.trim() == (_user!.profile?.address ?? '')) return;

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.showSnackBar(
      const SnackBar(
        content: Text('...در حال به‌روزرسانی آدرس', textAlign: TextAlign.right),
      ),
    );

    try {
      final Profile updatedProfile = await _apiService.updateUserAddress(
        newAddress.trim(),
      );

      if (mounted) {
        setState(() {
          _user = _user!.copyWith(profile: updatedProfile);
        });

        scaffoldMessenger.showSnackBar(
          const SnackBar(
            content: Text(
              'آدرس شما با موفقیت به‌روز شد.',
              textAlign: TextAlign.right,
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text(
              'خطا در به‌روزرسانی آدرس: $e',
              textAlign: TextAlign.right,
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showInfoDialog(
    BuildContext context, {
    required String title,
    required String content,
  }) {
    showDialog(
      context: context,
      builder:
          (context) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Text(
                title,
                style: const TextStyle(fontFamily: 'iransans'),
                textAlign: TextAlign.right,
              ),
              content: SingleChildScrollView(
                child: Text(
                  content,
                  textAlign: TextAlign.justify,
                  style: const TextStyle(fontFamily: 'iransans', height: 1.8),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('بستن'),
                ),
              ],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Directionality از اینجا حذف شد تا چیدمان کلی به هم نریزد
    return Scaffold(
      backgroundColor: const Color(0xFFEFEFEF),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    // ویجت Directionality اینجا اضافه شد تا فقط محتوای این بخش راست‌چین شود
    return Directionality(
      textDirection: TextDirection.rtl,
      child:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'خطا در بارگذاری اطلاعات: $_error',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _fetchUserProfile,
                      child: const Text('تلاش مجدد'),
                    ),
                  ],
                ),
              )
              : _user != null
              ? RefreshIndicator(
                onRefresh: _fetchUserProfile,
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 24.0,
                    ),
                    child: Column(
                      children: [
                        _buildUserInfoHeader(_user!),
                        const SizedBox(height: 24),
                        if (_user!.profile?.address != null &&
                            _user!.profile!.address!.isNotEmpty) ...[
                          _buildAddressCard(_user!.profile!.address!),
                          const SizedBox(height: 20),
                        ],
                        if (_user!.wallet != null) ...[
                          _buildWalletCard(context, _user!.wallet!),
                          const SizedBox(height: 20),
                        ],
                        if (_user!.ordersSummary != null) ...[
                          _buildOrderStatusCards(_user!.ordersSummary!),
                          const SizedBox(height: 20),
                        ],
                        _buildSettingsList(context),
                      ],
                    ),
                  ),
                ),
              )
              : const Center(child: Text('اطلاعاتی برای نمایش وجود ندارد.')),
    );
  }

  Widget _buildUserInfoHeader(User user) {
    final fullName = '${user.firstName} ${user.lastName}'.trim();
    return Row(
      // mainAxisAlignment.end حذف شد تا از چپ به راست چیده شود
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: Colors.grey[300],
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Image.asset(
              'assets/icons/person.png',
              width: 80,
              height: 80,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start, // به start تغییر کرد
          children: [
            Text(
              fullName.isEmpty ? user.username : fullName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'iransans',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user.phoneNumber ?? 'شماره ثبت نشده',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAddressCard(String address) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // به start تغییر کرد
        children: [
          Row(
            // mainAxisAlignment.end حذف شد
            children: [
              Image.asset(
                'assets/icons/adress.png', // <-- آدرس فایلی که در پروژه قرار دادید
                width:
                    24, // می‌توانید عرض آیکون را برای هماهنگی با بقیه UI تنظیم کنید
                height: 24, // می‌توانید ارتفاع آیکون را تنظیم کنید
                color:
                    Colors
                        .grey[700], // اگر آیکون شما قابلیت رنگ‌پذیری دارد (مثلا سفید یا تک‌رنگ است)
              ),
              const SizedBox(width: 8),
              const Text(
                'آدرس ثبت شده',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'iransans',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            address,
            textAlign: TextAlign.right, // این باقی می‌ماند تا متن راست‌چین باشد
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'iransans',
              color: Colors.grey[800],
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletCard(BuildContext context, Wallet wallet) {
    final balanceValue = double.tryParse(wallet.balance) ?? 0.0;
    // برای نمایش ساده عدد بدون پکیج intl
    final formattedBalance = NumberFormat('#,###', 'fa').format(balanceValue);

    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'موجودی کیف پول',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontFamily: 'iransans',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$formattedBalance تومان',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _handleTransaction(isDeposit: true), // واریز
                  icon: Image.asset(
                    'assets/icons/plus.png',
                    width: 20,
                    height: 20,
                  ),
                  label: const Text('واریز'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed:
                      () => _handleTransaction(isDeposit: false), // برداشت
                  icon: Image.asset(
                    'assets/icons/arrow.png',
                    width: 20,
                    height: 20,
                  ),
                  label: const Text('برداشت'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[200],
                    foregroundColor: Colors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderStatusCards(OrdersSummary summary) {
    return Row(
      children: [
        Expanded(
          child: _buildStatusCard(
            iconAssetPath: 'assets/icons/processing.png',
            label: 'جاری',
            // این شمارش از بک‌اند می‌آید و دقیق است
            count: summary.processingCount,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => const OrdersListPage(
                        title: 'سفارش‌های جاری',
                        statuses: ['PROCESSING', 'SHIPPED'],
                      ),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatusCard(
            iconAssetPath: 'assets/icons/delivered.png',
            label: 'تمام شده',
            // --- تغییر ۱: جمع کردن تعداد سفارشات تحویل شده و لغو شده ---
            count: summary.deliveredCount + summary.cancelledCount,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => const OrdersListPage(
                        title: 'سفارش‌های تمام شده',
                        // --- تغییر ۲: ارسال هر دو وضعیت به صفحه لیست ---
                        statuses: ['DELIVERED', 'CANCELLED'],
                      ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard({
    required String iconAssetPath,
    required String label,
    required int count,
    required VoidCallback onTap, // <-- این پارامتر اضافه شد
    double iconSize = 70.0,
  }) {
    // ویجت را داخل GestureDetector قرار دهید تا قابل کلیک باشد
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Image.asset(iconAssetPath, width: iconSize, height: iconSize),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 15, fontFamily: 'iransans'),
            ),
            const SizedBox(height: 4),
            Text(
              '$count',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsList(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSettingsTile(
            // به جای icon: Icons.location_on_outlined
            iconAssetPath: 'assets/icons/adress.png', // <-- آدرس آیکون شما
            title: 'ویرایش آدرس',
            onTap: _handleEditAddress,
          ),
          _buildSettingsTile(
            iconAssetPath: 'assets/icons/person2.png',
            title: 'ویرایش اطلاعات',
            onTap: _handleEditUserDetails,
          ),
          _buildSettingsTile(
            iconAssetPath: 'assets/icons/history.png', // <-- آیکون جدید
            title: 'سوابق کیف پول',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WalletHistoryPage()),
              );
            },
          ),
          _buildSettingsTile(
            iconAssetPath: 'assets/icons/about.png',
            title: 'درباره ما',
            onTap:
                () => _showInfoDialog(
                  context,
                  title: 'درباره ما',
                  content:
                      'این اپ برای پروژه درس مهندسی اینترنت در سال 1404 توسط محمد غلامی محمد فرزانه محمدحسین ایرانمنش و امیر مسعود آشوری طراحی شده است.',
                ),
          ),
          _buildSettingsTile(
            iconAssetPath: 'assets/icons/support.png',
            title: 'پشتیبانی',
            onTap:
                () =>
                    _showInfoDialog(context, title: 'پشتیبانی', content: '...'),
          ),
          _buildSettingsTile(
            iconAssetPath: 'assets/icons/exit.png', // <-- مثال برای خروج
            title: 'خروج از حساب',
            isLogout: true,
            onTap: () => _handleLogout(),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    String? iconAssetPath, // پارامتر جدید برای آدرس تصویر
    IconData? icon, // این پارامتر اختیاری می‌شود
    required String title,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    // این دستور چک می‌کند که حتما یکی از دو پارامتر آیکون داده شده باشد
    assert(
      icon != null || iconAssetPath != null,
      'Either icon or iconAssetPath must be provided.',
    );

    // ویجت آیکون را بر اساس ورودی می‌سازیم
    Widget iconWidget;
    if (iconAssetPath != null) {
      // اگر آدرس تصویر داده شده بود، یک ویجت Image.asset می‌سازیم
      iconWidget = Image.asset(
        iconAssetPath,
        width: 24,
        height: 24,
        color: isLogout ? Colors.red : Colors.grey[700],
      );
    } else {
      // در غیر این صورت، مثل قبل یک ویجت Icon می‌سازیم
      iconWidget = Icon(icon!, color: isLogout ? Colors.red : Colors.grey[700]);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius:
            isLogout
                ? const BorderRadius.vertical(bottom: Radius.circular(16))
                : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          child: Row(
            children: [
              iconWidget, // از ویجت آیکونی که ساختیم استفاده می‌کنیم
              const SizedBox(width: 16),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'iransans',
                  fontSize: 16,
                  color: isLogout ? Colors.red : Colors.black,
                  fontWeight: isLogout ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
