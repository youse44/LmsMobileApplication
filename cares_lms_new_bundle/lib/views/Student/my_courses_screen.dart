import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'course_details_screen.dart'; // تأكد من استيراد صفحة التفاصيل

class MyCoursesScreen extends StatelessWidget {
  const MyCoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // --- بيانات الكورسات المسجل بها الطالب (مضاف إليها videoId) ---
    final List<Map<String, dynamic>> myCourses = [
      {
        "name": "Flutter Mobile App Dev", // غيرنا title لـ name لتوحيد البيانات
        "instructor": "Eng. Ahmed",
        "progress": 0.75,
        "image": Icons.flutter_dash,
        "color": Colors.blue,
        "videoId": "vLnPwxZdW4Y", // الـ ID المطلوب لتشغيل الفيديو
      },
      {
        "name": "UI/UX Design Basics",
        "instructor": "Manar Mohamed",
        "progress": 0.40,
        "image": Icons.brush,
        "color": Colors.purple,
        "videoId": "SId19Lp9gIs",
      },
      {
        "name": "Node.js Backend",
        "instructor": "Momen Magdy",
        "progress": 0.10,
        "image": Icons.code,
        "color": Colors.green,
        "videoId": "HXV3zeQKqGY",
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("My Learning Journey", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: myCourses.isEmpty 
        ? _buildEmptyState() 
        : ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: myCourses.length,
            itemBuilder: (context, index) {
              final course = myCourses[index];
              return _buildMyCourseCard(course);
            },
          ),
    );
  }

  // --- واجهة الكارت الخاص بالكورس (تصحيح الـ Get.to) ---
  Widget _buildMyCourseCard(Map<String, dynamic> course) {
    return GestureDetector(
      onTap: () {
        // تم تصحيح هذا السطر لإرسال الباراميترين المطلوبين وإزالة اللون الأحمر
        Get.to(() => CourseDetailsScreen(
              courseTitle: course['name'], 
              videoId: course['videoId'],
            ));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 70,
              width: 70,
              decoration: BoxDecoration(
                color: course['color'].withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(course['image'], color: course['color'], size: 35),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course['name'],
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text("Instructor: ${course['instructor']}", style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: course['progress'],
                      backgroundColor: Colors.grey[200],
                      color: course['color'],
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text("${(course['progress'] * 100).toInt()}% Completed", 
                    style: TextStyle(fontSize: 12, color: course['color'], fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.book_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          const Text("You haven't enrolled in any courses yet.", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
