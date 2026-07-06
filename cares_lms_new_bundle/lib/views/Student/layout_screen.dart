import 'package:flutter/material.dart';

// استيراد الصفحات (تأكد من كتابة المسارات صح حسب مشروعك)
import '../main_layout_pages.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  // 1️⃣ العداد اللي بيعرف إحنا في أنهي صفحة
  int _currentIndex = 0;

  // 2️⃣ قائمة الصفحات اللي الـ Bar هيبدل بينهم
  final List<Widget> _pages = [
    const SchedulePage(), // Home Page
    const CoursesPage(), // Courses
    const ExamsPage(), // Exams
    const MessagesPage(), // Messages
    const ProfilePage(), // Profile
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 3️⃣ عرض الصفحة المختارة بناءً على الـ Index
      body: _pages[_currentIndex],

      // 4️⃣ شكل الـ Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index; // تحديث الصفحة عند الضغط
          });
        },
        selectedItemColor: const Color(0xFF3F51B5), // لون الأيقونة المختارة
        unselectedItemColor: Colors.grey, // لون الأيقونات الباقية
        type: BottomNavigationBarType.fixed, // عشان يشيل أكتر من 3 أيقونات
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.book_outlined), label: "Courses"),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined), label: "Exams"),
          BottomNavigationBarItem(
              icon: Icon(Icons.chat_outlined), label: "Messages"),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: "Profile"),
        ],
      ),
    );
  }
}
