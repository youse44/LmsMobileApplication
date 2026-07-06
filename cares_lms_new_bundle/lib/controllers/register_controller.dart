import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart'; // 1. ضفنا المكتبة هنا
import 'package:cares_lms_new/core/services/auth_services.dart';
import 'package:cares_lms_new/models/user_model.dart';
import '../global_widgets/custom_alert.dart';
import '../routes/route_names.dart';
import '../utils/assets_manager.dart';

class RegisterController extends GetxController {
  final globalKey = GlobalKey<FormState>();
  RxString emailError = RxString('');
  RxString confirmPasswordError = RxString('');
  final UserModel user = UserModel();
  final RxBool isLoading = false.obs;

  final box = GetStorage(); // 2. عرفنا المخزن هنا عشان نستخدمه

  void validateEmail(String email) {
    String emailRegex = r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$';
    RegExp regex = RegExp(emailRegex);
    if (regex.hasMatch(email)) {
      emailError.value = '';
    } else {
      emailError.value = 'Invalid email address';
    }
  }

  void validateConfirmPassword(String confirmPassword) {
    if (confirmPassword != user.password) {
      confirmPasswordError.value = 'Passwords do not match';
    } else {
      confirmPasswordError.value = '';
    }
  }

  void register() async {
    isLoading.value = true;
    final bool isRegistered = await AuthServices.register(user: user);
    isLoading.value = false;
    update();

    if (isRegistered) {
      // 3. الخطوة السحرية: حفظنا اسم المستخدم اللي سجل في المخزن
      // بنستخدم user.name (أو أي متغير شايل الاسم عندك في الموديل)
      // شيلنا كلمة name وحطينا fullName زي ما هي مكتوبة في الموديل
      box.write('userName', user.fullName); // بنحفظ اسمك اللي كتبتيه
      box.write('email', user.email);       // بنحفظ إيميلك الجديد
      box.write('password', user.password); // بنحفظ باسوردك الجديد

      Get.dialog(
        CustomAlert(
          title: 'Congratulations',
          description: 'You have completed your registration!',
          buttonText: 'Sounds Good!',
          image: AnimationManager.success,
          isAnimated: true,
          onButtonTap: () => Get.offAllNamed(RouteNames.home),
        ),
        barrierDismissible: false,
      );
    } else {
      Get.dialog(
        const CustomAlert(
          title: 'Error!',
          description: 'Something is wrong while trying to register!',
          buttonText: 'Try Again',
          image: AnimationManager.error,
          isAnimated: true,
        ),
        barrierDismissible: false,
      );
    }
  }
}