import 'package:get/get.dart';

import 'package:cares_lms_new/helpers/auth_helper.dart';
import 'package:cares_lms_new/routes/route_names.dart';
import 'package:cares_lms_new/services/lms_store.dart';
import 'package:cares_lms_new/views/Authentication/LoginScreen/login_screen.dart';

class SharedServices {
  static Future<void> checkLogin() async {
    await LmsStore.instance.load();
    final token = await AuthHelper.getToken();
    if (token != null) {
      Get.offAllNamed(RouteNames.home);
    } else {
      Get.offAllNamed(RouteNames.getStarted);
    }
  }

  static Future<void> logout() async {
    AuthHelper.removeToken();
    await LmsStore.instance.logout();
    Get.offAll(() => const LoginScreen());
  }
}
