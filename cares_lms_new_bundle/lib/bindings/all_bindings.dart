import 'package:get/get.dart';
import 'package:cares_lms_new/controllers/bottom_bar_controller.dart';
import 'package:cares_lms_new/controllers/course_controller.dart';
import 'package:cares_lms_new/controllers/home_controller.dart';
import 'package:cares_lms_new/controllers/login_controller.dart';
import 'package:cares_lms_new/controllers/register_controller.dart';


class AllBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => BottomBarController());
    Get.lazyPut(() => CourseController());
    Get.lazyPut(() => HomeController());
    Get.lazyPut(() => LoginController());
    Get.lazyPut(() => RegisterController());
  }

}