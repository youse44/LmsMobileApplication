import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart'; // سطر الاستيراد ده مهم جداً
import 'package:shared_preferences/shared_preferences.dart'; // سطر الاستيراد ده هو اللي هيشيل خط الشيرد بريفرنسز
import 'package:cares_lms_new/models/user_model.dart';

class AuthController extends GetxController {
  var currentUser = Rxn<UserModel>();

  Future<bool> login(String username, String password) async {
    String inputUser = username.trim();
    String inputPass = password.trim();

    // بنقرأ البيانات اللي حفظناها وقت الـ Register من المخزن
    final box = GetStorage();
    String? savedEmail = box.read('email');
    String? savedPass = box.read('password');
    String? savedName = box.read('userName');

    // بنقارن اللي كتبه المستخدم باللي متخزن عندنا بدل كلمة "momen"
    if (inputUser == savedEmail && inputPass == savedPass) {
      final Map<String, dynamic> data = {
        "username": savedName ?? "Student",
        "role": "student",
      };

      // تحديث بيانات المستخدم الحالي
      currentUser.value = UserModel.fromJson(data);
      currentUser.refresh();

      // حفظ الجلسة في SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', json.encode(data));

      return true;
    } else {
      // رسالة خطأ لو البيانات مش مطابقة للي سجلنا بيه
      Get.snackbar(
          'Login Failed',
          'الإيميل أو الباسورد غلط يا فاطمة',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.withOpacity(0.8),
          colorText: Colors.white
      );
      return false;
    }
  }

  Future<void> loadUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('user')) {
      final String? userRawData = prefs.getString('user');
      if (userRawData != null) {
        final data = json.decode(userRawData);
        currentUser.value = UserModel.fromJson(data);
      }
    }
  }

  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    currentUser.value = null;
    Get.offAllNamed('/login');
  }
}