import 'package:get/get.dart';
import 'package:cares_lms_new/models/category_model.dart';
import 'package:cares_lms_new/models/course_model.dart';
import 'package:cares_lms_new/models/user_model.dart';

class HomeController extends GetxController {
  final UserModel user = UserModel();
  List<CategoryModel> categories = getCategories;
  List<CourseModel> featuredCourses = getFeaturedCourse;
  RxInt selectedSliderIndex = RxInt(0);

  void changeSliderIndex(int index) {
    selectedSliderIndex.value = index;
    update();
  }
}
