import 'dart:async';

import 'package:get/get.dart';

import 'package:cares_lms_new/services/lms_store.dart';
import 'package:cares_lms_new/views/Authentication/LoginScreen/login_screen.dart';
import 'package:cares_lms_new/views/BottomBarView/bottom_bar_view.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _navigate();
  }

  Future<void> _navigate() async {
    await LmsStore.instance.load();
    if (isClosed) return;
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (isClosed) return;
    final user = LmsStore.instance.currentUser;
    final sid = LmsStore.instance.sessionUserId;
    if (sid != null && user != null) {
      Get.offAll(() => BottomBarView(isInstructor: user.isDoctor));
    } else {
      Get.offAll(() => const LoginScreen());
    }
  }
}
