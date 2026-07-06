import 'package:get/get.dart';
import 'package:cares_lms_new/routes/route_names.dart';

// استيراد الصفحات - تأكد أن هذه المسارات مطابقة لترتيب المجلدات عندك
import 'package:cares_lms_new/views/Authentication/LoginScreen/login_screen.dart';
import 'package:cares_lms_new/views/Authentication/RegisterScreen/register_screen.dart'; 
import 'package:cares_lms_new/views/BottomBarView/bottom_bar_view.dart';

class Routes {
  static List<GetPage> destination = [
    // 1️⃣ صفحة تسجيل الدخول
    GetPage(
      name: RouteNames.login, 
      page: () => const LoginScreen(), 
    ),

    // 2️⃣ صفحة إنشاء حساب جديد
    GetPage(
      name: RouteNames.register, 
      page: () => const RegisterScreen(), 
    ), 

    // 3️⃣ الصفحة الرئيسية (التي تحتوي على الـ Bottom Bar)
    GetPage(
      name: RouteNames.home, 
      page: () => const BottomBarView(), // جرب بـ const، لو لسه أحمر شيلها
    ),
  ];
}