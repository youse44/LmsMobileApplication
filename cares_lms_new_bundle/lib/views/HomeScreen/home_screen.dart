import 'package:flutter/material.dart';
import 'package:cares_lms_new/views/HomeScreen/widgets/category_section.dart';
import 'package:cares_lms_new/views/HomeScreen/widgets/featured_course_section.dart';
import 'package:cares_lms_new/views/HomeScreen/widgets/home_app_bar.dart';
import 'package:cares_lms_new/views/HomeScreen/widgets/leatest_courses_section.dart';
import 'package:cares_lms_new/views/HomeScreen/widgets/slider_section.dart';
import '../../utils/colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      // جعل الخلفية فاتحة لتتناسب مع التصميم العصري
      backgroundColor: const Color(0xFFF8F9FE),
      body: SingleChildScrollView(
        child: Stack(
          children: [
            // 1. الخلفية الملونة العلوية (Header Background)
            Container(
              width: size.width,
              height:
                  size.height * 0.25, // تكبير المساحة قليلاً لتستوعب الـ AppBar
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
            ),

            // 2. المحتوى الفعلي
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),

                    // AppBar يحتوي على اسم المستخدم والاشعارات
                    const HomeAppBar(),

                    const SizedBox(height: 20),

                    // السلايدر (الإعلانات)
                    const SliderSection(),

                    const SizedBox(height: 25),

                    // الأقسام الرئيسية
                    const CategorySection(),

                    const SizedBox(height: 25),

                    const FeaturedCourseSection(),

                    const SizedBox(height: 25),

                    const LatestCoursesSection(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
