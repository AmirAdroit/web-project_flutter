import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'login.dart'; // صفحه ورود

class SignUpPage extends StatefulWidget {
  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  final _formKey = GlobalKey<FormState>(); // برای اعتبارسنجی کلی فرم

  Future<void> registerUser() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      // اگر اعتبارسنجی فرم موفقیت آمیز نبود، کاری انجام نده
      return;
    }

    final url = Uri.parse('http://127.0.0.1:8000/api/register/');
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        'username': _usernameController.text,
        'password': _passwordController.text,
        'first_name': _nameController.text,
        'last_name': _lastNameController.text,
        'phone_number': _phoneController.text,
        'email': _emailController.text,
      }),
    );

    if (mounted) {
      // بررسی اینکه ویجت هنوز در درخت ویجت‌ها وجود دارد
      if (response.statusCode == 201) {
        print('Registration successful');
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('ثبت نام با موفقیت انجام شد!')));
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginPage()),
        );
      } else {
        print('Failed to register: ${response.body}');
        String errorMessage = 'خطا در ثبت نام.';
        try {
          final responseData = json.decode(response.body);
          // سعی در خواندن پیام‌های خطای معمول Django REST framework
          if (responseData is Map) {
            if (responseData.containsKey('username')) {
              errorMessage = 'نام کاربری: ${responseData['username'][0]}';
            } else if (responseData.containsKey('email')) {
              errorMessage = 'ایمیل: ${responseData['email'][0]}';
            } else if (responseData.containsKey('phone_number')) {
              errorMessage = 'شماره همراه: ${responseData['phone_number'][0]}';
            } else if (responseData.containsKey('detail')) {
              errorMessage = responseData['detail'];
            } else {
              // اگر ساختار خطا متفاوت بود، کل بدنه را نمایش بده (برای دیباگ)
              errorMessage = 'خطا: ${response.body}';
            }
          }
        } catch (e) {
          // اگر بدنه پاسخ JSON معتبر نبود
          errorMessage = 'خطا در پردازش پاسخ سرور.';
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // دریافت ابعاد صفحه
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // تعریف اندازه‌های ریسپانسیو
    // می‌توانید این مقادیر را بر اساس نیاز و طراحی خود تنظیم کنید
    final double baseFontSize =
        screenWidth < 600 ? 16 : 18; // فونت پایه برای گوشی و تبلت
    final double titleFontSize = baseFontSize * 2; // فونت عنوان
    final double buttonFontSize = baseFontSize * 1.5;
    final double smallLinkFontSize = baseFontSize * 0.9;

    final double verticalPadding = screenHeight * 0.02; // پدینگ عمودی
    final double horizontalPadding = screenWidth * 0.05; // پدینگ افقی کلی
    final double fieldVerticalPadding =
        screenHeight * 0.018; // پدینگ داخلی عمودی فیلدها
    final double fieldHorizontalPadding =
        screenWidth * 0.04; // پدینگ داخلی افقی فیلدها

    final double formElementSpacing = screenHeight * 0.018; // فاصله بین فیلدها
    final double titleBottomMargin = screenHeight * 0.04;
    final double buttonTopMargin = screenHeight * 0.03;

    final maxFormWidth = 600.0; // حداکثر عرض برای فرم

    final roundedRadius = BorderRadius.circular(20.0);

    InputDecoration getInputDecoration(
      String hintText, {
      bool isRtlHint = true,
      Widget? prefixIcon,
      Widget? suffixIcon,
      EdgeInsets? contentPadding,
    }) {
      return InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: Colors.grey[600], // رنگ متن راهنما کمی ملایم‌تر
          fontSize: baseFontSize * 0.9,
        ),
        hintTextDirection: isRtlHint ? TextDirection.rtl : TextDirection.ltr,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: roundedRadius,
          borderSide: BorderSide.none,
        ),
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        contentPadding:
            contentPadding ??
            EdgeInsets.symmetric(
              horizontal: fieldHorizontalPadding,
              vertical: fieldVerticalPadding,
            ),
      );
    }

    TextStyle defaultInputTextStyle = TextStyle(
      fontSize: baseFontSize,
      color: Colors.black,
    );

    return Scaffold(
      backgroundColor: Color(0xFFD9D9D9),
      body: SafeArea(
        child: Center(
          // مرکز قرار دادن محتوای فرم
          child: Container(
            constraints: BoxConstraints(
              maxWidth: maxFormWidth,
            ), // محدود کردن عرض فرم
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: Form(
                // استفاده از ویجت Form برای اعتبارسنجی
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'ثبت نام',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily:
                            'iransans', // اگر فونت را در pubspec.yaml اضافه کرده‌اید
                        fontSize: titleFontSize,
                        color: const Color.fromARGB(200, 0, 0, 0),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: titleBottomMargin),
                    TextFormField(
                      controller: _usernameController,
                      // تراز و جهت متن ورودی برای انگلیسی تنظیم شد
                      textAlign: TextAlign.left,
                      style:
                          defaultInputTextStyle, // فرض می‌شود این استایل تعریف شده است
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            20.0,
                          ), // مقدار نمونه
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 16.0,
                        ), // مقدار نمونه
                        // برچسب فارسی به عنوان آیکون در سمت راست قرار گرفت
                        suffixIcon: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'نام کاربری:',
                                style: TextStyle(color: Colors.grey[700]),
                                textDirection: TextDirection.rtl,
                              ),
                            ],
                          ),
                        ),
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r"[a-zA-Z0-9_.-]"),
                        ),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'لطفا نام کاربری را وارد کنید';
                        }
                        if (value.length < 4) {
                          return 'نام کاربری باید حداقل ۴ کاراکتر باشد';
                        }
                        return null;
                      },
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                    ),
                    SizedBox(height: formElementSpacing),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      // تراز و جهت متن ورودی برای انگلیسی تنظیم شد
                      textAlign: TextAlign.left,
                      style:
                          defaultInputTextStyle, // فرض می‌شود این استایل تعریف شده است
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            20.0,
                          ), // مقدار نمونه
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 16.0,
                        ), // مقدار نمونه
                        // برچسب فارسی به عنوان آیکون در سمت راست قرار گرفت
                        suffixIcon: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'رمز ورود:',
                                style: TextStyle(color: Colors.grey[700]),
                                textDirection: TextDirection.rtl,
                              ),
                            ],
                          ),
                        ),
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r"[a-zA-Z0-9@._+#!?%-]"),
                        ),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'لطفا رمز ورود را وارد کنید';
                        }
                        if (value.length < 6) {
                          return 'رمز ورود باید حداقل ۶ کاراکتر باشد';
                        }
                        return null;
                      },
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                    ),
                    SizedBox(height: formElementSpacing),

                    TextFormField(
                      controller: _nameController,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: defaultInputTextStyle,
                      decoration: getInputDecoration('نام:'),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r"[\u0600-\u06FF\u200C ]"),
                        ),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'لطفا نام را وارد کنید';
                        }
                        return null;
                      },
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                    ),
                    SizedBox(height: formElementSpacing),

                    TextFormField(
                      controller: _lastNameController,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: defaultInputTextStyle,
                      decoration: getInputDecoration('نام خانوادگی:'),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r"[\u0600-\u06FF\u200C ]"),
                        ),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'لطفا نام خانوادگی را وارد کنید';
                        }
                        return null;
                      },
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                    ),
                    SizedBox(height: formElementSpacing),

                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      textAlign: TextAlign.left,
                      textDirection: TextDirection.ltr,
                      style: defaultInputTextStyle.copyWith(
                        letterSpacing: 2.0,
                      ), // کمی فاصله بین ارقام شماره
                      decoration: getInputDecoration(
                        '', // Hint اصلی خالی
                        isRtlHint: false,
                        contentPadding: EdgeInsets.only(
                          left:
                              fieldHorizontalPadding *
                              0.2, // پدینگ کمتر از چپ برای هماهنگی با prefix
                          right:
                              fieldHorizontalPadding *
                              0.1, // پدینگ کمتر از راست برای هماهنگی با suffix
                          top: fieldVerticalPadding,
                          bottom: fieldVerticalPadding,
                        ),
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(
                            left: screenWidth * 0.03, // پدینگ چپ ریسپانسیو
                            top: fieldVerticalPadding,
                            bottom: fieldVerticalPadding,
                          ),
                          child: Text(
                            '+98',
                            style: TextStyle(
                              fontSize: baseFontSize,
                              color: const Color.fromARGB(234, 26, 25, 25),
                            ),
                          ),
                        ),
                        suffixIcon: Padding(
                          padding: EdgeInsets.only(
                            right: screenWidth * 0.03, // پدینگ راست ریسپانسیو
                            left: screenWidth * 0.01,
                            top:
                                fieldVerticalPadding *
                                0.9, // تنظیم برای هم‌ترازی عمودی
                          ),
                          child: Text(
                            'شماره همراه:',
                            style: TextStyle(
                              fontSize: baseFontSize * 0.95,
                              color: const Color.fromARGB(255, 117, 117, 117),
                            ),
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                          ),
                        ),
                      ).copyWith(
                        // استفاده از copyWith برای تغییر hintText اصلی
                        hintText: '9123456789',
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: baseFontSize * 0.9,
                          letterSpacing: 1.5, // برای همخوانی با فرمت شماره
                        ),
                        hintTextDirection: TextDirection.ltr,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'لطفا شماره همراه را وارد کنید';
                        }
                        if (!value.startsWith('9')) {
                          return 'شماره باید با ۹ شروع شود';
                        }
                        if (value.length != 10) {
                          return 'شماره همراه باید ۱۰ رقم باشد';
                        }
                        return null;
                      },
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                    ),
                    SizedBox(height: formElementSpacing),

                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textAlign: TextAlign.left,
                      textDirection: TextDirection.ltr,
                      style: defaultInputTextStyle,
                      decoration: getInputDecoration(
                        '', // Hint اصلی خالی
                        isRtlHint: false,
                        contentPadding: EdgeInsets.only(
                          left: fieldHorizontalPadding, // پدینگ عادی از چپ
                          right:
                              fieldHorizontalPadding *
                              0.1, // پدینگ کمتر از راست برای هماهنگی با suffix
                          top: fieldVerticalPadding,
                          bottom: fieldVerticalPadding,
                        ),
                        suffixIcon: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal:
                                screenWidth * 0.03, // پدینگ افقی ریسپانسیو
                            vertical:
                                fieldVerticalPadding *
                                0.9, // تنظیم برای هم‌ترازی عمودی
                          ),
                          child: Text(
                            'ایمیل:',
                            style: TextStyle(
                              fontSize: baseFontSize * 0.95,
                              color: const Color.fromARGB(255, 117, 117, 117),
                            ),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ).copyWith(
                        // استفاده از copyWith برای تغییر hintText اصلی
                        hintText: 'example@domain.com',
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: baseFontSize * 0.9,
                        ),
                        hintTextDirection: TextDirection.ltr,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r"[a-zA-Z0-9@._+-]"),
                        ),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'لطفا ایمیل را وارد کنید';
                        }
                        final emailRegex = RegExp(
                          r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
                        );
                        if (!emailRegex.hasMatch(value)) {
                          return 'فرمت ایمیل نامعتبر است';
                        }
                        return null;
                      },
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                    ),
                    SizedBox(height: buttonTopMargin),

                    Center(
                      child: ElevatedButton(
                        onPressed: registerUser,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          padding: EdgeInsets.symmetric(
                            vertical: fieldVerticalPadding * 0.9,
                            horizontal: fieldHorizontalPadding * 2.0,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: roundedRadius,
                          ),
                          elevation: 3,
                        ),
                        child: Text(
                          'ثبت نام',
                          style: TextStyle(
                            fontSize: buttonFontSize,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: formElementSpacing * 1.2),

                    TextButton(
                      onPressed: () {
                        if (mounted) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LoginPage(),
                            ),
                          );
                        }
                      },
                      child: Text.rich(
                        TextSpan(
                          text: 'اکانت دارید؟ ',
                          style: TextStyle(
                            color: const Color.fromARGB(221, 0, 0, 0),
                            fontSize: smallLinkFontSize,
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: 'وارد شوید',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                                fontSize: smallLinkFontSize,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
