import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '/widgets/main_layout.dart'; // مسیر صفحه اصلی خود را وارد کنید
import 'dart:convert';
import 'signup.dart'; // مسیر صفحه ثبت‌نام خود را وارد کنید
import 'package:flutter_secure_storage/flutter_secure_storage.dart'; // نکته: ایمپورت پکیج ذخیره‌سازی امن

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false; // نکته: متغیر برای مدیریت وضعیت "در حال بارگذاری"

  // نکته: متد dispose برای آزادسازی کنترلرها و جلوگیری از نشت حافظه
  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> loginUser() async {
    // اگر فرم معتبر نیست، خارج شو
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    // شروع وضعیت بارگذاری
    setState(() {
      _isLoading = true;
    });

    try {
      // نکته: برای شبیه‌ساز اندروید از 10.0.2.2 و برای شبیه‌ساز iOS از localhost یا 127.0.0.1 استفاده کنید.
      // برای دستگاه واقعی، آدرس IP کامپیوتر در شبکه محلی را وارد کنید.
      final url = Uri.parse('http://127.0.0.1:8000/api/token/');

      final response = await http
          .post(
            url,
            headers: {"Content-Type": "application/json"},
            body: json.encode({
              'username': _usernameController.text,
              'password': _passwordController.text,
            }),
          )
          .timeout(
            const Duration(seconds: 15),
          ); // نکته: تایم‌اوت برای جلوگیری از انتظار بی‌نهایت

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final String accessToken = data['access'];

        // ذخیره امن توکن
        const storage = FlutterSecureStorage();
        await storage.write(key: 'access_token', value: accessToken);

        // --- این خط را برای دیباگ اضافه کنید ---
        print('✅ توکن با موفقیت در حافظه ذخیره شد: $accessToken');

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'ورود با موفقیت انجام شد.',
              textDirection: TextDirection.rtl,
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => MainLayout()),
        );
      } else {
        String errorMessage = 'خطا در ورود.';
        try {
          final responseData = json.decode(utf8.decode(response.bodyBytes));
          if (responseData is Map && responseData.containsKey('detail')) {
            errorMessage = 'نام کاربری یا رمز ورود اشتباه است.';
          } else {
            errorMessage = 'خطای سرور: ${response.statusCode}';
          }
        } catch (e) {
          errorMessage = 'خطا در پردازش پاسخ سرور.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage, textDirection: TextDirection.rtl),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // نکته: مدیریت خطاهای کلی شبکه (مانند عدم اتصال، تایم‌اوت و ...)
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'خطای شبکه. لطفا اتصال اینترنت خود را بررسی کنید.',
            textDirection: TextDirection.rtl,
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      // نکته: در هر صورت (موفقیت یا شکست) وضعیت بارگذاری را به پایان برسان
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final double baseFontSize = screenWidth < 600 ? 16 : 18;
    final double titleFontSize = baseFontSize * 2;
    final double buttonFontSize = baseFontSize * 1.5;
    final double smallLinkFontSize = baseFontSize * 0.9;
    final double verticalPadding = screenHeight * 0.02;
    final double horizontalPadding = screenWidth * 0.05;
    final double fieldVerticalPadding = screenHeight * 0.018;
    final double fieldHorizontalPadding = screenWidth * 0.04;
    final double formElementSpacing = screenHeight * 0.025;
    final double titleBottomMargin = screenHeight * 0.05;
    final double buttonTopMargin = screenHeight * 0.03;
    final maxFormWidth = 600.0;
    final roundedRadius = BorderRadius.circular(20.0);

    InputDecoration buildInputDecoration({
      String? hintText,
      Widget? suffixIcon,
    }) {
      return InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: Colors.grey[500],
          fontSize: baseFontSize * 0.9,
        ),
        hintTextDirection: TextDirection.ltr,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: roundedRadius,
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: fieldHorizontalPadding,
          vertical: fieldVerticalPadding,
        ),
        suffixIcon: suffixIcon,
      );
    }

    TextStyle defaultInputTextStyle = TextStyle(
      fontSize: baseFontSize,
      color: Colors.black,
      fontFamily: 'arial',
    );

    return Scaffold(
      backgroundColor: const Color(0xFFD9D9D9),
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: maxFormWidth),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: screenHeight * 0.1),
                    Text(
                      'ورود به حساب',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'iransans',
                        fontSize: titleFontSize,
                        color: const Color.fromARGB(200, 0, 0, 0),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: titleBottomMargin),
                    TextFormField(
                      controller: _usernameController,
                      textAlign: TextAlign.left,
                      style: defaultInputTextStyle,
                      decoration: buildInputDecoration(
                        suffixIcon: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'نام کاربری:',
                                style: TextStyle(
                                  fontSize: baseFontSize * 0.9,
                                  color: Colors.grey[700],
                                ),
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
                        return null;
                      },
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                    ),
                    SizedBox(height: formElementSpacing),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      textAlign: TextAlign.left,
                      style: defaultInputTextStyle,
                      decoration: buildInputDecoration(
                        suffixIcon: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'رمز ورود:',
                                style: TextStyle(
                                  fontSize: baseFontSize * 0.9,
                                  color: Colors.grey[700],
                                ),
                                textDirection: TextDirection.rtl,
                              ),
                            ],
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'لطفا رمز ورود را وارد کنید';
                        }
                        return null;
                      },
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                    ),
                    SizedBox(height: buttonTopMargin),
                    Center(
                      child: ElevatedButton(
                        // نکته: دکمه بر اساس وضعیت isLoading تغییر می‌کند
                        onPressed: _isLoading ? null : loginUser,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          minimumSize: const Size(
                            150,
                            60,
                          ), // اندازه ثابت برای دکمه
                          padding: EdgeInsets.symmetric(
                            vertical: fieldVerticalPadding * 0.9,
                            horizontal: fieldHorizontalPadding * 2.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: roundedRadius,
                          ),
                          elevation: 3,
                        ),
                        // نکته: نمایش لودر یا متن بر اساس وضعیت isLoading
                        child:
                            _isLoading
                                ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.black,
                                    strokeWidth: 3,
                                  ),
                                )
                                : Text(
                                  'ورود',
                                  style: TextStyle(
                                    fontSize: buttonFontSize,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                      ),
                    ),
                    SizedBox(height: formElementSpacing),
                    TextButton(
                      onPressed:
                          _isLoading
                              ? null
                              : () {
                                // غیرفعال کردن در حین لود
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SignUpPage(),
                                  ),
                                );
                              },
                      child: Text.rich(
                        TextSpan(
                          text: 'اکانت ندارید؟ ',
                          style: TextStyle(
                            color: const Color.fromARGB(221, 0, 0, 0),
                            fontSize: smallLinkFontSize,
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: 'ثبت‌نام کنید',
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
                    SizedBox(height: screenHeight * 0.1),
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
