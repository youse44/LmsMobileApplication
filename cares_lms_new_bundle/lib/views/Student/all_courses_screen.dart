import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'course_details_screen.dart';

class AllCoursesScreen extends StatefulWidget {
  const AllCoursesScreen({super.key});

  @override
  State<AllCoursesScreen> createState() => _AllCoursesScreenState();
}

class _AllCoursesScreenState extends State<AllCoursesScreen> {
  // القائمة المحدثة بـ IDs فيديوهات حقيقية (كمثال) لتعمل المحاضرات
  final List<Map<String, String>> _allCourses = [
    {
      "name": "C++ Programming", 
      "lessons": "30 Lessons", 
      "instructor": "Dr. Mohamed Abdel-Fattah",
      "videoId": "vLnPwxZdW4Y" // ID فيديو يوتيوب
    },
    {
      "name": "Mobile Application Dev", 
      "lessons": "25 Lessons", 
      "instructor": "Dr. Dina Abdel-Hafiz",
      "videoId": "SId19Lp9gIs"
    },
    {
      "name": "Embedded Systems", 
      "lessons": "28 Lessons", 
      "instructor": "Dr. Osama El-Nahass",
      "videoId": "HXV3zeQKqGY"
    },
    {
      "name": "Algorithms & Data Structures", 
      "lessons": "35 Lessons", 
      "instructor": "Dr. Mohamed El-Shabaky",
      "videoId": "c9Wg6ndoxag"
    },
    {
      "name": "Software Engineering", 
      "lessons": "20 Lessons", 
      "instructor": "Dr. Hayman El-Sayed",
      "videoId": "vLnPwxZdW4Y"
    },
    {
      "name": "UI/UX Design Basics", 
      "lessons": "15 Lessons", 
      "instructor": "Manar Mohamed",
      "videoId": "SId19Lp9gIs"
    },
    {
      "name": "Node.js Backend", 
      "lessons": "22 Lessons", 
      "instructor": "Momen Magdy",
      "videoId": "HXV3zeQKqGY"
    },
    {
      "name": "Database Management Systems", 
      "lessons": "24 Lessons", 
      "instructor": "Dr. Ashraf Abdel-Aziz",
      "videoId": "c9Wg6ndoxag"
    },
  ];

  List<Map<String, String>> _foundCourses = [];

  @override
  void initState() {
    _foundCourses = _allCourses;
    super.initState();
  }

  void _runFilter(String enteredKeyword) {
    List<Map<String, String>> results = [];
    if (enteredKeyword.isEmpty) {
      results = _allCourses;
    } else {
      results = _allCourses
          .where((course) =>
              course["name"]!.toLowerCase().contains(enteredKeyword.toLowerCase()) ||
              course["instructor"]!.toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();
    }
    setState(() {
      _foundCourses = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("Explore Courses", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: _foundCourses.isNotEmpty
                ? ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: _foundCourses.length,
                    itemBuilder: (context, index) => _buildCourseCard(_foundCourses[index]),
                  )
                : const Center(child: Text("No courses found ☹️")),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: TextField(
          onChanged: (value) => _runFilter(value),
          decoration: InputDecoration(
            hintText: "Search courses or instructors...",
            prefixIcon: const Icon(Icons.search, color: Colors.indigo),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildCourseCard(Map<String, String> course) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.indigo.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(Icons.play_lesson_rounded, color: Colors.indigo, size: 30),
        ),
        title: Text(course["name"]!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            Text(course["instructor"]!, style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.w500)),
            Text(course["lessons"]!, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: () {
          // الآن نرسل اسم المادة والـ Video ID لصفحة التفاصيل
          Get.to(() => CourseDetailsScreen(
                courseTitle: course["name"]!,
                videoId: course["videoId"]!,
              ));
        },
      ),
    );
  }
}